# frozen_string_literal: true

require_relative "base_resource"

module SignSecure
  module Resources
    # Recipient endpoints: manage the people who act on an envelope.
    #
    # Reached via +client.recipients+.
    class Recipients < BaseResource
      # Add one or more recipients to an envelope.
      #
      # @param envelope_id [String] the envelope id.
      # @param request [Models::AddRecipientsRequest] the recipients to add.
      # @return [Models::AddRecipientsResponse] a message + the resulting recipients.
      # @raise [SignSecure::ValidationError] if a recipient is invalid or duplicated
      #   (+DUPLICATE_RECIPIENT+, +NO_RECIPIENTS+) (400/422).
      # @raise [SignSecure::NotFoundError] if the envelope does not exist (404).
      # @raise [SignSecure::ApiError] on any other error response.
      def add(envelope_id, request)
        require_arg!(envelope_id, "envelope_id")
        require_arg!(request, "request")
        body = @transport.request(
          :post, "/envelopes/#{encode_segment(envelope_id)}/recipients", body: request
        )
        Models::AddRecipientsResponse.from_hash(body)
      end

      # List all recipients on an envelope.
      #
      # This endpoint returns the full recipient set (it echoes a +pageInfo+ but
      # takes no page/limit filters), so the recipients are returned as a plain
      # typed array.
      #
      # @param envelope_id [String] the envelope id.
      # @return [Array<Models::Recipient>] the envelope's recipients.
      # @raise [SignSecure::NotFoundError] if the envelope does not exist (404).
      # @raise [SignSecure::ApiError] on any other error response.
      def list(envelope_id)
        require_arg!(envelope_id, "envelope_id")
        body = @transport.request(:get, "/envelopes/#{encode_segment(envelope_id)}/recipients")
        body ||= {}
        raw = Models::Base.fetch(body, "items") || []
        raw.map { |item| Models::Recipient.from_hash(item) }
      end

      # Remove a recipient from an envelope.
      #
      # @param envelope_id [String] the envelope id.
      # @param recipient_id [String] the recipient id.
      # @return [nil] on success (204 No Content).
      # @raise [SignSecure::NotFoundError] if the envelope/recipient does not exist (404).
      # @raise [SignSecure::ValidationError] if the recipient cannot be removed
      #   in the envelope's current state.
      # @raise [SignSecure::ApiError] on any other error response.
      def remove(envelope_id, recipient_id)
        require_arg!(envelope_id, "envelope_id")
        require_arg!(recipient_id, "recipient_id")
        @transport.request(
          :delete,
          "/envelopes/#{encode_segment(envelope_id)}/recipients/#{encode_segment(recipient_id)}"
        )
        nil
      end

      # Send a signing reminder to a specific recipient.
      #
      # @param envelope_id [String] the envelope id.
      # @param recipient_id [String] the recipient id.
      # @param _request [Object, nil] reserved for forward-compatibility; the API
      #   currently accepts an empty body.
      # @return [Models::SendReminderResponse] the reminder result (+remindersSent+).
      # @raise [SignSecure::ValidationError] if a reminder cannot be sent
      #   (e.g. the recipient already signed) (400/422).
      # @raise [SignSecure::NotFoundError] if the envelope/recipient does not exist (404).
      # @raise [SignSecure::ApiError] on any other error response.
      def send_reminder(envelope_id, recipient_id, _request = nil)
        require_arg!(envelope_id, "envelope_id")
        require_arg!(recipient_id, "recipient_id")
        body = @transport.request(
          :post,
          "/envelopes/#{encode_segment(envelope_id)}/recipients/#{encode_segment(recipient_id)}/reminders",
          body: {}
        )
        Models::SendReminderResponse.from_hash(body)
      end
    end
  end
end
