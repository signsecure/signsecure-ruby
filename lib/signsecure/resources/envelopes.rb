# frozen_string_literal: true

require_relative "base_resource"
require_relative "../page"
require_relative "../uploader"

module SignSecure
  module Resources
    # Envelope endpoints: the core signing-document lifecycle — create, upload,
    # list, read, update, delete, send, track, and cancel.
    #
    # Reached via +client.envelopes+.
    class Envelopes < BaseResource
      # Create a new draft envelope. The response carries a presigned S3 upload
      # ({Models::PresignedPostUpload}); upload the PDF with {#upload_file} or use
      # {#create_and_upload} to do both in one call.
      #
      # @param request [Models::CreateEnvelopeRequest] the envelope to create.
      # @return [Models::CreateEnvelopeResponse] the created envelope + upload target.
      # @raise [SignSecure::ValidationError] if the request is invalid (400/422).
      # @raise [SignSecure::AuthenticationError] if the API key is invalid (401).
      # @raise [SignSecure::RateLimitError] if rate limited (429 / usage limit).
      # @raise [SignSecure::ApiError] on any other error response.
      def create(request)
        require_arg!(request, "request")
        body = @transport.request(:post, "/envelopes", body: request)
        Models::CreateEnvelopeResponse.from_hash(body)
      end

      # List envelopes, newest first. Returns a typed {Page} over
      # {Models::EnvelopeSummary}; call +auto_paging_each+ on it to walk all pages.
      #
      # @param page [Integer, nil] 1-indexed page number (default 1).
      # @param limit [Integer, nil] page size.
      # @param status [String, nil] filter by {Enums::EnvelopeStatus}.
      # @param search [String, nil] free-text search over titles.
      # @return [Page] a page of {Models::EnvelopeSummary}.
      # @raise [SignSecure::ValidationError] if a filter is invalid (400/422).
      # @raise [SignSecure::ApiError] on any other error response.
      def list(page: nil, limit: nil, status: nil, search: nil)
        fetch = lambda do |pg|
          body = @transport.request(
            :get, "/envelopes",
            query: { page: pg, limit: limit, status: status, search: search }
          )
          SignSecure::Page.from_body(body, model: Models::EnvelopeSummary, fetch_page: fetch)
        end
        fetch.call(page || 1)
      end

      # Fetch a single envelope by id.
      #
      # @param envelope_id [String] the envelope id.
      # @return [Models::Envelope] the envelope.
      # @raise [SignSecure::NotFoundError] if the envelope does not exist (404).
      # @raise [SignSecure::ApiError] on any other error response.
      def get(envelope_id)
        require_arg!(envelope_id, "envelope_id")
        body = @transport.request(:get, "/envelopes/#{encode_segment(envelope_id)}")
        Models::Envelope.from_hash(body)
      end

      # Update a draft envelope's title.
      #
      # @param envelope_id [String] the envelope id.
      # @param request [Models::UpdateEnvelopeRequest, Hash] the update body; a
      #   Hash is accepted for convenience (e.g. +{ title: "New" }+).
      # @return [Models::UpdateEnvelopeResponse] the updated id/title/timestamp.
      # @raise [SignSecure::ValidationError] if the title is invalid (400/422).
      # @raise [SignSecure::NotFoundError] if the envelope does not exist (404).
      # @raise [SignSecure::ApiError] on any other error response.
      def update(envelope_id, request)
        require_arg!(envelope_id, "envelope_id")
        request = Models::UpdateEnvelopeRequest.new(title: request[:title] || request["title"]) if request.is_a?(Hash)
        body = @transport.request(:patch, "/envelopes/#{encode_segment(envelope_id)}", body: request)
        Models::UpdateEnvelopeResponse.from_hash(body)
      end

      # Permanently delete a draft envelope.
      #
      # @param envelope_id [String] the envelope id.
      # @return [nil] on success (204 No Content).
      # @raise [SignSecure::NotFoundError] if the envelope does not exist (404).
      # @raise [SignSecure::ValidationError] if the envelope cannot be deleted in
      #   its current state (e.g. +INVALID_STATUS+).
      # @raise [SignSecure::ApiError] on any other error response.
      def delete(envelope_id)
        require_arg!(envelope_id, "envelope_id")
        @transport.request(:delete, "/envelopes/#{encode_segment(envelope_id)}")
        nil
      end

      # Mint a fresh presigned upload URL for an existing envelope (e.g. to
      # replace the PDF, or after the original upload URL expired).
      #
      # @param envelope_id [String] the envelope id.
      # @param _request [Object, nil] reserved for forward-compatibility; the API
      #   currently accepts no body. An empty JSON object is sent.
      # @return [Models::GenerateUploadUrlResponse] the new upload target.
      # @raise [SignSecure::NotFoundError] if the envelope does not exist (404).
      # @raise [SignSecure::ApiError] on any other error response.
      def generate_upload_url(envelope_id, _request = nil)
        require_arg!(envelope_id, "envelope_id")
        body = @transport.request(:post, "/envelopes/#{encode_segment(envelope_id)}/uploads", body: {})
        Models::GenerateUploadUrlResponse.from_hash(body)
      end

      # Get a short-lived presigned URL to download the envelope's (possibly
      # signed) PDF.
      #
      # @param envelope_id [String] the envelope id.
      # @return [Models::DownloadInfo] the download URL, expiry, and file name.
      # @raise [SignSecure::NotFoundError] if the envelope/file does not exist (404).
      # @raise [SignSecure::ApiError] on any other error response.
      def get_download_url(envelope_id)
        require_arg!(envelope_id, "envelope_id")
        body = @transport.request(:get, "/envelopes/#{encode_segment(envelope_id)}/file")
        Models::DownloadInfo.from_hash(body)
      end

      # Send the envelope for signing, kicking off the workflow and returning
      # per-recipient action URLs.
      #
      # @param envelope_id [String] the envelope id.
      # @param _request [Object, nil] reserved for forward-compatibility; the API
      #   currently accepts an empty body.
      # @return [Models::SendEnvelopeResponse] status + recipients + workflow.
      # @raise [SignSecure::ValidationError] if the envelope cannot be sent
      #   (e.g. +NO_RECIPIENTS+, +INVALID_STATUS+) (400/422).
      # @raise [SignSecure::NotFoundError] if the envelope does not exist (404).
      # @raise [SignSecure::ApiError] on any other error response.
      def send(envelope_id, _request = nil)
        require_arg!(envelope_id, "envelope_id")
        body = @transport.request(:post, "/envelopes/#{encode_segment(envelope_id)}/send", body: {})
        Models::SendEnvelopeResponse.from_hash(body)
      end

      # Fetch signing progress for an envelope (per-recipient status + overall
      # percentage). Poll this after {#send}.
      #
      # @param envelope_id [String] the envelope id.
      # @return [Models::SigningProgress] the current signing progress.
      # @raise [SignSecure::NotFoundError] if the envelope does not exist (404).
      # @raise [SignSecure::ApiError] on any other error response.
      def get_status(envelope_id)
        require_arg!(envelope_id, "envelope_id")
        body = @transport.request(:get, "/envelopes/#{encode_segment(envelope_id)}/status")
        Models::SigningProgress.from_hash(body)
      end

      # Cancel an in-progress signing workflow. The envelope transitions to
      # +rejected+.
      #
      # @param envelope_id [String] the envelope id.
      # @param _request [Object, nil] reserved for forward-compatibility; the API
      #   currently accepts an empty body.
      # @return [Models::CancelSigningResponse] the cancellation result.
      # @raise [SignSecure::ValidationError] if the envelope cannot be cancelled
      #   in its current state (+INVALID_STATUS+).
      # @raise [SignSecure::NotFoundError] if the envelope does not exist (404).
      # @raise [SignSecure::ApiError] on any other error response.
      def cancel(envelope_id, _request = nil)
        require_arg!(envelope_id, "envelope_id")
        body = @transport.request(:post, "/envelopes/#{encode_segment(envelope_id)}/cancel", body: {})
        Models::CancelSigningResponse.from_hash(body)
      end

      # Convenience helper: create an envelope, then upload its PDF via the
      # returned presigned POST, in one call.
      #
      # On success the original {Models::CreateEnvelopeResponse} is returned (so
      # you keep +id+, +file_key+, etc.). If the storage upload fails, the draft
      # still exists server-side — the raised error notes this and you can retry
      # the upload with a fresh URL from {#generate_upload_url}.
      #
      # @param file [String, IO, #read] PDF bytes, an IO or a File. Use File.binread(path) for a path.
      # @param request [Models::CreateEnvelopeRequest] the envelope to create.
      # @return [Models::CreateEnvelopeResponse] the created envelope.
      # @raise [SignSecure::ValidationError] if the create request is invalid.
      # @raise [SignSecure::ApiError] on any create error, or on an upload failure
      #   (as an +UPLOAD_FAILED+ {SignSecure::ApiError}).
      # @raise [SignSecure::NetworkError, SignSecure::TimeoutError] on upload transport failure.
      def create_and_upload(file, request)
        require_arg!(request, "request")
        created = create(request)
        upload_file(created.upload, file, file_name: created.file_name)
        created
      end

      # Upload a PDF to a presigned {Models::PresignedPostUpload} target. Use this
      # for the manual two-step flow (create → upload) or after re-minting a URL
      # with {#generate_upload_url}.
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
