# frozen_string_literal: true

require_relative "base"

module SignSecure
  module Models
    # A recipient entry within a {SendEnvelopeResponse}.
    class SentRecipient
      # @return [String, nil] recipient id.
      attr_reader :id
      # @return [String, nil] recipient name.
      attr_reader :name
      # @return [String, nil] recipient email.
      attr_reader :email
      # @return [String, nil] recipient role.
      attr_reader :role
      # @return [Integer, nil] signing order.
      attr_reader :order
      # @return [String, nil] recipient status.
      attr_reader :status
      # @return [String, nil] the signing action URL for this recipient.
      attr_reader :action_url

      # @param id [String, nil]
      # @param name [String, nil]
      # @param email [String, nil]
      # @param role [String, nil]
      # @param order [Integer, nil]
      # @param status [String, nil]
      # @param action_url [String, nil]
      def initialize(id: nil, name: nil, email: nil, role: nil, order: nil,
                     status: nil, action_url: nil)
        @id         = id
        @name       = name
        @email      = email
        @role       = role
        @order      = order
        @status     = status
        @action_url = action_url
      end

      # @param hash [Hash, nil]
      # @return [SentRecipient, nil]
      def self.from_hash(hash)
        return nil if hash.nil?

        f = Base.method(:fetch)
        new(
          id:         f.call(hash, "id"),
          name:       f.call(hash, "name"),
          email:      f.call(hash, "email"),
          role:       f.call(hash, "role"),
          order:      f.call(hash, "order"),
          status:     f.call(hash, "status"),
          action_url: f.call(hash, "actionUrl")
        )
      end

      # @return [Hash]
      def to_h
        Base.compact(
          "id"        => id,
          "name"      => name,
          "email"     => email,
          "role"      => role,
          "order"     => order,
          "status"    => status,
          "actionUrl" => action_url
        )
      end
    end

    # The workflow summary echoed back in a {SendEnvelopeResponse}.
    class SentWorkflow
      # @return [String, nil] {Enums::WorkflowMode}.
      attr_reader :mode
      # @return [String, nil] {Enums::VerificationMethod}.
      attr_reader :verification_method
      # @return [String, nil] workflow message.
      attr_reader :message
      # @return [Numeric, nil] reminder cadence in hours.
      attr_reader :reminder_every_hours
      # @return [String, nil] ISO-8601 expiry timestamp.
      attr_reader :expires_at
      # @return [String, nil] {Enums::EmailNotificationPreference}.
      attr_reader :email_notifications
      # @return [String, nil] {Enums::WhatsappNotificationPreference}.
      attr_reader :whatsapp_notifications

      # @param mode [String, nil]
      # @param verification_method [String, nil]
      # @param message [String, nil]
      # @param reminder_every_hours [Numeric, nil]
      # @param expires_at [String, nil]
      # @param email_notifications [String, nil]
      # @param whatsapp_notifications [String, nil]
      def initialize(mode: nil, verification_method: nil, message: nil,
                     reminder_every_hours: nil, expires_at: nil,
                     email_notifications: nil, whatsapp_notifications: nil)
        @mode                   = mode
        @verification_method    = verification_method
        @message                = message
        @reminder_every_hours   = reminder_every_hours
        @expires_at             = expires_at
        @email_notifications    = email_notifications
        @whatsapp_notifications = whatsapp_notifications
      end

      # @param hash [Hash, nil]
      # @return [SentWorkflow, nil]
      def self.from_hash(hash)
        return nil if hash.nil?

        f = Base.method(:fetch)
        new(
          mode:                   f.call(hash, "mode"),
          verification_method:    f.call(hash, "verificationMethod"),
          message:                f.call(hash, "message"),
          reminder_every_hours:   f.call(hash, "reminderEveryHours"),
          expires_at:             f.call(hash, "expiresAt"),
          email_notifications:    f.call(hash, "emailNotifications"),
          whatsapp_notifications: f.call(hash, "whatsappNotifications")
        )
      end

      # @return [Hash]
      def to_h
        Base.compact(
          "mode"                  => mode,
          "verificationMethod"    => verification_method,
          "message"               => message,
          "reminderEveryHours"    => reminder_every_hours,
          "expiresAt"             => expires_at,
          "emailNotifications"    => email_notifications,
          "whatsappNotifications" => whatsapp_notifications
        )
      end
    end

    # Response from +envelopes.send+.
    class SendEnvelopeResponse
      # @return [String, nil] human-readable message.
      attr_reader :message
      # @return [String, nil] the envelope id.
      attr_reader :envelope_id
      # @return [String, nil] envelope status after sending (e.g. +pending+).
      attr_reader :status
      # @return [Array<SentRecipient>, nil] recipients with action URLs.
      attr_reader :recipients
      # @return [SentWorkflow, nil] the workflow summary.
      attr_reader :workflow

      # @param message [String, nil]
      # @param envelope_id [String, nil]
      # @param status [String, nil]
      # @param recipients [Array<SentRecipient>, nil]
      # @param workflow [SentWorkflow, nil]
      def initialize(message: nil, envelope_id: nil, status: nil, recipients: nil, workflow: nil)
        @message     = message
        @envelope_id = envelope_id
        @status      = status
        @recipients  = recipients
        @workflow    = workflow
      end

      # @param hash [Hash, nil]
      # @return [SendEnvelopeResponse, nil]
      def self.from_hash(hash)
        return nil if hash.nil?

        f = Base.method(:fetch)
        new(
          message:     f.call(hash, "message"),
          envelope_id: f.call(hash, "envelopeId"),
          status:      f.call(hash, "status"),
          recipients:  Base.map_array(f.call(hash, "recipients"), SentRecipient),
          workflow:    SentWorkflow.from_hash(f.call(hash, "workflow"))
        )
      end

      # @return [Hash]
      def to_h
        Base.compact(
          "message"    => message,
          "envelopeId" => envelope_id,
          "status"     => status,
          "recipients" => recipients,
          "workflow"   => workflow
        )
      end
    end

    # A recipient's progress within a {SigningProgress} response.
    class SigningProgressRecipient
      # @return [String, nil] recipient name.
      attr_reader :name
      # @return [String, nil] recipient email.
      attr_reader :email
      # @return [String, nil] +signed+ / +pending+ / +rejected+.
      attr_reader :status
      # @return [String, nil] ISO-8601 timestamp when signed.
      attr_reader :signed_at
      # @return [Integer, nil] signing order.
      attr_reader :order

      # @param name [String, nil]
      # @param email [String, nil]
      # @param status [String, nil]
      # @param signed_at [String, nil]
      # @param order [Integer, nil]
      def initialize(name: nil, email: nil, status: nil, signed_at: nil, order: nil)
        @name      = name
        @email     = email
        @status    = status
        @signed_at = signed_at
        @order     = order
      end

      # @param hash [Hash, nil]
      # @return [SigningProgressRecipient, nil]
      def self.from_hash(hash)
        return nil if hash.nil?

        f = Base.method(:fetch)
        new(
          name:      f.call(hash, "name"),
          email:     f.call(hash, "email"),
          status:    f.call(hash, "status"),
          signed_at: f.call(hash, "signedAt"),
          order:     f.call(hash, "order")
        )
      end

      # @return [Hash]
      def to_h
        Base.compact(
          "name"     => name,
          "email"    => email,
          "status"   => status,
          "signedAt" => signed_at,
          "order"    => order
        )
      end
    end

    # Response from +envelopes.getStatus+ — the signing progress of an envelope.
    class SigningProgress
      # @return [String, nil] the envelope id.
      attr_reader :envelope_id
      # @return [String, nil] {Enums::EnvelopeStatus}.
      attr_reader :status
      # @return [Integer, nil] total number of recipients.
      attr_reader :total_recipients
      # @return [Integer, nil] number of completed recipient actions.
      attr_reader :completed_count
      # @return [Numeric, nil] completion percentage (0–100).
      attr_reader :percentage
      # @return [Array<SigningProgressRecipient>, nil] per-recipient progress.
      attr_reader :recipients

      # @param envelope_id [String, nil]
      # @param status [String, nil]
      # @param total_recipients [Integer, nil]
      # @param completed_count [Integer, nil]
      # @param percentage [Numeric, nil]
      # @param recipients [Array<SigningProgressRecipient>, nil]
      def initialize(envelope_id: nil, status: nil, total_recipients: nil,
                     completed_count: nil, percentage: nil, recipients: nil)
        @envelope_id      = envelope_id
        @status           = status
        @total_recipients = total_recipients
        @completed_count  = completed_count
        @percentage       = percentage
        @recipients       = recipients
      end

      # @param hash [Hash, nil]
      # @return [SigningProgress, nil]
      def self.from_hash(hash)
        return nil if hash.nil?

        f = Base.method(:fetch)
        new(
          envelope_id:      f.call(hash, "envelopeId"),
          status:           f.call(hash, "status"),
          total_recipients: f.call(hash, "totalRecipients"),
          completed_count:  f.call(hash, "completedCount"),
          percentage:       f.call(hash, "percentage"),
          recipients:       Base.map_array(f.call(hash, "recipients"), SigningProgressRecipient)
        )
      end

      # @return [Hash]
      def to_h
        Base.compact(
          "envelopeId"      => envelope_id,
          "status"          => status,
          "totalRecipients" => total_recipients,
          "completedCount"  => completed_count,
          "percentage"      => percentage,
          "recipients"      => recipients
        )
      end
    end
  end
end
