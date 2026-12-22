# frozen_string_literal: true

require_relative "base"
require_relative "workflow_config"
require_relative "presigned_post_upload"
require_relative "recipient"
require_relative "recipient_input"
require_relative "form_field"

module SignSecure
  module Models
    # Request body for +envelopes.update+ (+PATCH /envelopes/{envelopeId}+).
    class UpdateEnvelopeRequest
      # @return [String] the new envelope title (required).
      attr_reader :title

      # @param title [String] the new envelope title.
      def initialize(title:)
        @title = title
      end

      # @param hash [Hash, nil]
      # @return [UpdateEnvelopeRequest, nil]
      def self.from_hash(hash)
        return nil if hash.nil?

        new(title: Base.fetch(hash, "title"))
      end

      # @return [Hash]
      def to_h
        Base.compact("title" => title)
      end
    end

    # Response from +envelopes.update+.
    class UpdateEnvelopeResponse
      # @return [String, nil] the envelope id.
      attr_reader :id
      # @return [String, nil] the updated title.
      attr_reader :title
      # @return [String, nil] ISO-8601 last-update timestamp.
      attr_reader :updated_at

      # @param id [String, nil]
      # @param title [String, nil]
      # @param updated_at [String, nil]
      def initialize(id: nil, title: nil, updated_at: nil)
        @id         = id
        @title      = title
        @updated_at = updated_at
      end

      # @param hash [Hash, nil]
      # @return [UpdateEnvelopeResponse, nil]
      def self.from_hash(hash)
        return nil if hash.nil?

        f = Base.method(:fetch)
        new(
          id:         f.call(hash, "id"),
          title:      f.call(hash, "title"),
          updated_at: f.call(hash, "updatedAt")
        )
      end

      # @return [Hash]
      def to_h
        Base.compact(
          "id"        => id,
          "title"     => title,
          "updatedAt" => updated_at
        )
      end
    end

    # Response from +envelopes.generate_upload_url+
    # (+POST /envelopes/{envelopeId}/uploads+). Carries a fresh
    # {PresignedPostUpload} for re-uploading (or replacing) the envelope PDF.
    class GenerateUploadUrlResponse
      # @return [PresignedPostUpload, nil] the presigned upload configuration.
      attr_reader :upload
      # @return [String, nil] storage file key.
      attr_reader :file_key
      # @return [Integer, nil] seconds until the upload URL expires.
      attr_reader :expires_in
      # @return [Integer, nil] maximum file size in bytes.
      attr_reader :max_file_size

      # @param upload [PresignedPostUpload, nil]
      # @param file_key [String, nil]
      # @param expires_in [Integer, nil]
      # @param max_file_size [Integer, nil]
      def initialize(upload: nil, file_key: nil, expires_in: nil, max_file_size: nil)
        @upload        = upload
        @file_key      = file_key
        @expires_in    = expires_in
        @max_file_size = max_file_size
      end

      # @param hash [Hash, nil]
      # @return [GenerateUploadUrlResponse, nil]
      def self.from_hash(hash)
        return nil if hash.nil?

        f = Base.method(:fetch)
        new(
          upload:        PresignedPostUpload.from_hash(f.call(hash, "upload")),
          file_key:      f.call(hash, "fileKey"),
          expires_in:    f.call(hash, "expiresIn"),
          max_file_size: f.call(hash, "maxFileSize")
        )
      end

      # @return [Hash]
      def to_h
        Base.compact(
          "upload"      => upload,
          "fileKey"     => file_key,
          "expiresIn"   => expires_in,
          "maxFileSize" => max_file_size
        )
      end
    end

    # Response from +envelopes.get_download_url+
    # (+GET /envelopes/{envelopeId}/file+): a short-lived presigned GET URL for
    # the (possibly signed) PDF.
    class DownloadInfo
      # @return [String, nil] the presigned download URL.
      attr_reader :url
      # @return [Integer, nil] seconds until the download URL expires.
      attr_reader :expires_in
      # @return [String, nil] the file name.
      attr_reader :file_name

      # @param url [String, nil]
      # @param expires_in [Integer, nil]
      # @param file_name [String, nil]
      def initialize(url: nil, expires_in: nil, file_name: nil)
        @url        = url
        @expires_in = expires_in
        @file_name  = file_name
      end

      # @param hash [Hash, nil]
      # @return [DownloadInfo, nil]
      def self.from_hash(hash)
        return nil if hash.nil?

        f = Base.method(:fetch)
        new(
          url:        f.call(hash, "url"),
          expires_in: f.call(hash, "expiresIn"),
          file_name:  f.call(hash, "fileName")
        )
      end

      # @return [Hash]
      def to_h
        Base.compact(
          "url"       => url,
          "expiresIn" => expires_in,
          "fileName"  => file_name
        )
      end
    end

    # Response from +envelopes.cancel+ (+POST /envelopes/{envelopeId}/cancel+).
    class CancelSigningResponse
      # @return [String, nil] human-readable message.
      attr_reader :message
      # @return [String, nil] the envelope id.
      attr_reader :envelope_id
      # @return [String, nil] envelope status after cancellation (+rejected+).
      attr_reader :status

      # @param message [String, nil]
      # @param envelope_id [String, nil]
      # @param status [String, nil]
      def initialize(message: nil, envelope_id: nil, status: nil)
        @message     = message
        @envelope_id = envelope_id
        @status      = status
      end

      # @param hash [Hash, nil]
      # @return [CancelSigningResponse, nil]
      def self.from_hash(hash)
        return nil if hash.nil?

        f = Base.method(:fetch)
        new(
          message:     f.call(hash, "message"),
          envelope_id: f.call(hash, "envelopeId"),
          status:      f.call(hash, "status")
        )
      end

      # @return [Hash]
      def to_h
        Base.compact(
          "message"    => message,
          "envelopeId" => envelope_id,
          "status"     => status
        )
      end
    end

    # Response from +recipients.add+ (+POST /envelopes/{envelopeId}/recipients+).
    class AddRecipientsResponse
      # @return [String, nil] human-readable message.
      attr_reader :message
      # @return [Array<Recipient>] the recipients now on the envelope.
      attr_reader :recipients

      # @param message [String, nil]
      # @param recipients [Array<Recipient>, nil]
      def initialize(message: nil, recipients: nil)
        @message    = message
        @recipients = recipients || []
      end

      # @param hash [Hash, nil]
      # @return [AddRecipientsResponse, nil]
      def self.from_hash(hash)
        return nil if hash.nil?

        f = Base.method(:fetch)
        new(
          message:    f.call(hash, "message"),
          recipients: Base.map_array(f.call(hash, "recipients"), Recipient) || []
        )
      end

      # @return [Hash]
      def to_h
        Base.compact(
          "message"    => message,
          "recipients" => recipients
        )
      end
    end

    # Response from +recipients.send_reminder+.
    class SendReminderResponse
      # @return [String, nil] human-readable message.
      attr_reader :message
      # @return [String, nil] the recipient id.
      attr_reader :recipient_id
      # @return [String, nil] the recipient email the reminder was sent to.
      attr_reader :recipient_email
      # @return [Integer, nil] email reminders queued for this recipient.
      attr_reader :reminders_sent, :recipient_phone, :resend_available_at, :deliveries

      # @param message [String, nil]
      # @param recipient_id [String, nil]
      # @param recipient_email [String, nil]
      # @param reminders_sent [Integer, nil]
      def initialize(message: nil, recipient_id: nil, recipient_email: nil, reminders_sent: nil,
                     recipient_phone: nil, deliveries: nil, resend_available_at: nil)
        @recipient_phone = recipient_phone
        @deliveries      = deliveries
        @resend_available_at = resend_available_at
        @message         = message
        @recipient_id    = recipient_id
        @recipient_email = recipient_email
        @reminders_sent  = reminders_sent
      end

      # @param hash [Hash, nil]
      # @return [SendReminderResponse, nil]
      def self.from_hash(hash)
        return nil if hash.nil?

        f = Base.method(:fetch)
        new(
          message:         f.call(hash, "message"),
          recipient_id:    f.call(hash, "recipientId"),
          recipient_email: f.call(hash, "recipientEmail"),
          reminders_sent:  f.call(hash, "remindersSent"),
          recipient_phone: f.call(hash, "recipientPhone"),
          deliveries:      f.call(hash, "deliveries"),
          resend_available_at: f.call(hash, "resendAvailableAt")
        )
      end

      # @return [Hash]
      def to_h
        Base.compact(
          "message"        => message,
          "recipientId"    => recipient_id,
          "recipientEmail" => recipient_email,
          "remindersSent"  => reminders_sent,
          "recipientPhone" => recipient_phone,
          "deliveries"     => deliveries,
          "resendAvailableAt" => resend_available_at
        )
      end
    end

    # Response from +form_fields.save+ (+POST /envelopes/{envelopeId}/fields+).
    class SaveFormFieldsResponse
      # @return [String, nil] human-readable message.
      attr_reader :message
      # @return [Array<FormField>] the fields now on the envelope.
      attr_reader :fields
      # @return [Integer, nil] total number of fields.
      attr_reader :total

      # @param message [String, nil]
      # @param fields [Array<FormField>, nil]
      # @param total [Integer, nil]
      def initialize(message: nil, fields: nil, total: nil)
        @message = message
        @fields  = fields || []
        @total   = total
      end

      # @param hash [Hash, nil]
      # @return [SaveFormFieldsResponse, nil]
      def self.from_hash(hash)
        return nil if hash.nil?

        f = Base.method(:fetch)
        new(
          message: f.call(hash, "message"),
          fields:  Base.map_array(f.call(hash, "fields"), FormField) || [],
          total:   f.call(hash, "total")
        )
      end

      # @return [Hash]
      def to_h
        Base.compact(
          "message" => message,
          "fields"  => fields,
          "total"   => total
        )
      end
    end

    # A flat, non-paginated collection returned by +form_fields.list+ and
    # +form_fields.get_values+: +{ items, total }+ (a plain count, not a
    # {PageInfo}). Includes +Enumerable+ over {#items}.
    class FieldCollection
      include Enumerable

      # @return [Array] the typed items.
      attr_reader :items
      # @return [Integer, nil] total number of items.
      attr_reader :total

      # @param items [Array]
      # @param total [Integer, nil]
      def initialize(items:, total: nil)
        @items = items || []
        @total = total
      end

      # Build a +FieldCollection+ from a +{ items, total }+ body.
      #
      # @param body [Hash, nil]
      # @param model [Class] a model class responding to +from_hash+.
      # @return [FieldCollection]
      def self.from_body(body, model:)
        body ||= {}
        raw = Base.fetch(body, "items") || []
        items = raw.map { |item| model.from_hash(item) }
        new(items: items, total: Base.fetch(body, "total"))
      end

      # Iterate the items.
      #
      # @yieldparam item [Object]
      # @return [Enumerator] when no block is given.
      def each(&block)
        return enum_for(:each) unless block_given?

        items.each(&block)
      end

      # @return [Integer] the number of items on this collection.
      def size
        items.size
      end

      # @return [Hash]
      def to_h
        Base.compact("items" => items, "total" => total)
      end
    end

    # Request body for +templates.update+ (+PATCH /templates/{templateId}+).
    # All fields are optional; only supplied fields are updated.
    class UpdateTemplateRequest
      # @return [String, nil] new template name.
      attr_reader :name
      # @return [String, nil] new template description.
      attr_reader :description
      # @return [WorkflowConfig, nil] new workflow configuration.
      attr_reader :workflow, :status, :form_fields, :recipients

      # @param name [String, nil]
      # @param description [String, nil]
      # @param workflow [WorkflowConfig, nil]
      def initialize(name: nil, description: nil, workflow: nil, status: nil, form_fields: nil, recipients: nil)
        @status      = status
        @form_fields = form_fields
        @recipients  = recipients
        @name        = name
        @description = description
        @workflow    = workflow
      end

      # @param hash [Hash, nil]
      # @return [UpdateTemplateRequest, nil]
      def self.from_hash(hash)
        return nil if hash.nil?

        f = Base.method(:fetch)
        new(
          name:        f.call(hash, "name"),
          recipients:  Base.map_array(f.call(hash, "recipients"), RecipientInput),
          form_fields: f.call(hash, "formFields"),
          status:      f.call(hash, "status"),
          description: f.call(hash, "description"),
          workflow:    WorkflowConfig.from_hash(f.call(hash, "workflow"))
        )
      end

      # @return [Hash]
      def to_h
        Base.compact(
          "name"        => name,
          "status"      => status,
          "formFields"  => form_fields,
          "recipients"  => recipients,
          "description" => description,
          "workflow"    => workflow
        )
      end
    end

    # Response from +templates.update+.
    class UpdateTemplateResponse
      # @return [String, nil] the template id.
      attr_reader :id
      # @return [String, nil] the template name.
      attr_reader :name
      # @return [String, nil] the template description.
      attr_reader :description
      # @return [Integer, nil] number of recipients on the template.
      attr_reader :recipients_count, :form_fields_count, :status
      # @return [String, nil] ISO-8601 last-update timestamp.
      attr_reader :updated_at

      # @param id [String, nil]
      # @param name [String, nil]
      # @param description [String, nil]
      # @param recipients_count [Integer, nil]
      # @param updated_at [String, nil]
      def initialize(id: nil, name: nil, description: nil, recipients_count: nil, updated_at: nil,
                     status: nil, form_fields_count: nil)
        @status = status
        @form_fields_count = form_fields_count
        @id               = id
        @name             = name
        @description      = description
        @recipients_count = recipients_count
        @updated_at       = updated_at
      end

      # @param hash [Hash, nil]
      # @return [UpdateTemplateResponse, nil]
      def self.from_hash(hash)
        return nil if hash.nil?

        f = Base.method(:fetch)
        new(
          id:               f.call(hash, "id"),
          name:             f.call(hash, "name"),
          description:      f.call(hash, "description"),
          recipients_count: f.call(hash, "recipientsCount"),
          form_fields_count: f.call(hash, "formFieldsCount"),
          status: f.call(hash, "status"),
          updated_at:       f.call(hash, "updatedAt")
        )
      end

      # @return [Hash]
      def to_h
        Base.compact(
          "id"              => id,
          "name"            => name,
          "description"     => description,
          "recipientsCount" => recipients_count,
          "formFieldsCount" => form_fields_count,
          "status" => status,
          "updatedAt"       => updated_at
        )
      end
    end

    # A single recipient mapping within a {CreateEnvelopeFromTemplateRequest}:
    # binds a template-recipient placeholder to a concrete person.
    class RecipientMapping
      # @return [String] the template recipient id to bind (required).
      attr_reader :template_recipient_id
      # @return [String] the recipient's display name (required).
      attr_reader :name
      # @return [String, nil] the recipient's email (optional when +phone+ given).
      attr_reader :email
      # @return [String, nil] the recipient's phone in E.164.
      attr_reader :phone

      # @param template_recipient_id [String]
      # @param name [String]
      # @param email [String, nil]
      # @param phone [String, nil]
      def initialize(template_recipient_id:, name:, email: nil, phone: nil)
        @template_recipient_id = template_recipient_id
        @name                  = name
        @email                 = email
        @phone                 = phone
      end

      # @param hash [Hash, nil]
      # @return [RecipientMapping, nil]
      def self.from_hash(hash)
        return nil if hash.nil?

        f = Base.method(:fetch)
        new(
          template_recipient_id: f.call(hash, "templateRecipientId"),
          name:                  f.call(hash, "name"),
          email:                 f.call(hash, "email"),
          phone:                 f.call(hash, "phone")
        )
      end

      # @return [Hash]
      def to_h
        Base.compact(
          "templateRecipientId" => template_recipient_id,
          "name"                => name,
          "email"               => email,
          "phone"               => phone
        )
      end
    end

    # Request body for +templates.create_envelope+
    # (+POST /templates/{templateId}/documents+).
    class CreateEnvelopeFromTemplateRequest
      # @return [String] title for the new envelope (required).
      attr_reader :title
      # @return [Array<RecipientMapping>] recipient bindings (required, non-empty).
      attr_reader :recipient_mapping
      # @return [WorkflowConfig, nil] workflow overrides.
      attr_reader :workflow
      # @return [Array<Hash>, nil] fieldId, fieldKey and value for sender-owned fields.
      attr_reader :prefill_values

      # @param title [String]
      # @param recipient_mapping [Array<RecipientMapping>]
      # @param workflow [WorkflowConfig, nil]
      def initialize(title:, recipient_mapping:, workflow: nil, prefill_values: nil)
        @prefill_values    = prefill_values
        @title             = title
        @recipient_mapping = recipient_mapping
        @workflow          = workflow
      end

      # @param hash [Hash, nil]
      # @return [CreateEnvelopeFromTemplateRequest, nil]
      def self.from_hash(hash)
        return nil if hash.nil?

        f = Base.method(:fetch)
        new(
          title:             f.call(hash, "title"),
          prefill_values:    f.call(hash, "prefillValues"),
          recipient_mapping: Base.map_array(f.call(hash, "recipientMapping"), RecipientMapping) || [],
          workflow:          WorkflowConfig.from_hash(f.call(hash, "workflow"))
        )
      end

      # @return [Hash]
      def to_h
        Base.compact(
          "title"            => title,
          "prefillValues"    => prefill_values,
          "recipientMapping" => recipient_mapping,
          "workflow"         => workflow
        )
      end
    end

    # Response from +templates.create_envelope+.
    class CreateEnvelopeFromTemplateResponse
      # @return [String, nil] the id of the newly created envelope.
      attr_reader :envelope_id
      # @return [String, nil] human-readable message.
      attr_reader :message
      # @return [String, nil] the new envelope's status (e.g. +draft+).
      attr_reader :status

      # @param envelope_id [String, nil]
      # @param message [String, nil]
      # @param status [String, nil]
      def initialize(envelope_id: nil, message: nil, status: nil)
        @envelope_id = envelope_id
        @message     = message
        @status      = status
      end

      # @param hash [Hash, nil]
      # @return [CreateEnvelopeFromTemplateResponse, nil]
      def self.from_hash(hash)
        return nil if hash.nil?

        f = Base.method(:fetch)
        new(
          envelope_id: f.call(hash, "envelopeId"),
          message:     f.call(hash, "message"),
          status:      f.call(hash, "status")
        )
      end

      # @return [Hash]
      def to_h
        Base.compact(
          "envelopeId" => envelope_id,
          "message"    => message,
          "status"     => status
        )
      end
    end

    # Request body for +templates.duplicate+
    # (+POST /templates/{templateId}/copies+). Optional.
    class DuplicateTemplateRequest
      # @return [String, nil] name for the copy (defaults server-side).
      attr_reader :new_name

      # @param new_name [String, nil]
      def initialize(new_name: nil)
        @new_name = new_name
      end

      # @param hash [Hash, nil]
      # @return [DuplicateTemplateRequest, nil]
      def self.from_hash(hash)
        return nil if hash.nil?

        new(new_name: Base.fetch(hash, "newName"))
      end

      # @return [Hash]
      def to_h
        Base.compact("newName" => new_name)
      end
    end

    # Response from +templates.duplicate+.
    class DuplicateTemplateResponse
      # @return [String, nil] the id of the copied template.
      attr_reader :id
      # @return [String, nil] the copy's name.
      attr_reader :name
      # @return [String, nil] ISO-8601 creation timestamp.
      attr_reader :created_at

      # @param id [String, nil]
      # @param name [String, nil]
      # @param created_at [String, nil]
      def initialize(id: nil, name: nil, created_at: nil)
        @id         = id
        @name       = name
        @created_at = created_at
      end

      # @param hash [Hash, nil]
      # @return [DuplicateTemplateResponse, nil]
      def self.from_hash(hash)
        return nil if hash.nil?

        f = Base.method(:fetch)
        new(
          id:         f.call(hash, "id"),
          name:       f.call(hash, "name"),
          created_at: f.call(hash, "createdAt")
        )
      end

      # @return [Hash]
      def to_h
        Base.compact(
          "id"        => id,
          "name"      => name,
          "createdAt" => created_at
        )
      end
    end

    # Response from +health.check+ (+GET /health+).
    class HealthStatus
      # @return [String, nil] service status (e.g. +healthy+).
      attr_reader :status
      # @return [String, nil] ISO-8601 timestamp.
      attr_reader :timestamp
      # @return [String, nil] the API version.
      attr_reader :version

      # @param status [String, nil]
      # @param timestamp [String, nil]
      # @param version [String, nil]
      def initialize(status: nil, timestamp: nil, version: nil)
        @status    = status
        @timestamp = timestamp
        @version   = version
      end

      # @param hash [Hash, nil]
      # @return [HealthStatus, nil]
      def self.from_hash(hash)
        return nil if hash.nil?

        f = Base.method(:fetch)
        new(
          status:    f.call(hash, "status"),
          timestamp: f.call(hash, "timestamp"),
          version:   f.call(hash, "version")
        )
      end

      # @return [Hash]
      def to_h
        Base.compact(
          "status"    => status,
          "timestamp" => timestamp,
          "version"   => version
        )
      end
    end

    # The +endpoints+ map within an {ApiInfo} response.
    class ApiInfoEndpoints
      # @return [String, nil] envelopes endpoint path.
      attr_reader :envelopes
      # @return [String, nil] credits endpoint path.
      attr_reader :credits
      # @return [String, nil] templates endpoint path.
      attr_reader :templates
      # @return [String, nil] webhooks is retained for older API responses.
      attr_reader :webhooks, :workflows, :estamping, :reports

      # @param envelopes [String, nil]
      # @param credits [String, nil]
      # @param templates [String, nil]
      # @param webhooks [String, nil]
      def initialize(envelopes: nil, credits: nil, templates: nil, webhooks: nil,
                     workflows: nil, estamping: nil, reports: nil)
        @workflows = workflows
        @estamping = estamping
        @reports   = reports
        @envelopes = envelopes
        @credits   = credits
        @templates = templates
        @webhooks  = webhooks
      end

      # @param hash [Hash, nil]
      # @return [ApiInfoEndpoints, nil]
      def self.from_hash(hash)
        return nil if hash.nil?

        f = Base.method(:fetch)
        new(
          envelopes: f.call(hash, "envelopes"),
          credits:   f.call(hash, "credits"),
          templates: f.call(hash, "templates"),
          workflows: f.call(hash, "workflows"),
          reports:   f.call(hash, "reports"),
          estamping: f.call(hash, "estamping"),
          webhooks:  f.call(hash, "webhooks")
        )
      end

      # @return [Hash]
      def to_h
        Base.compact(
          "envelopes" => envelopes,
          "credits"   => credits,
          "templates" => templates,
          "workflows" => workflows,
          "estamping" => estamping,
          "reports"   => reports,
          "webhooks"  => webhooks
        )
      end
    end

    # Response from +health.info+ (+GET /+).
    class ApiInfo
      # @return [String, nil] the API name.
      attr_reader :name
      # @return [String, nil] the API version.
      attr_reader :version
      # @return [ApiInfoEndpoints, nil] the endpoint map.
      attr_reader :endpoints
      # @return [String, nil] documentation URL.
      attr_reader :documentation

      # @param name [String, nil]
      # @param version [String, nil]
      # @param endpoints [ApiInfoEndpoints, nil]
      # @param documentation [String, nil]
      def initialize(name: nil, version: nil, endpoints: nil, documentation: nil)
        @name          = name
        @version       = version
        @endpoints     = endpoints
        @documentation = documentation
      end

      # @param hash [Hash, nil]
      # @return [ApiInfo, nil]
      def self.from_hash(hash)
        return nil if hash.nil?

        f = Base.method(:fetch)
        new(
          name:          f.call(hash, "name"),
          version:       f.call(hash, "version"),
          endpoints:     ApiInfoEndpoints.from_hash(f.call(hash, "endpoints")),
          documentation: f.call(hash, "documentation")
        )
      end

      # @return [Hash]
      def to_h
        Base.compact(
          "name"          => name,
          "version"       => version,
          "endpoints"     => endpoints,
          "documentation" => documentation
        )
      end
    end
  end
end
