# frozen_string_literal: true

require_relative "base"
require_relative "recipient_input"
require_relative "form_field"

module SignSecure
  module Models
    # Request body for +recipients.add+.
    class AddRecipientsRequest
      # @return [Array<RecipientInput>] recipients to add.
      attr_reader :recipients
      # @return [Boolean, nil] replace existing recipients (default +false+).
      attr_reader :replace_existing

      # @param recipients [Array<RecipientInput>]
      # @param replace_existing [Boolean, nil]
      def initialize(recipients:, replace_existing: nil)
        @recipients       = recipients
        @replace_existing = replace_existing
      end

      # @param hash [Hash, nil]
      # @return [AddRecipientsRequest, nil]
      def self.from_hash(hash)
        return nil if hash.nil?

        f = Base.method(:fetch)
        new(
          recipients:       Base.map_array(f.call(hash, "recipients"), RecipientInput) || [],
          replace_existing: f.call(hash, "replaceExisting")
        )
      end

      # @return [Hash]
      def to_h
        Base.compact(
          "recipients"      => recipients,
          "replaceExisting" => replace_existing
        )
      end
    end

    # Request body for +formFields.save+. Note: +replace_existing+ defaults to
    # +true+ server-side (unlike {AddRecipientsRequest}).
    class SaveFieldsRequest
      # @return [Array<FormFieldInput>] fields to save.
      attr_reader :fields
      # @return [Boolean, nil] replace existing fields (server default +true+).
      attr_reader :replace_existing

      # @param fields [Array<FormFieldInput>]
      # @param replace_existing [Boolean, nil]
      def initialize(fields:, replace_existing: nil)
        @fields           = fields
        @replace_existing = replace_existing
      end

      # @param hash [Hash, nil]
      # @return [SaveFieldsRequest, nil]
      def self.from_hash(hash)
        return nil if hash.nil?

        f = Base.method(:fetch)
        new(
          fields:           Base.map_array(f.call(hash, "fields"), FormFieldInput) || [],
          replace_existing: f.call(hash, "replaceExisting")
        )
      end

      # @return [Hash]
      def to_h
        Base.compact(
          "fields"          => fields,
          "replaceExisting" => replace_existing
        )
      end
    end

    # Request body for +envelopes.send+. Empty by contract; provided for
    # symmetry and forward-compatibility.
    class SendEnvelopeRequest
      # @return [SendEnvelopeRequest]
      def initialize; end

      # @param _hash [Hash, nil]
      # @return [SendEnvelopeRequest]
      def self.from_hash(_hash = nil)
        new
      end

      # @return [Hash] always empty.
      def to_h
        {}
      end
    end
  end
end
