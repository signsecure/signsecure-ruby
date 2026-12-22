# frozen_string_literal: true

require_relative "base"

module SignSecure
  module Models
    # Workflow settings for an envelope or template: signing order, verification,
    # message, redirect URL, and notification preferences.
    class WorkflowConfig
      # @return [String, nil] {Enums::WorkflowMode} — +sequential+ or +parallel+.
      attr_reader :mode
      # @return [String, nil] {Enums::VerificationMethod}.
      attr_reader :verification_method
      # @return [String, nil] a message shown to recipients.
      attr_reader :message
      # @return [String, nil] URL to redirect recipients to after completion.
      attr_reader :redirect_url
      # @return [String, nil] {Enums::EmailNotificationPreference} (default +all+).
      attr_reader :email_notifications
      # @return [String, nil] {Enums::WhatsappNotificationPreference}
      #   (default +none+).
      attr_reader :whatsapp_notifications

      # @param mode [String, nil]
      # @param verification_method [String, nil]
      # @param message [String, nil]
      # @param redirect_url [String, nil]
      # @param email_notifications [String, nil]
      # @param whatsapp_notifications [String, nil]
      def initialize(mode: nil, verification_method: nil, message: nil,
                     redirect_url: nil, email_notifications: nil,
                     whatsapp_notifications: nil)
        @mode                   = mode
        @verification_method    = verification_method
        @message                = message
        @redirect_url           = redirect_url
        @email_notifications    = email_notifications
        @whatsapp_notifications = whatsapp_notifications
      end

      # @param hash [Hash, nil]
      # @return [WorkflowConfig, nil]
      def self.from_hash(hash)
        return nil if hash.nil?

        f = Base.method(:fetch)
        new(
          mode:                   f.call(hash, "mode"),
          verification_method:    f.call(hash, "verificationMethod"),
          message:                f.call(hash, "message"),
          redirect_url:           f.call(hash, "redirectUrl"),
          email_notifications:    f.call(hash, "emailNotifications"),
          whatsapp_notifications: f.call(hash, "whatsappNotifications")
        )
      end

      # @return [Hash]
      def to_h
        Base.compact(
          "mode"                   => mode,
          "verificationMethod"     => verification_method,
          "message"                => message,
          "redirectUrl"            => redirect_url,
          "emailNotifications"     => email_notifications,
          "whatsappNotifications"  => whatsapp_notifications
        )
      end
    end
  end
end
