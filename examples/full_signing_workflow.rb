# frozen_string_literal: true

# Full signing workflow: create -> upload -> add recipients -> add fields ->
# send -> poll status to completion.
#
# Set SIGNSECURE_API_KEY and SIGNER_EMAIL, then run:
#   ruby examples/full_signing_workflow.rb path/to/contract.pdf

require "signsecure"

M = SignSecure::Models
E = SignSecure::Enums

pdf_path = ARGV[0] || "contract.pdf"

email = ENV.fetch("SIGNER_EMAIL", "").strip
abort "Set SIGNER_EMAIL to a test address you control" if email.empty?
pdf = File.binread(pdf_path)
client = SignSecure::Client.new(api_key: ENV.fetch("SIGNSECURE_API_KEY"))

# 1. Create the draft envelope (returns a presigned S3 upload).
created = client.envelopes.create(
  M::CreateEnvelopeRequest.new(
    file_name: File.basename(pdf_path),
    title: "Service Agreement 2026",
    workflow: M::WorkflowConfig.new(
      mode: E::WorkflowMode::SEQUENTIAL,
      verification_method: E::VerificationMethod::EMAIL_VERIFICATION,
      email_notifications: E::EmailNotificationPreference::ALL
    )
  )
)
puts "1. Created envelope #{created.id}"

# 2. Upload the PDF to S3.
client.envelopes.upload_file(created.upload, pdf, file_name: File.basename(pdf_path))
puts "2. Uploaded #{pdf_path}"

# 3. Add recipients.
added = client.recipients.add(
  created.id,
  M::AddRecipientsRequest.new(
    recipients: [
      M::RecipientInput.new(
        name: "Jane Doe",
        email: email,
        order: 1,
        role: E::RecipientRole::SIGNER,
        signature_method: E::SignatureMethod::ELECTRONIC
      )
    ]
  )
)
puts "3. Added recipients"

# 4. Add a signature field on page 1.
client.form_fields.save(
  created.id,
  M::SaveFieldsRequest.new(
    fields: [
      M::FormFieldInput.new(
        type: E::FieldType::SIGNATURE,
        field_key: "signer_signature",
        recipient_id: added.recipients.first.id,
        page_number: 1, x: 72, y: 640, width: 200, height: 60
      )
    ]
  )
)
puts "4. Added form fields"

# 5. Send for signing.
sent = client.envelopes.send(created.id)
puts "5. Sent — status is #{sent.status}"

# 6. Poll status until the envelope completes.
12.times do
  progress = client.envelopes.get_status(created.id)
  puts "   #{progress.percentage}% " \
       "(#{progress.completed_count}/#{progress.total_recipients})"
  break if [E::EnvelopeStatus::COMPLETED,
            E::EnvelopeStatus::REJECTED,
            E::EnvelopeStatus::EXPIRED,
            E::EnvelopeStatus::FAILED].include?(progress.status)

  sleep 5
end

puts "Done."
