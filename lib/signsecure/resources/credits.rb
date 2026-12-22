# frozen_string_literal: true

require_relative "base_resource"
require_relative "../page"

module SignSecure
  module Resources
    # Credit endpoints: inspect balance, transaction history, and usage.
    #
    # Reached via +client.credits+.
    class Credits < BaseResource
      # Get the current credit balance. The response shape varies with the API
      # key's context (personal vs. organization owner/member); inspect it via
      # {Models::CreditBalance#personal?} / {Models::CreditBalance#organization?}.
      #
      # @return [Models::CreditBalance] the credit balance.
      # @raise [SignSecure::AuthenticationError] if the API key is invalid (401).
      # @raise [SignSecure::ApiError] on any other error response.
      def get_balance
        body = @transport.request(:get, "/credits/balance")
        Models::CreditBalance.from_hash(body)
      end

      # List credit transactions, newest first. Returns a typed {Page} over
      # {Models::CreditTransaction}; call +auto_paging_each+ to walk all pages.
      #
      # @param page [Integer, nil] 1-indexed page number (default 1).
      # @param limit [Integer, nil] page size.
      # @param type [String, nil] filter by {Enums::CreditTransactionType}
      #   (+consume+/+add+/+refund+).
      # @return [Page] a page of {Models::CreditTransaction}.
      # @raise [SignSecure::ValidationError] if a filter is invalid (400/422).
      # @raise [SignSecure::ApiError] on any other error response.
      def list_transactions(page: nil, limit: nil, type: nil)
        fetch = lambda do |pg|
          body = @transport.request(
            :get, "/credits/transactions",
            query: { page: pg, limit: limit, type: type }
          )
          SignSecure::Page.from_body(body, model: Models::CreditTransaction, fetch_page: fetch)
        end
        fetch.call(page || 1)
      end

      # Get aggregated credit usage over a date range.
      #
      # @param start_date [String, nil] range start (+YYYY-MM-DD+).
      # @param end_date [String, nil] range end (+YYYY-MM-DD+).
      # @return [Models::CreditUsage] total usage + period + breakdown.
      # @raise [SignSecure::ValidationError] if the dates are invalid (400/422).
      # @raise [SignSecure::ApiError] on any other error response.
      def get_usage(start_date: nil, end_date: nil)
        body = @transport.request(
          :get, "/credits/usage",
          query: { startDate: start_date, endDate: end_date }
        )
        Models::CreditUsage.from_hash(body)
      end
    end
  end
end
