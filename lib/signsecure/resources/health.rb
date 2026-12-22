# frozen_string_literal: true

require_relative "base_resource"

module SignSecure
  module Resources
    # Health and service-info endpoints.
    #
    # Reached via +client.health+.
    class Health < BaseResource
      # Check API availability. This is the only unauthenticated endpoint — it
      # does not send the +Authorization+ header.
      #
      # @return [Models::HealthStatus] the service status, timestamp, and version.
      # @raise [SignSecure::NetworkError] on a transport failure.
      # @raise [SignSecure::TimeoutError] if the request times out.
      # @raise [SignSecure::ServerError] on a 5xx response.
      def check
        body = @transport.request(:get, "/health", auth: false)
        Models::HealthStatus.from_hash(body)
      end

      # Fetch API metadata: name, version, endpoint map, and documentation URL.
      # Requires authentication.
      #
      # @return [Models::ApiInfo] the API information object.
      # @raise [SignSecure::AuthenticationError] if the API key is invalid (401).
      # @raise [SignSecure::ApiError] on any other error response.
      # @raise [SignSecure::NetworkError, SignSecure::TimeoutError] on transport failure.
      def info
        body = @transport.request(:get, "/")
        Models::ApiInfo.from_hash(body)
      end
    end
  end
end
