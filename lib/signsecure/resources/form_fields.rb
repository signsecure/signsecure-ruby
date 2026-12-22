# frozen_string_literal: true

require_relative "base_resource"

module SignSecure
  module Resources
    # Form-field endpoints: place interactive fields (signatures, text, checkboxes,
    # …) on an envelope and read the values recipients filled in.
    #
    # Reached via +client.form_fields+.
    class FormFields < BaseResource
      # Save (create/replace) the interactive form fields on an envelope. By
      # default this replaces the existing field set (see
      # {Models::SaveFieldsRequest}).
      #
      # @param envelope_id [String] the envelope id.
      # @param request [Models::SaveFieldsRequest] the fields to save.
      # @return [Models::SaveFormFieldsResponse] a message + the saved fields + total.
      # @raise [SignSecure::ValidationError] if a field is invalid (400/422).
      # @raise [SignSecure::NotFoundError] if the envelope does not exist (404).
      # @raise [SignSecure::ApiError] on any other error response.
      def save(envelope_id, request)
        require_arg!(envelope_id, "envelope_id")
        require_arg!(request, "request")
        body = @transport.request(
          :post, "/envelopes/#{encode_segment(envelope_id)}/fields", body: request
        )
        Models::SaveFormFieldsResponse.from_hash(body)
      end

      # List the form fields on an envelope. Returns a flat {Models::FieldCollection}
      # (+items+ + +total+), not a paginated {Page}.
      #
      # @param envelope_id [String] the envelope id.
      # @return [Models::FieldCollection] the fields, iterable via +Enumerable+.
      # @raise [SignSecure::NotFoundError] if the envelope does not exist (404).
      # @raise [SignSecure::ApiError] on any other error response.
      def list(envelope_id)
        require_arg!(envelope_id, "envelope_id")
        body = @transport.request(:get, "/envelopes/#{encode_segment(envelope_id)}/fields")
        Models::FieldCollection.from_body(body, model: Models::FormField)
      end

      # Delete all form fields on an envelope.
      #
      # @param envelope_id [String] the envelope id.
      # @return [nil] on success (204 No Content).
      # @raise [SignSecure::NotFoundError] if the envelope does not exist (404).
      # @raise [SignSecure::ApiError] on any other error response.
      def delete_all(envelope_id)
        require_arg!(envelope_id, "envelope_id")
        @transport.request(:delete, "/envelopes/#{encode_segment(envelope_id)}/fields")
        nil
      end

      # Delete a single form field by id.
      #
      # @param envelope_id [String] the envelope id.
      # @param field_id [String] the form-field id.
      # @return [nil] on success (204 No Content).
      # @raise [SignSecure::NotFoundError] if the envelope/field does not exist (404).
      # @raise [SignSecure::ApiError] on any other error response.
      def delete(envelope_id, field_id)
        require_arg!(envelope_id, "envelope_id")
        require_arg!(field_id, "field_id")
        @transport.request(
          :delete,
          "/envelopes/#{encode_segment(envelope_id)}/fields/#{encode_segment(field_id)}"
        )
        nil
      end

      # Get the values recipients have filled into the envelope's form fields.
      # Returns a flat {Models::FieldCollection} of {Models::FilledValue}.
      #
      # @param envelope_id [String] the envelope id.
      # @return [Models::FieldCollection] the filled values, iterable via +Enumerable+.
      # @raise [SignSecure::NotFoundError] if the envelope does not exist (404).
      # @raise [SignSecure::ApiError] on any other error response.
      def get_values(envelope_id)
        require_arg!(envelope_id, "envelope_id")
        body = @transport.request(:get, "/envelopes/#{encode_segment(envelope_id)}/fields/values")
        Models::FieldCollection.from_body(body, model: Models::FilledValue)
      end
    end
  end
end
