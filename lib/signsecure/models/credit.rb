# frozen_string_literal: true

require_relative "base"

module SignSecure
  module Models
    # A single credit transaction (response model).
    class CreditTransaction
      # @return [String, nil] transaction id.
      attr_reader :id
      # @return [String, nil] {Enums::CreditTransactionType} — consume/add/refund.
      attr_reader :type
      # @return [Numeric, nil] the credit amount.
      attr_reader :amount
      # @return [Numeric, nil] balance after this transaction.
      attr_reader :balance_after
      # @return [String, nil] machine reason.
      attr_reader :reason
      # @return [String, nil] human description.
      attr_reader :description
      # @return [String, nil] the related envelope id, if any.
      attr_reader :envelope_id
      alias document_id envelope_id
      # @return [String, nil] the signature method that drove the charge.
      attr_reader :signature_method
      # @return [String, nil] {Enums::CreditTransactionSource} — api, billing, or dashboard.
      attr_reader :source
      # @return [String, nil] ISO-8601 creation timestamp.
      attr_reader :created_at

      # rubocop:disable Metrics/ParameterLists

      # @param id [String, nil]
      # @param type [String, nil]
      # @param amount [Numeric, nil]
      # @param balance_after [Numeric, nil]
      # @param reason [String, nil]
      # @param description [String, nil]
      # @param envelope_id [String, nil]
      # @param signature_method [String, nil]
      # @param source [String, nil]
      # @param created_at [String, nil]
      def initialize(id: nil, type: nil, amount: nil, balance_after: nil,
                     reason: nil, description: nil, envelope_id: nil,
                     signature_method: nil, source: nil, created_at: nil)
        @id               = id
        @type             = type
        @amount           = amount
        @balance_after    = balance_after
        @reason           = reason
        @description      = description
        @envelope_id      = envelope_id
        @signature_method = signature_method
        @source           = source
        @created_at       = created_at
      end
      # rubocop:enable Metrics/ParameterLists

      # @param hash [Hash, nil]
      # @return [CreditTransaction, nil]
      def self.from_hash(hash)
        return nil if hash.nil?

        f = Base.method(:fetch)
        new(
          id:               f.call(hash, "id"),
          type:             f.call(hash, "type"),
          amount:           f.call(hash, "amount"),
          balance_after:    f.call(hash, "balanceAfter"),
          reason:           f.call(hash, "reason"),
          description:      f.call(hash, "description"),
          envelope_id:      f.call(hash, "documentId") || f.call(hash, "envelopeId"),
          signature_method: f.call(hash, "signatureMethod"),
          source:           f.call(hash, "source"),
          created_at:       f.call(hash, "createdAt")
        )
      end

      # @return [Hash]
      def to_h
        Base.compact(
          "id"              => id,
          "type"            => type,
          "amount"          => amount,
          "balanceAfter"    => balance_after,
          "reason"          => reason,
          "description"     => description,
          "documentId"      => document_id,
          "signatureMethod" => signature_method,
          "source"          => source,
          "createdAt"       => created_at
        )
      end
    end

    # Credit balance response (+credits.getBalance+).
    #
    # The wire shape varies by API-key context (personal vs. organization
    # owner/admin vs. organization member). Per SPEC.md §4.25, this is modeled as
    # a single struct with all fields nullable plus a {#context} accessor. Use
    # {#personal?}, {#organization?}, {#owner?}, and {#member?} to distinguish.
    class CreditBalance
      # @return [String, nil] +personal+, +organization+, or +workspace_member+.
      attr_reader :context
      # @return [Numeric, nil] current spendable balance.
      attr_reader :balance
      # @return [Numeric, nil] lifetime credits consumed (personal/owner).
      attr_reader :total_used
      # @return [Numeric, nil] lifetime credits added (personal/owner).
      attr_reader :total_added
      # @return [String, nil] the organization id (organization context).
      attr_reader :organization_id
      # @return [Numeric, nil] total wallet balance (org owner/admin).
      attr_reader :wallet_balance
      # @return [Numeric, nil] credits allocated to this member (org member).
      attr_reader :allocated
      # @return [Numeric, nil] credits used by this member (org member).
      attr_reader :used, :remaining_credits
      alias allocated_credits allocated
      alias used_allocated_credits used

      # rubocop:disable Metrics/ParameterLists

      # @param context [String, nil]
      # @param balance [Numeric, nil]
      # @param total_used [Numeric, nil]
      # @param total_added [Numeric, nil]
      # @param organization_id [String, nil]
      # @param wallet_balance [Numeric, nil]
      # @param allocated [Numeric, nil]
      # @param used [Numeric, nil]
      def initialize(context: nil, balance: nil, total_used: nil, total_added: nil,
                     organization_id: nil, wallet_balance: nil, allocated: nil, used: nil,
                     remaining_credits: nil)
        @context         = context
        @balance         = balance
        @total_used      = total_used
        @total_added     = total_added
        @organization_id = organization_id
        @wallet_balance  = wallet_balance
        @allocated       = allocated
        @used            = used
        @remaining_credits = remaining_credits
      end
      # rubocop:enable Metrics/ParameterLists

      # @param hash [Hash, nil]
      # @return [CreditBalance, nil]
      def self.from_hash(hash)
        return nil if hash.nil?

        f = Base.method(:fetch)
        new(
          context:         f.call(hash, "context"),
          balance:         f.call(hash, "balance"),
          total_used:      f.call(hash, "totalUsed"),
          total_added:     f.call(hash, "totalAdded"),
          organization_id: f.call(hash, "organizationId"),
          wallet_balance:  f.call(hash, "walletBalance"),
          allocated:         f.call(hash, "allocatedCredits") || f.call(hash, "allocated"),
          used:              f.call(hash, "usedAllocatedCredits") || f.call(hash, "used"),
          remaining_credits: f.call(hash, "remainingCredits")
        )
      end

      # @return [Boolean] whether this is a personal balance.
      def personal?
        context == "personal"
      end

      # @return [Boolean] whether this is an organization balance.
      def organization?
        context == "organization" || context == "workspace_member"
      end

      # @return [Boolean] whether this is an org owner/admin balance
      #   (identified by the presence of +wallet_balance+).
      def owner?
        organization? && !wallet_balance.nil?
      end

      # @return [Boolean] whether this is an org member balance
      #   (identified by the presence of +allocated+).
      def member?
        context == "workspace_member" || (context == "organization" && !allocated.nil?)
      end

      # @return [Hash]
      def to_h
        Base.compact(
          "context"        => context,
          "balance"        => balance,
          "totalUsed"      => total_used,
          "totalAdded"     => total_added,
          "organizationId" => organization_id,
          "walletBalance"  => wallet_balance,
          "allocatedCredits"     => allocated,
          "usedAllocatedCredits" => used,
          "remainingCredits"     => remaining_credits
        )
      end
    end

    # The +period+ sub-object of a {CreditUsage} response.
    class CreditUsagePeriod
      # @return [String, nil] period start.
      attr_reader :start_date
      # @return [String, nil] period end.
      attr_reader :end_date

      # @param start_date [String, nil]
      # @param end_date [String, nil]
      def initialize(start_date: nil, end_date: nil)
        @start_date = start_date
        @end_date   = end_date
      end

      # @param hash [Hash, nil]
      # @return [CreditUsagePeriod, nil]
      def self.from_hash(hash)
        return nil if hash.nil?

        f = Base.method(:fetch)
        new(start_date: f.call(hash, "startDate"), end_date: f.call(hash, "endDate"))
      end

      # @return [Hash]
      def to_h
        Base.compact("startDate" => start_date, "endDate" => end_date)
      end
    end

    # The +breakdown+ sub-object of a {CreditUsage} response.
    class CreditUsageBreakdown
      # @return [Numeric, nil] credits used on document signing.
      attr_reader :document_signing
      # @return [Numeric, nil] credits used on Aadhaar eSign.
      attr_reader :aadhaar_esign

      # @param document_signing [Numeric, nil]
      # @param aadhaar_esign [Numeric, nil]
      def initialize(document_signing: nil, aadhaar_esign: nil, by_reason: {})
        @by_reason = by_reason.transform_keys(&:to_s)
        @document_signing = document_signing
        @aadhaar_esign    = aadhaar_esign
      end

      # @param hash [Hash, nil]
      # @return [CreditUsageBreakdown, nil]
      def self.from_hash(hash)
        return nil if hash.nil?

        f = Base.method(:fetch)
        new(
          by_reason: hash,
          document_signing: f.call(hash, "document_signing"),
          aadhaar_esign:    f.call(hash, "aadhaar_esign")
        )
      end

      # @return [Hash]
      def to_h
        @by_reason.merge(Base.compact(
          "document_signing" => document_signing,
          "aadhaar_esign"    => aadhaar_esign
        ))
      end
    end

    # Response from +credits.getUsage+.
    class CreditUsage
      # @return [Numeric, nil] total credits used in the period.
      attr_reader :total_used
      # @return [CreditUsagePeriod, nil] the queried period.
      attr_reader :period
      # @return [CreditUsageBreakdown, nil] usage broken down by category.
      attr_reader :breakdown

      # @param total_used [Numeric, nil]
      # @param period [CreditUsagePeriod, nil]
      # @param breakdown [CreditUsageBreakdown, nil]
      def initialize(total_used: nil, period: nil, breakdown: nil)
        @total_used = total_used
        @period     = period
        @breakdown  = breakdown
      end

      # @param hash [Hash, nil]
      # @return [CreditUsage, nil]
      def self.from_hash(hash)
        return nil if hash.nil?

        f = Base.method(:fetch)
        new(
          total_used: f.call(hash, "totalUsed"),
          period:     CreditUsagePeriod.from_hash(f.call(hash, "period")),
          breakdown:  CreditUsageBreakdown.from_hash(f.call(hash, "breakdown"))
        )
      end

      # @return [Hash]
      def to_h
        Base.compact(
          "totalUsed" => total_used,
          "period"    => period,
          "breakdown" => breakdown
        )
      end
    end
  end
end
