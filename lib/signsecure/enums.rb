# frozen_string_literal: true

module SignSecure
  # String-valued enums for the SignSecure API.
  #
  # Each enum is a small frozen module. The permitted wire values are exposed as
  # frozen constants and via {.values}. Deserialization is *forward-compatible*:
  # {.cast} never raises on an unknown value — it returns the raw string
  # unchanged (see SPEC.md §4.1 "Unknown-enum policy"), so a future server-side
  # enum addition will not break older SDK versions.
  module Enums
    # Shared behaviour mixed into every enum module.
    module Base
      # @return [Array<String>] all known wire values for this enum.
      def values
        constants.map { |c| const_get(c) }.select { |v| v.is_a?(String) }.freeze
      end

      # @param value [String, nil] a wire value.
      # @return [Boolean] whether +value+ is a recognized member of this enum.
      def valid?(value)
        values.include?(value)
      end

      # Normalize an incoming wire value. Known values pass through as-is;
      # unknown (but non-nil) values are preserved verbatim for
      # forward-compatibility; +nil+ stays +nil+.
      #
      # @param value [String, nil]
      # @return [String, nil]
      def cast(value)
        value
      end
    end

    # Envelope lifecycle status.
    module EnvelopeStatus
      extend Base
      DRAFT     = "draft"
      ESTAMPING = "estamping"
      PENDING   = "pending"
      COMPLETED = "completed"
      REJECTED  = "rejected"
      EXPIRED   = "expired"
      FAILED    = "failed"
    end

    # The role a recipient plays on an envelope.
    module RecipientRole
      extend Base
      SIGNER   = "signer"
      APPROVER = "approver"
      CC       = "cc"
    end

    # How a recipient signs.
    module SignatureMethod
      extend Base
      ELECTRONIC  = "electronic"
      DSC_USB     = "dsc_usb"
      AADHAAR_OTP = "aadhaar_otp"
      AADHAAR_BIOMETRIC = "aadhaar_biometric"
      ALL         = "all"
    end

    # How a recipient's identity is verified before signing.
    module VerificationMethod
      extend Base
      LINK_ONLY          = "link_only"
      EMAIL_VERIFICATION = "email_verification"
      WHATSAPP_VERIFICATION = "whatsapp_verification"
      EMAIL_OR_WHATSAPP_VERIFICATION = "email_or_whatsapp_verification"
    end

    # Whether recipients act sequentially or in parallel.
    module WorkflowMode
      extend Base
      SEQUENTIAL = "sequential"
      PARALLEL   = "parallel"
    end

    # When email notifications are sent to recipients. Default: +ALL+.
    module EmailNotificationPreference
      extend Base
      ALL             = "all"
      COMPLETION_ONLY = "completion_only"
      NONE            = "none"
    end

    # When WhatsApp notifications are sent to recipients. Default: +NONE+.
    module WhatsappNotificationPreference
      extend Base
      ALL             = "all"
      COMPLETION_ONLY = "completion_only"
      NONE            = "none"
    end

    # Interactive form-field type.
    module FieldType
      extend Base
      TEXT      = "text"
      TEXTAREA  = "textarea"
      EMAIL     = "email"
      NUMBER    = "number"
      DATE      = "date"
      CHECKBOX  = "checkbox"
      RADIO     = "radio"
      DROPDOWN  = "dropdown"
      SIGNATURE = "signature"
      IMAGE = "image"
      STAMP = "stamp"
    end

    # Recipient action status (response-only).
    module RecipientStatus
      extend Base
      PENDING  = "pending"
      SIGNED   = "signed"
      APPROVED = "approved"
      REJECTED = "rejected"
      EXPIRED = "expired"
    end

    # Template lifecycle status.
    module TemplateStatus
      extend Base
      ACTIVE   = "active"
      ARCHIVED = "archived"
    end

    # Credit transaction type.
    module CreditTransactionType
      extend Base
      CONSUME = "consume"
      ADD     = "add"
      REFUND  = "refund"
    end

    # Origin of a credit transaction.
    module CreditTransactionSource
      extend Base
      API     = "api"
      BILLING = "billing"
      DASHBOARD = "dashboard"
    end

    # Text-based signature placement position relative to the found text.
    module TextPlacementPosition
      extend Base
      ABOVE = "above"
      BELOW = "below"
    end

    # Radio-group layout strategy.
    module RadioLayout
      extend Base
      AUTO   = "AUTO"
      MANUAL = "MANUAL"
    end

    # Radio-group stacking direction (AUTO layout).
    module RadioDirection
      extend Base
      VERTICAL   = "VERTICAL"
      HORIZONTAL = "HORIZONTAL"
    end

    # Form-field font family.
    module FontFamily
      extend Base
      SANS_SERIF = "sans-serif"
      SERIF      = "serif"
      MONOSPACE  = "monospace"
    end

    # Form-field font weight.
    module FontWeight
      extend Base
      NORMAL = "normal"
      BOLD   = "bold"
    end

    # Form-field font style.
    module FontStyle
      extend Base
      NORMAL = "normal"
      ITALIC = "italic"
    end
  end
end
