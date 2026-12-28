# frozen_string_literal: true

require_relative "base"
require_relative "signature_placement"

module SignSecure
  module Models
    # A recipient to add to an envelope or template (request model). A recipient
    # needs a +name+ plus at least one of +email+ / +phone+.
    #
    # In template context the object may also carry an +id+ placeholder; it is
    # preserved on the wire when set.
    class RecipientInput
      # @return [String] recipient display name.
      attr_reader :name
      # @return [String, nil] recipient email (optional when +phone+ is given).
      attr_reader :email
      # @return [String, nil] recipient phone in E.164 (used for WhatsApp).
      attr_reader :phone
      # @return [Integer, nil] signing order.
      attr_reader :order
      # @return [String, nil] {Enums::RecipientRole}.
      attr_reader :role
      # @return [String, nil] {Enums::SignatureMethod}.
      attr_reader :signature_method
      # @return [Array<String>, nil] the methods the signer can choose from, each
      #   listed once. Use it with {Enums::SignatureMethod::ALL}.
      attr_reader :signature_methods
      # @return [String, nil] {Enums::VerificationMethod}.
      attr_reader :verification_method
      # @return [TextPlacement, CoordinatePlacement, nil] where the signature is
      #   placed on the PDF.
      attr_reader :signature_placement
      # @return [String, nil] template-recipient id placeholder (template context).
      attr_reader :id

      # @param name [String]
      # @param email [String, nil]
      # @param phone [String, nil]
      # @param order [Integer, nil]
      # @param role [String, nil]
      # @param signature_method [String, nil]
      # @param verification_method [String, nil]
      # @param signature_placement [TextPlacement, CoordinatePlacement, nil]
      # @param id [String, nil]
      # @param signature_methods [Array<String>, nil]
      def initialize(name:, email: nil, phone: nil, order: nil, role: nil,
                     signature_method: nil, verification_method: nil,
                     signature_placement: nil, id: nil, signature_methods: nil)
        @name                = name
        @email               = email
        @phone               = phone
        @order               = order
        @role                = role
        @signature_method    = signature_method
        @signature_methods   = signature_methods
        @verification_method = verification_method
        @signature_placement = signature_placement
        @id                  = id
      end

      # @param hash [Hash, nil]
      # @return [RecipientInput, nil]
      def self.from_hash(hash)
        return nil if hash.nil?

        f = Base.method(:fetch)
        new(
          name:                f.call(hash, "name"),
          email:               f.call(hash, "email"),
          phone:               f.call(hash, "phone"),
          order:               f.call(hash, "order"),
          role:                f.call(hash, "role"),
          signature_method:    f.call(hash, "signatureMethod"),
          signature_methods:   f.call(hash, "signatureMethods"),
          verification_method: f.call(hash, "verificationMethod"),
          signature_placement: SignaturePlacement.from_hash(f.call(hash, "signaturePlacement")),
          id:                  f.call(hash, "id")
        )
      end

      # @return [Hash]
      def to_h
        Base.compact(
          "name"                => name,
          "email"               => email,
          "phone"               => phone,
          "order"               => order,
          "role"                => role,
          "signatureMethod"     => signature_method,
          "signatureMethods"    => signature_methods,
          "verificationMethod"  => verification_method,
          "signaturePlacement"  => signature_placement,
          "id"                  => id
        )
      end
    end
  end
end
