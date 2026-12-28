# frozen_string_literal: true

# Templates workflow: create a reusable template, then instantiate it into a
# concrete envelope by mapping template recipients to real people.
#
# Run with:
#   SIGNSECURE_API_KEY=signsecure_live_xxx ruby examples/templates_workflow.rb path/to/nda.pdf

require "sign-pad"

M = SignSecure::Models
E = SignSecure::Enums

pdf_path = ARGV[0] || "nda.pdf"

client = SignSecure::Client.new(api_key: ENV.fetch("SIGNSECURE_API_KEY"))

# 1. Create a template and upload its PDF in one call. The template declares a
#    recipient placeholder (with an `id`) that later envelopes bind to.
template = client.templates.create_and_upload(
  File.new(pdf_path, "rb"),
  M::CreateTemplateRequest.new(
    name: "Standard NDA",
    file_name: File.basename(pdf_path),
    description: "Mutual non-disclosure agreement",
    recipients: [
      M::RecipientInput.new(
        id: "signer",
        name: "Counterparty",
        role: E::RecipientRole::SIGNER,
        signature_method: E::SignatureMethod::ELECTRONIC,
        # Where the signature goes, in PDF points from the top left.
        signature_placement: M::CoordinatePlacement.new(
          positions: [M::Position.new(page_number: 1, x: 48, y: 600, width: 200, height: 56)]
        )
      )
    ],
    workflow: M::WorkflowConfig.new(mode: E::WorkflowMode::SEQUENTIAL)
  )
)
puts "Created template #{template.id}"

# 2. Instantiate the template into an envelope, mapping the "signer" placeholder
#    to a real person.
result = client.templates.create_envelope(
  template.id,
  M::CreateEnvelopeFromTemplateRequest.new(
    title: "NDA — Acme Corp",
    recipient_mapping: [
      M::RecipientMapping.new(
        template_recipient_id: "signer",
        name: "Jane Doe",
        email: "jane@acme.example"
      )
    ]
  )
)
puts "Created envelope #{result.envelope_id} (#{result.status}) from template"

# 3. Duplicate the template for a variant.
copy = client.templates.duplicate(
  template.id,
  M::DuplicateTemplateRequest.new(new_name: "Standard NDA (v2)")
)
puts "Duplicated into template #{copy.id}: #{copy.name}"
