# frozen_string_literal: true

require "net/http"
require "uri"
require "json"
require "openssl"
require "time"

require_relative "errors"

module SignSecure
  # The HTTP engine shared by every resource client.
  #
  # Responsibilities:
  # - Build and dispatch requests against +config.base_url+.
  # - Set +Authorization: Bearer <api_key>+ (except when +auth: false+),
  #   +User-Agent+, +Accept: application/json+, and +Content-Type+ on bodies.
  # - JSON-encode request bodies and JSON-decode responses.
  # - Enforce the per-attempt +timeout+.
  # - Retry GET on 429 / 5xx / network / timeout errors with
  #   exponential backoff + full jitter, honoring +Retry-After+, capped at
  #   +config.max_retries+.
  # - Parse the +{ code, message, details, requestId, timestamp }+ error envelope
  #   into the typed {ApiError} hierarchy.
  #
  # Resource clients call {#request} with a symbol method, a path, and optional
  # +query+ / +body+. The transport returns the parsed response body (a Hash or
  # Array), or +nil+ for +204 No Content+.
  class Transport
    # Base backoff delay in seconds; the jitter window for retry +n+ (0-indexed)
    # is +[0, BASE_DELAY * 2**n]+.
    BASE_DELAY = 0.5

    # Ceiling for a single backoff delay, in seconds.
    MAX_DELAY = 8.0

    # HTTP methods that carry no request body.
    BODYLESS_METHODS = %i[get delete head].freeze

    # @return [Configuration] the effective configuration.
    attr_reader :config

    # @param config [Configuration]
    # @param sleeper [#call] a callable used to sleep between retries (injectable
    #   for tests). Defaults to +Kernel.sleep+.
    def initialize(config, sleeper: nil)
      @config = config
      @sleeper = sleeper || ->(seconds) { sleep(seconds) }
    end

    # @param config [Configuration]
    # @return [Transport] this transport with another configuration.
    def with_config(config)
      clone.tap { |copy| copy.instance_variable_set(:@config, config) }
    end

    # Perform an HTTP request with retries and typed error mapping.
    #
    # @param method [Symbol] +:get+, +:post+, +:patch+, +:delete+, etc.
    # @param path [String] path relative to the base URL (e.g. +/envelopes+).
    # @param query [Hash, nil] query parameters; +nil+ values are dropped.
    # @param body [Object, nil] request body; serialized to JSON. Objects that
    #   respond to +to_h+ are converted first. Pass +nil+ for no body.
    # @param headers [Hash, nil] extra per-request headers.
    # @param auth [Boolean] whether to send the +Authorization+ header
    #   (default +true+; pass +false+ for the health check).
    # @return [Hash, Array, nil] the parsed JSON body, or +nil+ on 204.
    # @raise [SignSecure::Error] on any error response, network, or timeout.
    def request(method, path, query: nil, body: nil, headers: nil, auth: true)
      uri = build_uri(path, query)
      req = build_request(method, uri, body: body, headers: headers, auth: auth)

      response = execute_with_retries(uri, req)
      handle_response(response)
    end

    # @return [String] the fully-joined absolute URL for +path+ (no query).
    def url_for(path)
      "#{config.base_url}#{path.start_with?('/') ? path : "/#{path}"}"
    end

    private

    # @param path [String]
    # @param query [Hash, nil]
    # @return [URI::Generic]
    def build_uri(path, query)
      uri = URI.parse(url_for(path))
      params = encode_query(query)
      uri.query = URI.encode_www_form(params) unless params.empty?
      uri
    end

    # Flatten and stringify query params, dropping nils.
    #
    # @param query [Hash, nil]
    # @return [Array<Array(String, String)>]
    def encode_query(query)
      return [] if query.nil?

      pairs = []
      query.each do |key, value|
        next if value.nil?

        if value.is_a?(Array)
          value.each { |v| pairs << [key.to_s, v.to_s] unless v.nil? }
        else
          pairs << [key.to_s, value.to_s]
        end
      end
      pairs
    end

    # @param method [Symbol]
    # @param uri [URI::Generic]
    # @param body [Object, nil]
    # @param headers [Hash, nil]
    # @param auth [Boolean]
    # @return [Net::HTTPRequest]
    def build_request(method, uri, body:, headers:, auth:)
      klass = net_http_class(method)
      req = klass.new(uri)

      apply_headers(req, auth: auth, extra: headers)

      unless BODYLESS_METHODS.include?(method) || body.nil?
        req["Content-Type"] = "application/json"
        req.body = encode_body(body)
      end

      req
    end

    # @param method [Symbol]
    # @return [Class]
    def net_http_class(method)
      name = method.to_s.capitalize
      Net::HTTP.const_get(name)
    rescue NameError
      raise ArgumentError, "Unsupported HTTP method: #{method}"
    end

    # @param req [Net::HTTPRequest]
    # @param auth [Boolean]
    # @param extra [Hash, nil]
    # @return [void]
    def apply_headers(req, auth:, extra:)
      req["Accept"] = "application/json"
      req["User-Agent"] = config.user_agent
      config.default_headers.each { |k, v| req[k] = v }
      (extra || {}).each { |k, v| req[k.to_s] = v.to_s }
      req.delete("X-API-Key")
      if auth
        req["Authorization"] = "Bearer #{config.api_key}"
        selector = config.workspace_id || req[Configuration::WORKSPACE_HEADER]
        req[Configuration::WORKSPACE_HEADER] = Configuration.validate_workspace_id!(selector) if selector
      else
        req.delete("Authorization")
        req.delete(Configuration::WORKSPACE_HEADER)
      end
      # The API keeps the answer to a POST only. Other methods are not affected.
      return unless req.method == "POST" && config.idempotency_key

      req[Configuration::IDEMPOTENCY_HEADER] = config.idempotency_key
    end

    # @param body [Object]
    # @return [String]
    def encode_body(body)
      data =
        if body.is_a?(String)
          return body
        elsif body.respond_to?(:to_h)
          body.to_h
        else
          body
        end
      JSON.generate(data)
    end

    # Run the request, retrying retryable failures per the backoff policy.
    #
    # @param uri [URI::Generic]
    # @param req [Net::HTTPRequest]
    # @return [Net::HTTPResponse]
    # @raise [SignSecure::Error]
    def execute_with_retries(uri, req)
      attempt = 0
      begin
        response = perform(uri, req)
        maybe_retry_response!(response, attempt)
        response
      rescue SignSecure::Error => e
        raise unless req.method == "GET" && e.retryable? && attempt < config.max_retries

        delay = retry_delay(attempt, retry_after_for(e))
        @sleeper.call(delay)
        attempt += 1
        retry
      end
    end

    # Inspect a response; if it maps to a retryable error and retries remain,
    # raise it so the rescue in {#execute_with_retries} can back off. Non-retryable
    # error responses fall through and are turned into exceptions by
    # {#handle_response}.
    #
    # @param response [Net::HTTPResponse]
    # @param attempt [Integer]
    # @return [void]
    def maybe_retry_response!(response, attempt)
      status = response.code.to_i
      return if status < 400

      error = error_from(response)
      raise error if error.retryable? && attempt < config.max_retries
    end

    # Dispatch a single HTTP attempt with the configured timeout.
    #
    # @param uri [URI::Generic]
    # @param req [Net::HTTPRequest]
    # @return [Net::HTTPResponse]
    # @raise [TimeoutError, NetworkError]
    def perform(uri, req)
      http = Net::HTTP.new(uri.host, uri.port)
      http.use_ssl = (uri.scheme == "https")
      http.max_retries = 0 # The SDK owns retries and only replays GET requests.
      http.open_timeout = config.timeout
      http.read_timeout = config.timeout
      http.write_timeout = config.timeout if http.respond_to?(:write_timeout=)

      http.start { |conn| conn.request(req) }
    rescue Net::OpenTimeout, Net::ReadTimeout, Net::WriteTimeout, Timeout::Error => e
      raise TimeoutError.new("Request timed out after #{config.timeout}s", cause_error: e)
    rescue SocketError, SystemCallError, IOError, OpenSSL::SSL::SSLError => e
      raise NetworkError.new("Network error: #{e.message}", cause_error: e)
    end

    # Turn a completed response into the parsed body, or raise on error status.
    #
    # @param response [Net::HTTPResponse]
    # @return [Hash, Array, nil]
    # @raise [ApiError]
    def handle_response(response)
      status = response.code.to_i
      return parse_body(response) if status.between?(200, 299)

      raise error_from(response)
    end

    # @param response [Net::HTTPResponse]
    # @return [Hash, Array, nil]
    def parse_body(response)
      return nil if response.code.to_i == 204

      raw = response.body
      return nil if raw.nil? || raw.empty?

      JSON.parse(raw)
    rescue JSON::ParserError
      # Non-JSON success body: surface the raw string.
      raw
    end

    # Build the typed {ApiError} for an error response.
    #
    # @param response [Net::HTTPResponse]
    # @return [ApiError]
    def error_from(response)
      status = response.code.to_i
      body = parse_error_body(response)
      ApiError.from_response(
        status: status,
        body: body,
        retry_after: parse_retry_after(response["Retry-After"])
      )
    end

    # @param response [Net::HTTPResponse]
    # @return [Hash]
    def parse_error_body(response)
      raw = response.body
      return {} if raw.nil? || raw.empty?

      parsed = JSON.parse(raw)
      parsed.is_a?(Hash) ? parsed : { "message" => raw }
    rescue JSON::ParserError
      { "message" => raw }
    end

    # Compute the backoff delay for a given attempt (0-indexed), honoring a
    # server-provided +Retry-After+ when present.
    #
    # @param attempt [Integer]
    # @param retry_after [Numeric, nil]
    # @return [Float]
    def retry_delay(attempt, retry_after)
      window = [BASE_DELAY * (2**attempt), MAX_DELAY].min
      jitter = rand * window
      return [jitter, retry_after.to_f].max if retry_after

      jitter
    end

    # @param error [SignSecure::Error]
    # @return [Numeric, nil]
    def retry_after_for(error)
      error.respond_to?(:retry_after) ? error.retry_after : nil
    end

    # Parse a +Retry-After+ header value (delta-seconds or HTTP-date) into
    # seconds from now.
    #
    # @param value [String, nil]
    # @return [Float, nil]
    def parse_retry_after(value)
      return nil if value.nil? || value.to_s.strip.empty?

      str = value.to_s.strip
      return str.to_f if str =~ /\A\d+(\.\d+)?\z/

      begin
        seconds = Time.httpdate(str) - Time.now
        seconds.positive? ? seconds : 0.0
      rescue ArgumentError
        nil
      end
    end
  end
end
