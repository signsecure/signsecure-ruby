# frozen_string_literal: true

require_relative "configuration"
require_relative "transport"
require_relative "resources/health"
require_relative "resources/envelopes"
require_relative "resources/recipients"
require_relative "resources/form_fields"
require_relative "resources/templates"
require_relative "resources/credits"
require_relative "resources/workflows"

module SignSecure
  # The top-level entry point to the SignSecure SDK.
  #
  # Construct a client with your API key (or set +SIGNSECURE_API_KEY+), then use
  # its resource accessors to call the API: {#health}, {#envelopes},
  # {#recipients}, {#form_fields}, {#templates}, {#credits}, and {#workflows}. Each accessor
  # returns a memoized resource client that issues its calls through the shared
  # {Transport}.
  #
  # @example Construct a client
  #   client = SignSecure::Client.new(api_key: "signsecure_live_xxx")
  #
  # @example Rely on the environment variable
  #   ENV["SIGNSECURE_API_KEY"] = "signsecure_live_xxx"
  #   client = SignSecure::Client.new
  #
  # @example Point at local development with custom timeouts
  #   client = SignSecure::Client.new(
  #     api_key: "signsecure_test_xxx",
  #     base_url: SignSecure::Configuration::LOCAL_BASE_URL,
  #     timeout: 10,
  #     max_retries: 3
  #   )
  class Client
    # @return [Configuration] the effective, immutable configuration.
    attr_reader :config

    # @return [Transport] the shared HTTP transport used by all resource clients.
    attr_reader :transport

    # @param api_key [String, nil] the API key; falls back to
    #   +ENV["SIGNSECURE_API_KEY"]+. Raises {ConfigurationError} if absent.
    # @param workspace_id [String, nil] workspace ID, slug:<slug>, or personal.
    # @param base_url [String, nil] base URL override (default production).
    # @param timeout [Numeric, nil] per-attempt timeout in seconds (default 30).
    # @param max_retries [Integer, nil] max retries per GET request (default 2).
    # @param user_agent [String, nil] custom User-Agent.
    # @param default_headers [Hash, nil] headers merged into every request.
    # @param transport [Transport, nil] inject a custom transport (for testing).
    # @raise [ConfigurationError] when no API key can be resolved.
    def initialize(api_key: nil, base_url: nil, timeout: nil, max_retries: nil,
                   user_agent: nil, default_headers: nil, transport: nil, workspace_id: nil)
      @config = Configuration.new(
        api_key: api_key,
        workspace_id: workspace_id,
        base_url: base_url,
        timeout: timeout,
        max_retries: max_retries,
        user_agent: user_agent,
        default_headers: default_headers
      )
      @transport = transport || Transport.new(@config)
    end

    # A client that sends +Idempotency-Key+ with every POST, so the same call can
    # be repeated safely for 24 hours. A repeated request gets the first answer
    # and does nothing new. Use one key for one action, such as sending one
    # document, and keep it until that action has succeeded.
    #
    # @example
    #   client.with_idempotency_key("order-1042-send").envelopes.send(id)
    #
    # @param key [String] 1 to 255 letters, digits or symbols, without spaces.
    # @return [Client]
    # @raise [ConfigurationError] when the key is invalid.
    def with_idempotency_key(key)
      keyed = config.with_idempotency_key(key)
      dup.tap { |copy| copy.reconnect(keyed, transport.with_config(keyed)) }
    end

    # @return [String] the configured base URL.
    def base_url
      config.base_url
    end

    # @return [Resources::Health] the health / service-info resource client.
    def health
      @health ||= Resources::Health.new(self)
    end

    # @return [Resources::Envelopes] the envelopes resource client.
    def envelopes
      @envelopes ||= Resources::Envelopes.new(self)
    end

    # @return [Resources::Recipients] the recipients resource client.
    def recipients
      @recipients ||= Resources::Recipients.new(self)
    end

    # @return [Resources::FormFields] the form-fields resource client.
    def form_fields
      @form_fields ||= Resources::FormFields.new(self)
    end

    # @return [Resources::Templates] the templates resource client.
    def templates
      @templates ||= Resources::Templates.new(self)
    end

    # @return [Resources::Credits] the credits resource client.
    def credits
      @credits ||= Resources::Credits.new(self)
    end

    def workflows
      @workflows ||= Resources::Workflows.new(self)
    end

    protected

    # The resource clients belong to one client, so a copy starts without them.
    def reconnect(config, transport)
      @config = config
      @transport = transport
      @health = @envelopes = @recipients = @form_fields = @templates = @credits = @workflows = nil
    end
  end
end
