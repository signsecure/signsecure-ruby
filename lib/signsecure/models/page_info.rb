# frozen_string_literal: true

require_relative "base"

module SignSecure
  module Models
    # Pagination metadata returned alongside the +items+ array by paginated list
    # endpoints (envelopes, templates, credit transactions, recipients).
    class PageInfo
      # @return [Integer] the current page number (1-indexed).
      attr_reader :page
      # @return [Integer] the number of items per page.
      attr_reader :limit
      # @return [Integer] the total number of items across all pages.
      attr_reader :total
      # @return [Integer] the total number of pages.
      attr_reader :total_pages
      # @return [Boolean] whether a next page exists.
      attr_reader :has_next
      # @return [Boolean] whether a previous page exists.
      attr_reader :has_previous

      # @param page [Integer, nil]
      # @param limit [Integer, nil]
      # @param total [Integer, nil]
      # @param total_pages [Integer, nil]
      # @param has_next [Boolean, nil]
      # @param has_previous [Boolean, nil]
      def initialize(page: nil, limit: nil, total: nil, total_pages: nil,
                     has_next: nil, has_previous: nil)
        @page         = page
        @limit        = limit
        @total        = total
        @total_pages  = total_pages
        @has_next     = has_next
        @has_previous = has_previous
      end

      # @param hash [Hash, nil] wire JSON.
      # @return [PageInfo, nil]
      def self.from_hash(hash)
        return nil if hash.nil?

        f = Base.method(:fetch)
        new(
          page:         f.call(hash, "page"),
          limit:        f.call(hash, "limit"),
          total:        f.call(hash, "total"),
          total_pages:  f.call(hash, "totalPages"),
          has_next:     f.call(hash, "hasNext"),
          has_previous: f.call(hash, "hasPrevious")
        )
      end

      # @return [Boolean] alias for {#has_next}.
      def has_next?
        !!has_next
      end

      # @return [Boolean] alias for {#has_previous}.
      def has_previous?
        !!has_previous
      end

      # @return [Hash] wire JSON.
      def to_h
        Base.compact(
          "page"        => page,
          "limit"       => limit,
          "total"       => total,
          "totalPages"  => total_pages,
          "hasNext"     => has_next,
          "hasPrevious" => has_previous
        )
      end
    end
  end
end
