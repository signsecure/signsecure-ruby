# frozen_string_literal: true

module SignSecure
  # Base class for every exception raised by the SignSecure SDK.
  #
  # Rescue +SignSecure::Error+ to catch anything the SDK can throw, whether it
  # originates from an HTTP error response ({ApiError} and its subclasses), a
  # transport failure ({NetworkError}), a timeout ({TimeoutError}), or a
  # client-side configuration problem ({ConfigurationError}).
  class Error < StandardError
    # @return [Boolean] whether the transport may safely retry this error.
    #   Overridden to +true+ by the retryable subclasses.
    def retryable?
      false
    end
  end

  # Raised at construction time when the client is misconfigured — most commonly
  # when no API key is supplied and +SIGNSECURE_API_KEY+ is not set in the
  # environment.
  class ConfigurationError < Error; end

  # Raised when the request could not reach the API at all: DNS failure,
  # connection refused, connection reset, TLS handshake failure, etc. No HTTP
  # response was received, so there is no status code, +code+, or +requestId+.
  #
  # Retryable on GET requests.
  class NetworkError < Error
    # @return [Exception, nil] the underlying transport exception, if any.
    attr_reader :cause_error

    # @param message [String]
    # @param cause_error [Exception, nil] the wrapped low-level exception.
    def initialize(message = "Network error", cause_error: nil)
      @cause_error = cause_error
      super(message)
    end

    # @return [true]
    def retryable?
      true
    end
  end

  # Raised when a single HTTP attempt exceeds the configured +timeout+.
  #
  # Retryable on GET requests.
  class TimeoutError < Error
    # @return [Exception, nil] the underlying timeout exception, if any.
    attr_reader :cause_error

    # @param message [String]
    # @param cause_error [Exception, nil]
    def initialize(message = "Request timed out", cause_error: nil)
      @cause_error = cause_error
      super(message)
    end

    # @return [true]
    def retryable?
      true
    end
  end

  # Base class for any non-2xx HTTP response returned by the API.
  #
  # Every +ApiError+ carries the parsed SignSecure error envelope:
  # +statusCode+, machine-readable +code+, human +message+, structured
  # +details+, +request_id+, and +timestamp+. The transport raises the most
  # specific subclass it can determine from the HTTP status and +code+ (see
  # {ApiError.from_response}).
  class ApiError < Error
    # @return [Integer] the HTTP status code (e.g. 400, 404, 500).
    attr_reader :status_code

    # @return [String, nil] machine-readable error constant
    #   (e.g. "VALIDATION_ERROR", "NOT_FOUND").
    attr_reader :code

    # @return [Object, nil] structured, code-specific context. Left as raw
    #   parsed JSON (a Hash) so callers can inspect it; see {#field_errors}.
    attr_reader :details

    # @return [String, nil] the unique request identifier (e.g. "req_abc123").
    #   Surface this to your users and include it in support requests.
    attr_reader :request_id

    # @return [String, nil] ISO-8601 timestamp of the error.
    attr_reader :timestamp

    # @return [Hash, nil] the full raw parsed error body.
    attr_reader :body

    # @param message [String]
    # @param status_code [Integer]
    # @param code [String, nil]
    # @param details [Object, nil]
    # @param request_id [String, nil]
    # @param timestamp [String, nil]
    # @param body [Hash, nil]
    def initialize(message, status_code:, code: nil, details: nil,
                   request_id: nil, timestamp: nil, body: nil)
      @status_code = status_code
      @code        = code
      @details     = details
      @request_id  = request_id
      @timestamp   = timestamp
      @body        = body
      super(message)
    end

    # @return [Boolean] whether this error class is retryable. Overridden by
    #   {RateLimitError} and {ServerError}.
    def retryable?
      false
    end

    # Convenience accessor for the field-level validation errors carried by a
    # +VALIDATION_ERROR+ response.
    #
    # @return [Hash{String => Array<String>}, nil] a map of field path to
    #   messages, or +nil+ when +details+ has no validation payload.
    def field_errors
      validation = details_hash.dig("validation")
      return nil unless validation.is_a?(Hash)

      validation["fieldErrors"]
    end

    # @return [Hash] +details+ coerced to a Hash (empty when absent).
    def details_hash
      details.is_a?(Hash) ? details : {}
    end

    # Build the most specific {ApiError} subclass for an HTTP response.
    #
    # Mapping is primarily status-driven; +code+/+message+ refine the 400 and
    # 403 buckets (see SPEC.md §5.2). The special case of an over-limit 403
    # ("API key usage limit exceeded") maps to {RateLimitError}.
    #
    # @param status [Integer] the HTTP status code.
    # @param body [Hash, nil] the parsed JSON error envelope.
    # @param retry_after [Integer, Float, nil] parsed Retry-After delay in seconds.
    # @return [ApiError]
    def self.from_response(status:, body:, retry_after: nil)
      body ||= {}
      code       = body["code"]
      message    = body["message"] || "HTTP #{status}"
      details    = body["details"]
      request_id = body["requestId"]
      timestamp  = body["timestamp"]

      kwargs = {
        status_code: status,
        code: code,
        details: details,
        request_id: request_id,
        timestamp: timestamp,
        body: body
      }

      klass = error_class_for(status: status, code: code, message: message)

      if klass == RateLimitError
        RateLimitError.new(message, retry_after: retry_after, **kwargs)
      else
        klass.new(message, **kwargs)
      end
    end

    # Determine the exception class (not instance) for a status/code/message.
    #
    # @param status [Integer]
    # @param code [String, nil]
    # @param message [String, nil]
    # @return [Class]
    def self.error_class_for(status:, code:, message:)
      case status
      when 400, 422
        ValidationError
      when 401
        AuthenticationError
      when 403
        usage_limit?(message) ? RateLimitError : PermissionError
      when 404
        NotFoundError
      when 409
        ConflictError
      when 429
        RateLimitError
      else
        return ServerError if status >= 500

        ApiError # unknown 4xx → base ApiError (non-retryable)
      end
    end

    # @param message [String, nil]
    # @return [Boolean] whether a 403 message indicates the rate/usage limit.
    def self.usage_limit?(message)
      return false unless message

      message.include?("usage limit exceeded")
    end
  end

  # HTTP 401 — the API key is missing, invalid, or revoked.
  class AuthenticationError < ApiError; end

  # HTTP 403 (non-rate-limit) — the key is disabled/expired, lacks the required
  # permission, or you do not own the resource.
  class PermissionError < ApiError; end

  # HTTP 404 — the requested resource does not exist.
  class NotFoundError < ApiError; end

  # HTTP 400/422 — request validation failed or the request was malformed.
  # Inspect {ApiError#field_errors} for per-field messages.
  class ValidationError < ApiError; end

  # HTTP 409 — a uniqueness or constraint conflict (e.g. +DUPLICATE_ENTRY+).
  class ConflictError < ApiError; end

  # HTTP 429 or HTTP 403 for an exhausted API-key quota.
  # Only GET requests returning 429 are retried, honoring +Retry-After+.
  class RateLimitError < ApiError
    # @return [Integer, Float, nil] seconds to wait before retrying, parsed from
    #   the +Retry-After+ response header when present.
    attr_reader :retry_after

    # @param message [String]
    # @param retry_after [Integer, Float, nil]
    # @param kwargs [Hash] forwarded to {ApiError#initialize}.
    def initialize(message, retry_after: nil, **kwargs)
      @retry_after = retry_after
      super(message, **kwargs)
    end

    # @return [Boolean] true for temporary rate limits.
    def retryable?
      status_code == 429
    end
  end

  # HTTP 5xx — an unexpected server-side error. Retryable on GET requests.
  class ServerError < ApiError
    # @return [true]
    def retryable?
      true
    end
  end
end
