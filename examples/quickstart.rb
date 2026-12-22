# frozen_string_literal: true

# Quickstart: create an envelope, upload a PDF, and send it for signing.
#
# Run with:
#   SIGNSECURE_API_KEY=signsecure_live_xxx ruby examples/quickstart.rb path/to/contract.pdf

require "signsecure"

M = SignSecure::Models
E = SignSecure::Enums

pdf_path = ARGV[0] || "contract.pdf"

client = SignSecure::Client.new(api_key: ENV.fetch("SIGNSECURE_API_KEY"))

# Create the envelope and upload the PDF in a single convenience call.
envelope = client.envelopes.create_and_upload(
  File.new(pdf_path, "rb"),
  M::CreateEnvelopeRequest.new(
    file_name: File.basename(pdf_path),
    title: "Service Agreement",
    recipients: [
      M::RecipientInput.new(
        name: "Jane Doe",
        email: "jane@example.com",
        role: E::RecipientRole::SIGNER,
        signature_method: E::SignatureMethod::ELECTRONIC
      )
    ]
  )
)

puts "Created envelope #{envelope.id} (#{envelope.status})"

# Send it for signing.
sent = client.envelopes.send(envelope.id)
puts "Sent. Status is now #{sent.status}."
