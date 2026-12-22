# frozen_string_literal: true

require_relative "base"

module SignSecure
  module Models
    # Presigned POST configuration for uploading a file directly to S3.
    #
    # To upload: build a multipart/form-data POST to {#url}, appending every
    # entry of {#fields} first (in iteration order), then the file part named
    # +file+ last. See SPEC.md §8.
    class PresignedPostUpload
      # @return [String] the S3 endpoint URL to POST the form to.
      attr_reader :url
      # @return [Hash{String => String}] form fields to append before the file.
      attr_reader :fields

      # @param url [String]
      # @param fields [Hash{String => String}]
      def initialize(url:, fields:)
        @url    = url
        @fields = fields || {}
      end

      # @param hash [Hash, nil]
      # @return [PresignedPostUpload, nil]
      def self.from_hash(hash)
        return nil if hash.nil?

        f = Base.method(:fetch)
        new(
          url:    f.call(hash, "url"),
          fields: f.call(hash, "fields")
        )
      end

      # @return [Hash]
      def to_h
        Base.compact(
          "url"    => url,
          "fields" => fields
        )
      end
    end
  end
end
