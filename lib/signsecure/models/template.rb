# frozen_string_literal: true

require_relative "base"
require_relative "recipient"
require_relative "recipient_input"
require_relative "workflow_config"
require_relative "form_field"
require_relative "presigned_post_upload"

module SignSecure
  module Models
    # Request body for +templates.create+.
    #
    # Use field hashes with +id+, +fieldKey+, and +assignee+ for templates.
    class CreateTemplateRequest
      # @return [String] template name.
      attr_reader :name
      # @return [String] name for the PDF file (e.g. +nda-template.pdf+).
      attr_reader :file_name
      # @return [String, nil] template description.
      attr_reader :description
      # @return [Array<RecipientInput>, nil] template recipients.
      attr_reader :recipients
      # @return [WorkflowConfig, nil] workflow configuration.
      attr_reader :workflow
      # @return [Array<Hash>, nil] template fields.
      attr_reader :form_fields

      # @param name [String]
      # @param file_name [String]
      # @param description [String, nil]
      # @param recipients [Array<RecipientInput>, nil]
      # @param workflow [WorkflowConfig, nil]
      # @param form_fields [Array<Hash>, nil]
      def initialize(name:, file_name:, description: nil, recipients: nil,
                     workflow: nil, form_fields: nil)
        @name        = name
        @file_name   = file_name
        @description = description
        @recipients  = recipients
        @workflow    = workflow
        @form_fields = form_fields
      end

      # @param hash [Hash, nil]
      # @return [CreateTemplateRequest, nil]
      def self.from_hash(hash)
        return nil if hash.nil?

        f = Base.method(:fetch)
        new(
          name:        f.call(hash, "name"),
          file_name:   f.call(hash, "fileName"),
          description: f.call(hash, "description"),
          recipients:  Base.map_array(f.call(hash, "recipients"), RecipientInput),
          workflow:    WorkflowConfig.from_hash(f.call(hash, "workflow")),
          form_fields: f.call(hash, "formFields")
        )
      end

      # @return [Hash]
      def to_h
        Base.compact(
          "name"        => name,
          "fileName"    => file_name,
          "description" => description,
          "recipients"  => recipients,
          "workflow"    => workflow,
          "formFields"  => form_fields
        )
      end
    end

    # Response from +templates.create+. Carries the {PresignedPostUpload}.
    class CreateTemplateResponse
      # @return [String, nil] template id.
      attr_reader :id
      # @return [String, nil] template name.
      attr_reader :name
      # @return [String, nil] file name.
      attr_reader :file_name
      # @return [String, nil] storage file key.
      attr_reader :file_key
      # @return [PresignedPostUpload, nil] presigned upload configuration.
      attr_reader :upload
      # @return [Integer, nil] seconds until the upload URL expires.
      attr_reader :expires_in
      # @return [Integer, nil] maximum file size in bytes.
      attr_reader :max_file_size
      # @return [String, nil] ISO-8601 creation timestamp.
      attr_reader :created_at
      # @return [Integer, nil] number of recipients on the template.
      attr_reader :recipients_count

      # @param id [String, nil]
      # @param name [String, nil]
      # @param file_name [String, nil]
      # @param file_key [String, nil]
      # @param upload [PresignedPostUpload, nil]
      # @param expires_in [Integer, nil]
      # @param max_file_size [Integer, nil]
      # @param created_at [String, nil]
      # @param recipients_count [Integer, nil]
      def initialize(id: nil, name: nil, file_name: nil, file_key: nil, upload: nil,
                     expires_in: nil, max_file_size: nil, created_at: nil,
                     recipients_count: nil)
        @id               = id
        @name             = name
        @file_name        = file_name
        @file_key         = file_key
        @upload           = upload
        @expires_in       = expires_in
        @max_file_size    = max_file_size
        @created_at       = created_at
        @recipients_count = recipients_count
      end

      # @param hash [Hash, nil]
      # @return [CreateTemplateResponse, nil]
      def self.from_hash(hash)
        return nil if hash.nil?

        f = Base.method(:fetch)
        new(
          id:               f.call(hash, "id"),
          name:             f.call(hash, "name"),
          file_name:        f.call(hash, "fileName"),
          file_key:         f.call(hash, "fileKey"),
          upload:           PresignedPostUpload.from_hash(f.call(hash, "upload")),
          expires_in:       f.call(hash, "expiresIn"),
          max_file_size:    f.call(hash, "maxFileSize"),
          created_at:       f.call(hash, "createdAt"),
          recipients_count: f.call(hash, "recipientsCount")
        )
      end

      # @return [Hash]
      def to_h
        Base.compact(
          "id"              => id,
          "name"            => name,
          "fileName"        => file_name,
          "fileKey"         => file_key,
          "upload"          => upload,
          "expiresIn"       => expires_in,
          "maxFileSize"     => max_file_size,
          "createdAt"       => created_at,
          "recipientsCount" => recipients_count
        )
      end
    end

    # A full template (response model for +templates.get+).
    class Template
      # @return [String, nil] template id.
      attr_reader :id
      # @return [String, nil] template name.
      attr_reader :name
      # @return [String, nil] template description.
      attr_reader :description
      # @return [String, nil] file name.
      attr_reader :file_name
      # @return [Integer, nil] file size in bytes.
      attr_reader :file_size
      # @return [String, nil] {Enums::TemplateStatus}.
      attr_reader :status
      # @return [Array<Recipient>, nil] template recipients.
      attr_reader :recipients, :form_fields
      # @return [WorkflowConfig, nil] workflow configuration.
      attr_reader :workflow
      # @return [Integer, nil] number of times the template has been used.
      attr_reader :usage_count
      # @return [String, nil] ISO-8601 timestamp of last use.
      attr_reader :last_used_at
      # @return [String, nil] ISO-8601 creation timestamp.
      attr_reader :created_at
      # @return [String, nil] ISO-8601 last-update timestamp.
      attr_reader :updated_at

      # rubocop:disable Metrics/ParameterLists

      # @param id [String, nil]
      # @param name [String, nil]
      # @param description [String, nil]
      # @param file_name [String, nil]
      # @param file_size [Integer, nil]
      # @param status [String, nil]
      # @param recipients [Array<Recipient>, nil]
      # @param workflow [WorkflowConfig, nil]
      # @param usage_count [Integer, nil]
      # @param last_used_at [String, nil]
      # @param created_at [String, nil]
      # @param updated_at [String, nil]
      def initialize(id: nil, name: nil, description: nil, file_name: nil,
                     file_size: nil, status: nil, recipients: nil, workflow: nil, form_fields: nil,
                     usage_count: nil, last_used_at: nil, created_at: nil, updated_at: nil)
        @id           = id
        @name         = name
        @description  = description
        @file_name    = file_name
        @file_size    = file_size
        @status       = status
        @recipients   = recipients
        @form_fields  = form_fields
        @workflow     = workflow
        @usage_count  = usage_count
        @last_used_at = last_used_at
        @created_at   = created_at
        @updated_at   = updated_at
      end
      # rubocop:enable Metrics/ParameterLists

      # @param hash [Hash, nil]
      # @return [Template, nil]
      def self.from_hash(hash)
        return nil if hash.nil?

        f = Base.method(:fetch)
        new(
          id:           f.call(hash, "id"),
          name:         f.call(hash, "name"),
          description:  f.call(hash, "description"),
          file_name:    f.call(hash, "fileName"),
          file_size:    f.call(hash, "fileSize"),
          status:       f.call(hash, "status"),
          recipients:   Base.map_array(f.call(hash, "recipients"), Recipient),
          form_fields:  f.call(hash, "formFields"),
          workflow:     WorkflowConfig.from_hash(f.call(hash, "workflow")),
          usage_count:  f.call(hash, "usageCount"),
          last_used_at: f.call(hash, "lastUsedAt"),
          created_at:   f.call(hash, "createdAt"),
          updated_at:   f.call(hash, "updatedAt")
        )
      end

      # @return [Hash]
      def to_h
        Base.compact(
          "id"          => id,
          "name"        => name,
          "description" => description,
          "fileName"    => file_name,
          "fileSize"    => file_size,
          "status"      => status,
          "recipients"  => recipients,
          "formFields"  => form_fields,
          "workflow"    => workflow,
          "usageCount"  => usage_count,
          "lastUsedAt"  => last_used_at,
          "createdAt"   => created_at,
          "updatedAt"   => updated_at
        )
      end
    end

    # A summarized template as returned by +templates.list+.
    class TemplateSummary
      # @return [String, nil] template id.
      attr_reader :id
      # @return [String, nil] template name.
      attr_reader :name
      # @return [String, nil] template description.
      attr_reader :description
      # @return [String, nil] file name.
      attr_reader :file_name
      # @return [String, nil] {Enums::TemplateStatus}.
      attr_reader :status
      # @return [Integer, nil] number of times the template has been used.
      attr_reader :usage_count
      # @return [Integer, nil] number of recipients.
      attr_reader :recipients_count
      # @return [String, nil] ISO-8601 creation timestamp.
      attr_reader :created_at
      # @return [String, nil] ISO-8601 last-update timestamp.
      attr_reader :updated_at

      # @param id [String, nil]
      # @param name [String, nil]
      # @param description [String, nil]
      # @param file_name [String, nil]
      # @param status [String, nil]
      # @param usage_count [Integer, nil]
      # @param recipients_count [Integer, nil]
      # @param created_at [String, nil]
      # @param updated_at [String, nil]
      def initialize(id: nil, name: nil, description: nil, file_name: nil,
                     status: nil, usage_count: nil, recipients_count: nil,
                     created_at: nil, updated_at: nil)
        @id               = id
        @name             = name
        @description      = description
        @file_name        = file_name
        @status           = status
        @usage_count      = usage_count
        @recipients_count = recipients_count
        @created_at       = created_at
        @updated_at       = updated_at
      end

      # @param hash [Hash, nil]
      # @return [TemplateSummary, nil]
      def self.from_hash(hash)
        return nil if hash.nil?

        f = Base.method(:fetch)
        new(
          id:               f.call(hash, "id"),
          name:             f.call(hash, "name"),
          description:      f.call(hash, "description"),
          file_name:        f.call(hash, "fileName"),
          status:           f.call(hash, "status"),
          usage_count:      f.call(hash, "usageCount"),
          recipients_count: f.call(hash, "recipientsCount"),
          created_at:       f.call(hash, "createdAt"),
          updated_at:       f.call(hash, "updatedAt")
        )
      end

      # @return [Hash]
      def to_h
        Base.compact(
          "id"              => id,
          "name"            => name,
          "description"     => description,
          "fileName"        => file_name,
          "status"          => status,
          "usageCount"      => usage_count,
          "recipientsCount" => recipients_count,
          "createdAt"       => created_at,
          "updatedAt"       => updated_at
        )
      end
    end
  end
end
