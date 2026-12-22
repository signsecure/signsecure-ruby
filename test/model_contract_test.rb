# frozen_string_literal: true

require "minitest/autorun"
require_relative "../lib/signsecure"

class ModelContractTest < Minitest::Test
  include SignSecure::Models

  def test_credit_models
    balance = CreditBalance.from_hash(context: "workspace_member", allocatedCredits: 10,
                                     usedAllocatedCredits: 0, remainingCredits: 10)
    assert balance.member?
    assert_equal 0, balance.used
    assert_equal 10, balance.remaining_credits
    tx = CreditTransaction.from_hash(documentId: "doc", balanceAfter: nil)
    assert_nil tx.balance_after
    assert_equal "doc", tx.envelope_id
    usage = CreditUsage.from_hash(period: { startDate: nil }, breakdown: { stamp: 3 })
    assert_nil usage.period.start_date
    assert_equal 3, usage.breakdown.to_h["stamp"]
  end

  def test_template_fields_and_prefill
    fields = [{ "id" => "f", "fieldKey" => "ok", "assignee" => { "type" => "sender_prefill" } }]
    create = CreateTemplateRequest.from_hash(name: "NDA", fileName: "nda.pdf", formFields: fields)
    assert_equal fields, create.to_h["formFields"]
    assert_equal({ "formFields" => [] }, UpdateTemplateRequest.new(form_fields: []).to_h)
    values = [{ "fieldId" => "f", "fieldKey" => "ok", "value" => false }]
    body = CreateEnvelopeFromTemplateRequest.from_hash(
      title: "NDA", recipientMapping: [{ templateRecipientId: "signer", name: "Jay", email: "jay@example.com" }],
      prefillValues: values
    )
    assert_equal values, body.to_h["prefillValues"]
  end

  def test_dispatch_and_reminders
    run = WorkflowRun.from_hash("dispatch" => { "attempted" => true, "success" => false })
    assert_equal false, run.dispatch["success"]
    reminder = SendReminderResponse.from_hash(deliveries: [{ "status" => "queued" }],
                                             resendAvailableAt: "2026-01-01T12:05:00Z")
    assert_equal "queued", reminder.deliveries.first["status"]
    assert_equal "2026-01-01T12:05:00Z", reminder.resend_available_at
  end
end
