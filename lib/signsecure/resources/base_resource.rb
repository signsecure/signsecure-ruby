# frozen_string_literal: true

module SignSecure
  # Resource client namespace.
  #
  # Each resource client wraps a slice of the SignSecure API surface and issues
  # its calls through the shared {SignSecure::Transport}. Resource clients are
  # constructed by {SignSecure::Client} and reached via its accessors
  # (+client.envelopes+, +client.recipients+, etc.).
  module Resources
    # Common behaviour shared by every resource client: holds the owning
    # {SignSecure::Client} and forwards to its {SignSecure::Transport}.
    class BaseResource
      # @param client [SignSecure::Client] the owning client.
      def initialize(client)
        @client    = client
        @transport = client.transport
      end

      private

      # Validate that a required path/id argument is present.
      #
      # @param value [Object] the argument value.
      # @param name [String] the argument name (for the error message).
      # @return [Object] the value, unchanged, when present.
      # @raise [ArgumentError] when +value+ is nil or blank.
      def require_arg!(value, name)
        if value.nil? || (value.respond_to?(:empty?) && value.empty?)
          raise ArgumentError, "#{name} is required"
        end

        value
      end

      # URL-encode a path segment (e.g. an id) for safe interpolation.
      #
      # @param segment [Object]
      # @return [String]
      def encode_segment(segment)
        require "erb"
        value = segment.to_s
        if value.strip.empty? || value == "." || value == ".." || value.match?(/[[:cntrl:]]/)
          raise ArgumentError, "path segment must be non-empty, non-dot, and contain no control characters"
        end

        ERB::Util.url_encode(value)
      end
    end
  end
end
