# frozen_string_literal: true

require_relative "base"

module SignSecure
  module Models
    # A recipient as returned by the API (response model).
    class Recipient
      # @return [String] recipient id.
      attr_reader :id
      # @return [String] recipient display name.
      attr_reader :name
      # @return [String] recipient email (empty string for phone-only recipients).
      attr_reader :email
      # @return [String, nil] recipient phone in E.164 (+null+ when none).
      attr_reader :phone
      # @return [String] {Enums::RecipientRole}.
      attr_reader :role
      # @return [Integer] signing order.
      attr_reader :order
      # @return [String] {Enums::RecipientStatus} — +pending+/+signed+/+rejected+.
      attr_reader :status
      # @return [String] {Enums::SignatureMethod}.
      attr_reader :signature_method
      # @return [Array<String>, nil] the methods the recipient can choose from,
      #   or +nil+ when the choice is not limited.
      attr_reader :signature_methods

      # @param id [String, nil]
      # @param name [String, nil]
      # @param email [String, nil]
      # @param phone [String, nil]
      # @param role [String, nil]
      # @param order [Integer, nil]
      # @param status [String, nil]
      # @param signature_method [String, nil]
      # @param signature_methods [Array<String>, nil]
      def initialize(id: nil, name: nil, email: nil, phone: nil, role: nil,
                     order: nil, status: nil, signature_method: nil, signature_methods: nil)
        @id               = id
        @name             = name
        @email            = email
        @phone            = phone
        @role             = role
        @order            = order
        @status           = status
        @signature_method = signature_method
        @signature_methods = signature_methods
      end

      # @param hash [Hash, nil]
      # @return [Recipient, nil]
      def self.from_hash(hash)
        return nil if hash.nil?

        f = Base.method(:fetch)
        new(
          id:               f.call(hash, "id"),
          name:             f.call(hash, "name"),
          email:            f.call(hash, "email"),
          phone:            f.call(hash, "phone"),
          role:             f.call(hash, "role"),
          order:            f.call(hash, "order"),
          status:           f.call(hash, "status"),
          signature_method: f.call(hash, "signatureMethod"),
          signature_methods: f.call(hash, "signatureMethods")
        )
      end

      # @return [Hash]
      def to_h
        Base.compact(
          "id"              => id,
          "name"            => name,
          "email"           => email,
          "phone"           => phone,
          "role"            => role,
          "order"           => order,
          "status"          => status,
          "signatureMethod" => signature_method,
          "signatureMethods" => signature_methods
        )
      end
    end
  end
end
