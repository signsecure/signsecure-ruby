# frozen_string_literal: true

require_relative "lib/signsecure/version"

Gem::Specification.new do |spec|
  spec.name        = "sign-pad"
  spec.version     = SignSecure::VERSION
  spec.summary     = "Official Sign-Pad SDK for Ruby by SignSecure"
  spec.description = <<~DESC
    The official Ruby client library for Sign-Pad, the e-signature platform by SignSecure.
    Create envelopes, upload PDFs, add recipients and form fields, send documents
    for signing, track signing progress, manage templates, and inspect credit
    usage. Fully typed models, a typed error hierarchy, automatic pagination, and
    built-in retries with exponential backoff. Zero runtime dependencies — built
    entirely on the Ruby standard library (net/http + json + uri).
  DESC

  spec.authors  = ["SignSecure"]
  spec.homepage = "https://signsecure.in"
  spec.license  = "MIT"

  spec.required_ruby_version = ">= 3.0"

  spec.metadata = {
    "homepage_uri"          => spec.homepage,
    "source_code_uri"       => "https://github.com/signsecure/signsecure-ruby",
    "changelog_uri"         => "https://github.com/signsecure/signsecure-ruby/blob/main/CHANGELOG.md",
    "documentation_uri"     => "https://docs.signpad.signsecure.in/docs/api-reference/sdks",
    "bug_tracker_uri"       => "https://github.com/signsecure/signsecure-ruby/issues",
    "rubygems_mfa_required" => "true"
  }

  spec.files = Dir[
    "lib/**/*.rb",
    "sig/**/*.rbs",
    "examples/**/*.rb",
    "README.md",
    "CHANGELOG.md",
    "LICENSE"
  ]

  spec.require_paths = ["lib"]

  spec.metadata["keywords"] = "signsecure,e-signature,esignature,digital-signature,pdf,api,sdk,client,envelopes,aadhaar,dsc"
end
