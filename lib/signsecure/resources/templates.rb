# frozen_string_literal: true

require_relative "base_resource"
require_relative "../page"
require_relative "../uploader"

module SignSecure
  module Resources
    # Template endpoints: reusable envelope blueprints — create, list, read,
    # update, delete, instantiate into envelopes, and duplicate.
    #
    # Reached via +client.templates+.
    class Templates < BaseResource
      # Create a new template. Like {Envelopes#create}, the response carries a
      # presigned upload ({Models::PresignedPostUpload}); use {#upload_file} or
      # {#create_and_upload} to attach the PDF.
      #
      # @param request [Models::CreateTemplateRequest] the template to create.
      # @return [Models::CreateTemplateResponse] the created template + upload target.
      # @raise [SignSecure::ValidationError] if the request is invalid (400/422).
      # @raise [SignSecure::ApiError] on any other error response.
      def create(request)
        require_arg!(request, "request")
        body = @transport.request(:post, "/templates", body: request)
        Models::CreateTemplateResponse.from_hash(body)
      end

      # List templates. Returns a typed {Page} over {Models::TemplateSummary};
      # call +auto_paging_each+ on it to walk all pages.
      #
      # @param page [Integer, nil] 1-indexed page number (default 1).
      # @param limit [Integer, nil] page size.
      # @param status [String, nil] filter by {Enums::TemplateStatus}
      #   (+active+/+archived+).
      # @param search [String, nil] free-text search over names.
      # @param sort_by [String, nil] sort key (+name+, +createdAt+, +usageCount+).
      # @param sort_order [String, nil] +asc+ or +desc+.
      # @return [Page] a page of {Models::TemplateSummary}.
      # @raise [SignSecure::ValidationError] if a filter is invalid (400/422).
      # @raise [SignSecure::ApiError] on any other error response.
      def list(page: nil, limit: nil, status: nil, search: nil, sort_by: nil, sort_order: nil)
        fetch = lambda do |pg|
          body = @transport.request(
            :get, "/templates",
            query: {
              page: pg, limit: limit, status: status, search: search,
              sortBy: sort_by, sortOrder: sort_order
            }
          )
          SignSecure::Page.from_body(body, model: Models::TemplateSummary, fetch_page: fetch)
        end
        fetch.call(page || 1)
      end

      # Fetch a single template by id.
      #
      # @param template_id [String] the template id.
      # @return [Models::Template] the template.
      # @raise [SignSecure::NotFoundError] if the template does not exist (404).
      # @raise [SignSecure::ApiError] on any other error response.
      def get(template_id)
        require_arg!(template_id, "template_id")
        body = @transport.request(:get, "/templates/#{encode_segment(template_id)}")
        Models::Template.from_hash(body)
      end

      # Update a template's name, description, and/or workflow. Only supplied
      # fields are changed.
      #
      # @param template_id [String] the template id.
      # @param request [Models::UpdateTemplateRequest] the update body.
      # @return [Models::UpdateTemplateResponse] the updated summary fields.
      # @raise [SignSecure::ValidationError] if the request is invalid (400/422).
      # @raise [SignSecure::NotFoundError] if the template does not exist (404).
      # @raise [SignSecure::ApiError] on any other error response.
      def update(template_id, request)
        require_arg!(template_id, "template_id")
        require_arg!(request, "request")
        body = @transport.request(:patch, "/templates/#{encode_segment(template_id)}", body: request)
        Models::UpdateTemplateResponse.from_hash(body)
      end

      # Permanently delete a template.
      #
      # @param template_id [String] the template id.
      # @return [nil] on success (204 No Content).
      # @raise [SignSecure::NotFoundError] if the template does not exist (404).
      # @raise [SignSecure::ApiError] on any other error response.
      def delete(template_id)
        require_arg!(template_id, "template_id")
        @transport.request(:delete, "/templates/#{encode_segment(template_id)}")
        nil
      end

      # Instantiate a template into a new envelope, binding template-recipient
      # placeholders to concrete people via +recipient_mapping+.
      #
      # @param template_id [String] the template id.
      # @param request [Models::CreateEnvelopeFromTemplateRequest] title +
      #   recipient mapping (+ optional workflow overrides).
      # @return [Models::CreateEnvelopeFromTemplateResponse] the new envelope id/status.
      # @raise [SignSecure::ValidationError] if the mapping is invalid (400/422).
      # @raise [SignSecure::NotFoundError] if the template does not exist (404).
      # @raise [SignSecure::ApiError] on any other error response.
      def create_envelope(template_id, request)
        require_arg!(template_id, "template_id")
        require_arg!(request, "request")
        body = @transport.request(
          :post, "/templates/#{encode_segment(template_id)}/documents", body: request
        )
        Models::CreateEnvelopeFromTemplateResponse.from_hash(body)
      end

      # Duplicate a template into a new copy.
      #
      # @param template_id [String] the template id to copy.
      # @param request [Models::DuplicateTemplateRequest, nil] optional new name.
      # @return [Models::DuplicateTemplateResponse] the copy's id/name/timestamp.
      # @raise [SignSecure::NotFoundError] if the template does not exist (404).
      # @raise [SignSecure::ApiError] on any other error response.
      def duplicate(template_id, request = nil)
        require_arg!(template_id, "template_id")
        body = @transport.request(
          :post, "/templates/#{encode_segment(template_id)}/copies", body: request || {}
        )
        Models::DuplicateTemplateResponse.from_hash(body)
      end

      # Convenience helper: create a template, then upload its PDF via the returned
      # presigned POST, in one call. Mirrors {Envelopes#create_and_upload}.
      #
      # On success the original {Models::CreateTemplateResponse} is returned. If
      # the storage upload fails, the template still exists server-side — the
      # raised error notes this and you can retry with a fresh upload URL.
      #
      # @param file [String, IO, #read] PDF bytes, an IO or a File. Use File.binread(path) for a path.
      # @param request [Models::CreateTemplateRequest] the template to create.
      # @return [Models::CreateTemplateResponse] the created template.
      # @raise [SignSecure::ValidationError] if the create request is invalid.
      # @raise [SignSecure::ApiError] on a create error or upload failure.
      # @raise [SignSecure::NetworkError, SignSecure::TimeoutError] on upload transport failure.
      def create_and_upload(file, request)
        require_arg!(request, "request")
        created = create(request)
        upload_file(created.upload, file, file_name: created.file_name)
        created
      end

      # Upload a PDF to a presigned {Models::PresignedPostUpload} target for a
      # template (the manual two-step flow).
      #
      # @param upload [Models::PresignedPostUpload] the presigned POST target.
      # @param file [String, IO, #read] PDF bytes, an IO or a File. Use File.binread(path) for a path.
      # @param file_name [String, nil] file name for the multipart part.
      # @return [true] on success.
      # @raise [SignSecure::ApiError] if storage rejects the upload.
      # @raise [SignSecure::NetworkError, SignSecure::TimeoutError] on transport failure.
      def upload_file(upload, file, file_name: nil)
        uploader = Uploader.new(timeout: @client.config.timeout)
        uploader.upload(upload, file, file_name: file_name)
      end
    end
  end
end
