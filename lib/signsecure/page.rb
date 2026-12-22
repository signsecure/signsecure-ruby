# frozen_string_literal: true

require_relative "models/page_info"

module SignSecure
  # A single page of results from a paginated list endpoint.
  #
  # A +Page+ wraps the typed +items+ for the current page plus its {PageInfo}.
  # It also knows how to fetch subsequent pages, exposing {#auto_paging_each}
  # (and its alias {#each}) — an {Enumerator} that transparently walks *every*
  # page, re-issuing the same request with the same filters and an incremented
  # +page+ number until {PageInfo#has_next?} is false.
  #
  # @example Iterate every envelope across all pages
  #   client.envelopes.list(status: "pending").auto_paging_each do |envelope|
  #     puts envelope.title
  #   end
  #
  # @example Just the current page
  #   page = client.envelopes.list(limit: 20)
  #   page.items       # => Array<EnvelopeSummary> (up to 20)
  #   page.page_info   # => PageInfo
  class Page
    include Enumerable

    # @return [Array] the typed items on this page.
    attr_reader :items

    # @return [Models::PageInfo, nil] pagination metadata for this page.
    attr_reader :page_info

    # @param items [Array] typed items for the current page.
    # @param page_info [Models::PageInfo, nil] pagination metadata.
    # @param fetch_page [Proc, nil] a callable +->(page_number) { Page }+ that
    #   fetches an arbitrary page using the same endpoint and filters. Required
    #   for auto-pagination; when +nil+, only the current page is available.
    def initialize(items:, page_info: nil, fetch_page: nil)
      @items      = items || []
      @page_info  = page_info
      @fetch_page = fetch_page
    end

    # Build a +Page+ from a raw list-endpoint body of the form
    # +{ "items" => [...], "pageInfo" => {...} }+.
    #
    # @param body [Hash] the parsed response body.
    # @param model [Class] a model class responding to +from_hash+, used to type
    #   each item.
    # @param fetch_page [Proc, nil] see {#initialize}.
    # @return [Page]
    def self.from_body(body, model:, fetch_page: nil)
      body ||= {}
      raw_items = body["items"] || body[:items] || []
      items = raw_items.map { |item| model.from_hash(item) }
      info  = Models::PageInfo.from_hash(body["pageInfo"] || body[:pageInfo])
      new(items: items, page_info: info, fetch_page: fetch_page)
    end

    # Iterate the items on *this page only*.
    #
    # @yieldparam item [Object]
    # @return [Enumerator] when no block is given.
    def each(&block)
      return enum_for(:each) unless block_given?

      items.each(&block)
    end

    # Iterate every item across *all* pages, starting from this page and
    # advancing while {PageInfo#has_next?} is true. Errors raised while fetching
    # a subsequent page propagate to the caller (they are not swallowed).
    #
    # @yieldparam item [Object]
    # @return [Enumerator] when no block is given.
    # @raise [SignSecure::Error] if fetching a subsequent page fails.
    def auto_paging_each
      return enum_for(:auto_paging_each) unless block_given?

      current = self
      loop do
        current.items.each { |item| yield item }
        break unless current.next_page?

        current = current.next_page
        break if current.nil?
      end
    end

    # @return [Boolean] whether another page follows this one.
    def next_page?
      !!(page_info && page_info.has_next? && @fetch_page)
    end

    # Fetch the next page, or +nil+ if there is none.
    #
    # @return [Page, nil]
    def next_page
      return nil unless next_page?

      @fetch_page.call(page_info.page + 1)
    end
  end
end
