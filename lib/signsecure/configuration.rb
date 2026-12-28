# frozen_string_literal: true

require_relative "version"
require_relative "errors"

module SignSecure
  # Immutable configuration for a {SignSecure::Client}.
  #
  # Instantiated internally by the client from keyword arguments, applying
  # defaults and the +SIGNSECURE_API_KEY+ environment-variable fallback for the
  # API key. All timing/URL knobs are code-config only (no env fallback).
  class Configuration
    # The default production base URL. Already includes the +/api/v1+ prefix.
    DEFAULT_BASE_URL = "https://api.signpad.signsecure.in/api/v1"

    # The local development base URL.
    LOCAL_BASE_URL = "http://localhost:3000/api/v1"

    # Default per-attempt request timeout, in seconds.
    DEFAULT_TIMEOUT = 30

    # Default maximum number of retries (i.e. up to 3 total attempts).
    DEFAULT_MAX_RETRIES = 2

    # Environment variable consulted when +api_key+ is not passed explicitly.
    API_KEY_ENV = "SIGNSECURE_API_KEY"

    # @return [String] the API key (Bearer token, +signsecure_...+).
    attr_reader :api_key
    # @return [String, nil] optional workspace selector for authenticated requests.
    attr_reader :workspace_id

    # @return [String, nil] sent with every POST. Set by {Client#with_idempotency_key}.
    attr_reader :idempotency_key

    WORKSPACE_HEADER = "X-SignSecure-Workspace-Id"

    IDEMPOTENCY_HEADER = "Idempotency-Key"

    def self.validate_workspace_id!(value)
      if !value.is_a?(String) || value.empty? || value == "slug:" || value.match?(/[^\x21-\x7e]|,/)
        raise ConfigurationError, "Expected a workspace ID, slug:<slug>, or personal."
      end
      value
    end

    # @return [String] the base URL, with any trailing slash trimmed.
    attr_reader :base_url
    # @return [Numeric] per-attempt request timeout in seconds.
    attr_reader :timeout
    # @return [Integer] maximum number of retries.
    attr_reader :max_retries
    # @return [String] the +User-Agent+ header value.
    attr_reader :user_agent
    # @return [Hash{String => String}] default headers merged into every request.
    attr_reader :default_headers

    # @param api_key [String, nil] the API key. Falls back to
    #   +ENV["SIGNSECURE_API_KEY"]+; raises {ConfigurationError} if neither is set.
    # @param workspace_id [String, nil] workspace ID, slug:<slug>, or personal.
    # @param base_url [String, nil] override the base URL (default production).
    # @param timeout [Numeric, nil] per-attempt timeout in seconds (default 30).
    # @param max_retries [Integer, nil] max retries per GET request (default 2).
    # @param user_agent [String, nil] override/extend the User-Agent. The base
    #   +signsecure-ruby/<VERSION>+ token is always prepended when a custom value
    #   is given as a suffix; pass a full string to replace it.
    # @param default_headers [Hash, nil] headers merged into every request. Cannot
    #   override +Authorization+.
    # @raise [ConfigurationError] when no API key can be resolved.
    def initialize(api_key: nil, base_url: nil, timeout: nil, max_retries: nil,
                   user_agent: nil, default_headers: nil, workspace_id: nil)
      @api_key = resolve_api_key(api_key)
      @base_url = normalize_base_url(base_url || DEFAULT_BASE_URL)
      @timeout = timeout || DEFAULT_TIMEOUT
      @max_retries = max_retries.nil? ? DEFAULT_MAX_RETRIES : max_retries
      @user_agent = user_agent || default_user_agent
      @default_headers = normalize_headers(default_headers || {})
      @workspace_id = workspace_id
      @default_headers.delete_if do |name, value|
        next false unless name.casecmp?(WORKSPACE_HEADER)

        @workspace_id = value if @workspace_id.nil?
        true
      end
      self.class.validate_workspace_id!(@workspace_id) unless @workspace_id.nil?

      validate!
    end

    # @param key [String] 1 to 255 letters, digits or symbols, without spaces.
    # @return [Configuration] a copy that sends +key+ with every POST.
    # @raise [ConfigurationError] when the key is invalid.
    def with_idempotency_key(key)
      unless key.is_a?(String) && key.match?(/\A[\x21-\x7e]{1,255}\z/)
        raise ConfigurationError,
              "An idempotency key must be 1 to 255 letters, digits or symbols, without spaces."
      end
      dup.tap { |copy| copy.instance_variable_set(:@idempotency_key, key) }
    end

    # @return [String] the default User-Agent, +signsecure-ruby/<VERSION>+.
    def default_user_agent
      "signsecure-ruby/#{SignSecure::VERSION}"
    end

    private

    # @param explicit [String, nil]
    # @return [String]
    # @raise [ConfigurationError]
    def resolve_api_key(explicit)
      key = explicit || ENV[API_KEY_ENV]
      if key.nil? || key.to_s.strip.empty?
        raise ConfigurationError,
              "No API key provided. Pass api_key: to the client or set the " \
              "#{API_KEY_ENV} environment variable."
      end
      key
    end

    # @param url [String]
    # @return [String]
    def normalize_base_url(url)
      url.to_s.sub(%r{/+\z}, "")
    end

    # @param headers [Hash]
    # @return [Hash{String => String}]
    def normalize_headers(headers)
      out = {}
      headers.each { |k, v| out[k.to_s] = v.to_s }
      # Callers may not override Authorization via default headers.
      out.delete_if { |k, _| %w[authorization x-api-key].include?(k.downcase) }
      out
    end

    # @raise [ConfigurationError]
    def validate!
      raise ConfigurationError, "timeout must be positive" unless timeout.to_f.positive?

      raise ConfigurationError, "max_retries cannot be negative" if max_retries.negative?

      raise ConfigurationError, "base_url must be present" if base_url.to_s.empty?
    end
  end
end
