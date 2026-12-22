# frozen_string_literal: true

require "net/http"
require "uri"
require "securerandom"
require "openssl"
require "pathname"

require_relative "errors"

module SignSecure
  # Performs the presigned multipart/form-data POST that uploads a file directly
  # to object storage (S3), per SPEC.md §8.
  #
  # The upload is a plain HTTP POST to the presigned {Models::PresignedPostUpload}
  # URL — it does *not* go through the SignSecure API, so it never carries the
  # +Authorization+ header and is not subject to the API transport's retry/error
  # mapping. Every entry of +upload.fields+ is appended to the multipart body
  # first, in iteration order, and the file part (named +file+) is appended last.
  # S3 returns +204 No Content+ on success.
  #
  # This class is used internally by +envelopes.create_and_upload+ and
  # +templates.create_and_upload+, but is also exposed so callers can drive the
  # two-step flow themselves (create → upload) after minting a fresh URL via
  # +envelopes.generate_upload_url+.
  class Uploader
    # Default MIME type for the uploaded file part. The API only accepts PDFs.
    DEFAULT_CONTENT_TYPE = "application/pdf"
    MEDIA_TYPE_PATTERN = /\A[A-Za-z0-9!#$&^_.+-]+\/[A-Za-z0-9!#$&^_.+-]+\z/.freeze

    # @param timeout [Numeric] per-attempt socket timeout in seconds.
    # @param sleeper [#call, nil] unused; accepted for signature symmetry.
    def initialize(timeout: 30, sleeper: nil)
      @timeout = timeout
      @sleeper = sleeper
    end

    # Upload +file+ to the presigned target.
    #
    # @param upload [Models::PresignedPostUpload] the presigned POST target
    #   (+url+ + +fields+) returned by the API.
    # @param file [String, Pathname, IO, #read] bytes or an explicit readable
    #   object. Use +Pathname+, +File+, +IO+, or +StringIO+ for filesystem/stream
    #   input; a String is always treated as in-memory bytes.
    # @param file_name [String, nil] the file name for the multipart part.
    #   Derived from a path or +IO#path+ when omitted; defaults to
    #   +"document.pdf"+.
    # @param content_type [String] MIME type for the file part
    #   (default +application/pdf+).
    # @return [true] on a successful (2xx/204) upload.
    # @raise [NetworkError] if the upload cannot reach the storage endpoint.
    # @raise [TimeoutError] if the upload exceeds the configured timeout.
    # @raise [ApiError] if storage rejects the upload (non-2xx); the message
    #   notes that the draft still exists and the URL can be re-minted.
    def upload(upload, file, file_name: nil, content_type: DEFAULT_CONTENT_TYPE)
      raise ArgumentError, "upload target is required" if upload.nil?

      name  = file_name || derive_file_name(file)
      bytes = read_bytes(file)

      boundary = "SignSecureBoundary#{SecureRandom.hex(16)}"
      body = build_multipart_body(upload.fields || {}, bytes, name, content_type, boundary)

      post_multipart(upload.url, body, boundary)
      true
    end

    private

    # @param file [Object]
    # @return [String]
    def derive_file_name(file)
      if file.is_a?(Pathname)
        file.basename.to_s
      elsif file.respond_to?(:path) && file.path
        File.basename(file.path)
      else
        "document.pdf"
      end
    end

    # Coerce +file+ into a binary byte string.
    #
    # @param file [String, Pathname, IO, #read]
    # @return [String]
    def read_bytes(file)
      if file.is_a?(String)
        # Strings are bytes by definition here. Probing File.exist? made a
        # caller-controlled string silently read arbitrary local files.
        return file.dup.force_encoding(Encoding::BINARY)
      end

      return file.binread if file.is_a?(Pathname)

      raise ArgumentError, "file must be a path, IO, or byte string" unless file.respond_to?(:read)

      data = file.read
      data.to_s.dup.force_encoding(Encoding::BINARY)
    end

    # Assemble a multipart/form-data body: presigned fields first (in order),
    # then the file part last.
    #
    # @param fields [Hash]
    # @param bytes [String]
    # @param file_name [String]
    # @param content_type [String]
    # @param boundary [String]
    # @return [String]
    def build_multipart_body(fields, bytes, file_name, content_type, boundary)
      unless content_type.is_a?(String) && MEDIA_TYPE_PATTERN.match?(content_type)
        raise ArgumentError, "content_type must be a valid media type"
      end

      parts = +""
      fields.each do |key, value|
        safe_key = sanitize_multipart_parameter(key)
        parts << "--#{boundary}\r\n"
        parts << "Content-Disposition: form-data; name=\"#{safe_key}\"\r\n\r\n"
        parts << "#{value}\r\n"
      end

      parts.force_encoding(Encoding::BINARY)
      safe_file_name = sanitize_multipart_parameter(file_name.to_s.tr("\\", "/").split("/").last)
      file_header = +"--#{boundary}\r\n"
      file_header << "Content-Disposition: form-data; name=\"file\"; filename=\"#{safe_file_name}\"\r\n"
      file_header << "Content-Type: #{content_type}\r\n\r\n"
      parts << file_header.force_encoding(Encoding::BINARY)
      parts << bytes
      parts << "\r\n--#{boundary}--\r\n".force_encoding(Encoding::BINARY)
      parts
    end

    # Remove control bytes, then quote characters that could break a header
    # parameter. Never interpolate caller data into multipart headers raw.
    def sanitize_multipart_parameter(value)
      value.to_s.gsub(/[\x00-\x1f\x7f]/, "").gsub(/[\\"]/) { |char| "\\#{char}" }
    end

    # POST the assembled multipart body to the storage URL.
    #
    # @param url [String]
    # @param body [String]
    # @param boundary [String]
    # @return [void]
    # @raise [NetworkError, TimeoutError, ApiError]
    def post_multipart(url, body, boundary)
      uri = URI.parse(url)
      req = Net::HTTP::Post.new(uri)
      req["Content-Type"] = "multipart/form-data; boundary=#{boundary}"
      req.body = body

      http = Net::HTTP.new(uri.host, uri.port)
      http.use_ssl = (uri.scheme == "https")
      http.open_timeout = @timeout
      http.read_timeout = @timeout
      http.write_timeout = @timeout if http.respond_to?(:write_timeout=)

      response = http.start { |conn| conn.request(req) }
      status = response.code.to_i
      return if status >= 200 && status < 300

      raise upload_error(status, response.body)
    rescue Net::OpenTimeout, Net::ReadTimeout, Net::WriteTimeout, Timeout::Error => e
      raise TimeoutError.new("File upload timed out after #{@timeout}s", cause_error: e)
    rescue SocketError, SystemCallError, IOError, OpenSSL::SSL::SSLError => e
      raise NetworkError.new("File upload network error: #{e.message}", cause_error: e)
    end

    # @param status [Integer]
    # @param body [String, nil]
    # @return [ApiError]
    def upload_error(status, body)
      snippet = body.to_s.strip[0, 500]
      message = "File upload to storage failed (HTTP #{status}). The draft was " \
                "created server-side but the PDF was not uploaded; re-mint the " \
                "upload URL and retry."
      message += " Storage response: #{snippet}" unless snippet.empty?
      ApiError.new(message, status_code: status, code: "UPLOAD_FAILED", body: { "raw" => body })
    end
  end
end
