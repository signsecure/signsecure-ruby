# frozen_string_literal: true

require_relative "base"
require_relative "recipient_input"
require_relative "workflow_config"
require_relative "presigned_post_upload"

module SignSecure
  module Models
    # Request body for +envelopes.create+ (+POST /envelopes+).
    class CreateEnvelopeRequest
      # @return [String] name for the PDF file (e.g. +contract.pdf+).
      attr_reader :file_name
      # @return [String, nil] envelope title (defaults to +file_name+).
      attr_reader :title
      # @return [Array<RecipientInput>, nil] recipients to add up front.
      attr_reader :recipients
      # @return [WorkflowConfig, nil] workflow configuration.
      attr_reader :workflow

      # @param file_name [String]
      # @param title [String, nil]
      # @param recipients [Array<RecipientInput>, nil]
      # @param workflow [WorkflowConfig, nil]
      def initialize(file_name:, title: nil, recipients: nil, workflow: nil)
        @file_name  = file_name
        @title      = title
        @recipients = recipients
        @workflow   = workflow
      end

      # @param hash [Hash, nil]
      # @return [CreateEnvelopeRequest, nil]
      def self.from_hash(hash)
        return nil if hash.nil?

        f = Base.method(:fetch)
        new(
          file_name:  f.call(hash, "fileName"),
          title:      f.call(hash, "title"),
          recipients: Base.map_array(f.call(hash, "recipients"), RecipientInput),
          workflow:   WorkflowConfig.from_hash(f.call(hash, "workflow"))
        )
      end

      # @return [Hash]
      def to_h
        Base.compact(
          "fileName"   => file_name,
          "title"      => title,
          "recipients" => recipients,
          "workflow"   => workflow
        )
      end
    end

    # Response from +envelopes.create+. Carries the {PresignedPostUpload} used to
    # upload the PDF.
    class CreateEnvelopeResponse
      # @return [String] envelope id.
      attr_reader :id
      # @return [String] envelope title.
      attr_reader :title
      # @return [String] file name.
      attr_reader :file_name
      # @return [String] envelope status (e.g. +draft+).
      attr_reader :status
      # @return [String] storage file key.
      attr_reader :file_key
      # @return [PresignedPostUpload] presigned upload configuration.
      attr_reader :upload
      # @return [Integer] seconds until the upload URL expires.
      attr_reader :expires_in
      # @return [Integer] maximum file size in bytes.
      attr_reader :max_file_size
      # @return [String] ISO-8601 creation timestamp.
      attr_reader :created_at
      # @return [Integer] number of recipients added at creation.
      attr_reader :recipients_added

      # @param id [String, nil]
      # @param title [String, nil]
      # @param file_name [String, nil]
      # @param status [String, nil]
      # @param file_key [String, nil]
      # @param upload [PresignedPostUpload, nil]
      # @param expires_in [Integer, nil]
      # @param max_file_size [Integer, nil]
      # @param created_at [String, nil]
      # @param recipients_added [Integer, nil]
      def initialize(id: nil, title: nil, file_name: nil, status: nil, file_key: nil,
                     upload: nil, expires_in: nil, max_file_size: nil,
                     created_at: nil, recipients_added: nil)
        @id               = id
        @title            = title
        @file_name        = file_name
        @status           = status
        @file_key         = file_key
        @upload           = upload
        @expires_in       = expires_in
        @max_file_size    = max_file_size
        @created_at       = created_at
        @recipients_added = recipients_added
      end

      # @param hash [Hash, nil]
      # @return [CreateEnvelopeResponse, nil]
      def self.from_hash(hash)
        return nil if hash.nil?

        f = Base.method(:fetch)
        new(
          id:               f.call(hash, "id"),
          title:            f.call(hash, "title"),
          file_name:        f.call(hash, "fileName"),
          status:           f.call(hash, "status"),
          file_key:         f.call(hash, "fileKey"),
          upload:           PresignedPostUpload.from_hash(f.call(hash, "upload")),
          expires_in:       f.call(hash, "expiresIn"),
          max_file_size:    f.call(hash, "maxFileSize"),
          created_at:       f.call(hash, "createdAt"),
          recipients_added: f.call(hash, "recipientsAdded")
        )
      end

      # @return [Hash]
      def to_h
        Base.compact(
          "id"              => id,
          "title"           => title,
          "fileName"        => file_name,
          "status"          => status,
          "fileKey"         => file_key,
          "upload"          => upload,
          "expiresIn"       => expires_in,
          "maxFileSize"     => max_file_size,
          "createdAt"       => created_at,
          "recipientsAdded" => recipients_added
        )
      end
    end

    # A full envelope (response model for +envelopes.get+).
    class Envelope
      # @return [String] envelope id.
      attr_reader :id
      # @return [String] envelope title.
      attr_reader :title
      # @return [String] {Enums::EnvelopeStatus}.
      attr_reader :status
      # @return [String] storage file key.
      attr_reader :file_key
      # @return [String] ISO-8601 creation timestamp.
      attr_reader :created_at
      # @return [String] ISO-8601 last-update timestamp.
      attr_reader :updated_at

      # @param id [String, nil]
      # @param title [String, nil]
      # @param status [String, nil]
      # @param file_key [String, nil]
      # @param created_at [String, nil]
      # @param updated_at [String, nil]
      def initialize(id: nil, title: nil, status: nil, file_key: nil,
                     created_at: nil, updated_at: nil)
        @id         = id
        @title      = title
        @status     = status
        @file_key   = file_key
        @created_at = created_at
        @updated_at = updated_at
      end

      # @param hash [Hash, nil]
      # @return [Envelope, nil]
      def self.from_hash(hash)
        return nil if hash.nil?

        f = Base.method(:fetch)
        new(
          id:         f.call(hash, "id"),
          title:      f.call(hash, "title"),
          status:     f.call(hash, "status"),
          file_key:   f.call(hash, "fileKey"),
          created_at: f.call(hash, "createdAt"),
          updated_at: f.call(hash, "updatedAt")
        )
      end

      # @return [Hash]
      def to_h
        Base.compact(
          "id"        => id,
          "title"     => title,
          "status"    => status,
          "fileKey"   => file_key,
          "createdAt" => created_at,
          "updatedAt" => updated_at
        )
      end
    end

    # A summarized envelope as returned by +envelopes.list+.
    class EnvelopeSummary
      # @return [String] envelope id.
      attr_reader :id
      # @return [String] envelope title.
      attr_reader :title
      # @return [String] {Enums::EnvelopeStatus}.
      attr_reader :status
      # @return [String] ISO-8601 creation timestamp.
      attr_reader :created_at
      # @return [String] ISO-8601 last-update timestamp.
      attr_reader :updated_at
      # @return [Integer] total number of recipients.
      attr_reader :total_recipients
      # @return [Integer] number of completed recipient actions.
      attr_reader :completed_actions

      # @param id [String, nil]
      # @param title [String, nil]
      # @param status [String, nil]
      # @param created_at [String, nil]
      # @param updated_at [String, nil]
      # @param total_recipients [Integer, nil]
      # @param completed_actions [Integer, nil]
      def initialize(id: nil, title: nil, status: nil, created_at: nil,
                     updated_at: nil, total_recipients: nil, completed_actions: nil)
        @id                = id
        @title             = title
        @status            = status
        @created_at        = created_at
        @updated_at        = updated_at
        @total_recipients  = total_recipients
        @completed_actions = completed_actions
      end

      # @param hash [Hash, nil]
      # @return [EnvelopeSummary, nil]
      def self.from_hash(hash)
        return nil if hash.nil?

        f = Base.method(:fetch)
        new(
          id:                f.call(hash, "id"),
          title:             f.call(hash, "title"),
          status:            f.call(hash, "status"),
          created_at:        f.call(hash, "createdAt"),
          updated_at:        f.call(hash, "updatedAt"),
          total_recipients:  f.call(hash, "totalRecipients"),
          completed_actions: f.call(hash, "completedActions")
        )
      end

      # @return [Hash]
      def to_h
        Base.compact(
          "id"               => id,
          "title"            => title,
          "status"           => status,
          "createdAt"        => created_at,
          "updatedAt"        => updated_at,
          "totalRecipients"  => total_recipients,
          "completedActions" => completed_actions
        )
      end
    end
  end
end
