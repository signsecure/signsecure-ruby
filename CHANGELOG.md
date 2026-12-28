# Changelog

All notable changes to the SignSecure Ruby SDK are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [1.2.0] - 2026-12-28

### Added

- Repeat a create, send or launch safely with `client.with_idempotency_key(key)`. It sends the `Idempotency-Key` header with `POST` requests.
- Let a signer choose from a list of methods with `signature_methods` on a recipient.
- Ask for an Aadhaar biometric signature with `SignatureMethod::AADHAAR_BIOMETRIC`.

## [1.1.0] - 2026-12-22

### Added

- Install the Sign-Pad Ruby SDK by SignSecure as `sign-pad`.
- Use `require "sign-pad"`. Existing `SignSecure::Client` calls stay the same.

## [1.0.0] - 2026-12-22

Initial public release of the official SignSecure Ruby SDK.

### Added

- Select a workspace for an All resources key and check the active credit context.
- Create, publish and run reusable workflows. Inspect the run’s dispatch status before retrying.

- **Client & configuration** — `SignSecure::Client` with configurable
  `api_key` (env fallback `SIGNSECURE_API_KEY`), `base_url` (defaults to
  `https://api.signpad.signsecure.in/api/v1`), `timeout` (30s), `max_retries` (2),
  `user_agent`, and `default_headers`. Public `SignSecure::VERSION` constant.
- **HTTP transport** — a zero-dependency transport built on `net/http`, `json`,
  and `uri`. Sends `Authorization: Bearer <apiKey>`,
  `User-Agent: signsecure-ruby/1.0.0`, and `Accept: application/json` on every
  request; JSON-encodes bodies and decodes responses.
- **Retries** — automatic GET retries on HTTP 429, 5xx, network errors and timeouts,
  using exponential backoff with full
  jitter and honoring the `Retry-After` header, capped at `max_retries`.
- **Typed error hierarchy** — `SignSecure::Error` base with `ApiError` and the
  status-specific subclasses `AuthenticationError`, `PermissionError`,
  `NotFoundError`, `ValidationError`, `ConflictError`, `RateLimitError`,
  `ServerError`, plus `NetworkError`, `TimeoutError`, and `ConfigurationError`.
  Errors carry `status_code`, `code`, `message`, `details`, `request_id`, and
  `timestamp`.
- **Typed models & enums** — full model classes for every API schema with
  `from_hash`/`to_h` round-tripping and idiomatic snake_case accessors, plus
  frozen enum modules with a forward-compatible unknown-value policy.
- **Resource clients** — accessors on `SignSecure::Client`
  (`health`, `envelopes`, `recipients`, `form_fields`, `templates`, `credits`,
  `workflows`).
- **`create_and_upload` helpers** — `envelopes.create_and_upload` and
  `templates.create_and_upload` create the resource and upload the PDF via the
  returned presigned S3 POST in a single call. `envelopes.upload_file` /
  `templates.upload_file` expose the presigned multipart upload for the manual
  two-step flow.
- **Pagination** — a typed `SignSecure::Page` wrapper exposing `items` and
  `page_info`, with an `auto_paging_each` enumerator that transparently walks
  every page. Paginated: `envelopes.list`, `templates.list`,
  `credits.list_transactions`. The form-field lists return a flat
  `Models::FieldCollection` (`items` + `total`).
- **RBS signatures** — type signatures in `sig/` for the entire public surface,
  including every resource client and operation model.

[1.2.0]: https://github.com/signsecure/signsecure-ruby/releases/tag/v1.2.0
[1.1.0]: https://github.com/signsecure/signsecure-ruby/releases/tag/v1.1.0
[1.0.0]: https://github.com/signsecure/signsecure-ruby/releases/tag/v1.0.0
