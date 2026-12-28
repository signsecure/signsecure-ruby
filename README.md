# Sign-Pad Ruby SDK by SignSecure

This server-side client targets [REST API v1](https://docs.signpad.signsecure.in/docs/api-reference).
The default base URL is `https://api.signpad.signsecure.in/api/v1`.
Set `SIGNSECURE_API_KEY` in the server environment. Use a key issued for the same
[environment](https://docs.signpad.signsecure.in/docs/api-reference#environments) as the API.

## Install

Use Ruby 3.0 or later. Install the SDK from [RubyGems](https://rubygems.org/gems/sign-pad/versions/1.2.0).

```bash
gem install sign-pad -v 1.2.0
```

For Bundler projects, add this entry to your Gemfile and run `bundle install`.

```ruby
gem "sign-pad", "1.2.0"
```

Upgrading from `signsecure`? Use `require "sign-pad"`. Existing `SignSecure::Client` calls stay the same.

### Install from source

Extract the ZIP and keep the directory name shown in the install command.

[Download Ruby SDK](https://docs.signpad.signsecure.in/sdks/signsecure-ruby.zip)

Use Ruby 3.0 or later. Add the local gem to your Gemfile, then run `bundle install`.

```ruby
gem "sign-pad", path: "./signsecure-ruby"
```

## Check your balance

```ruby
require "sign-pad"

client = SignSecure::Client.new(api_key: ENV.fetch("SIGNSECURE_API_KEY"))
credits = client.credits.get_balance
puts "#{credits.context} #{credits.balance}"
```

Run `ruby balance.rb` or `bundle exec ruby balance.rb` for Bundler projects. Add `workspace_id: "slug:acme"` to the constructor to select a workspace with an All resources key.

An All resources key defaults to personal data. Omit the selector for keys
bound to a single scope. Check `context` for `personal`, `organization` or
`workspace_member` before making changes.

## Send a document

Follow the [full signing example](https://github.com/signsecure/signsecure-ruby/blob/v1.2.0/examples/full_signing_workflow.rb) with a test PDF. Set `SIGNER_EMAIL` to an address you control before running it.
Sending can use credits and notify recipients. The upload helper creates a draft,
then posts the signed form and PDF to storage. Send the draft only after the upload succeeds.

[Reusable workflows](https://docs.signpad.signsecure.in/docs/api-reference/reusable-workflows) let you publish a definition and
launch a document from it. Check the run's `dispatch` result to see whether
invitations went out. See the [SDK guide](https://docs.signpad.signsecure.in/docs/api-reference/sdks#coverage-and-retries)
for operations available through REST.

## Per-resource usage

For upload helpers, a String contains PDF bytes. Read a path with `file = File.binread("contract.pdf")` or pass an open file.

```ruby
# Health
client.health.check                       # unauthenticated
client.health.info                        # authenticated

# Envelopes
client.envelopes.create(request)
client.envelopes.list(status: "pending")
client.envelopes.get(envelope_id)
client.envelopes.update(envelope_id, title: "New title")
client.envelopes.delete(envelope_id)
client.envelopes.generate_upload_url(envelope_id)
client.envelopes.get_download_url(envelope_id)
client.envelopes.send(envelope_id)
client.envelopes.get_status(envelope_id)
client.envelopes.cancel(envelope_id)
client.envelopes.create_and_upload(file, request)

# Recipients
client.recipients.add(envelope_id, request)
client.recipients.list(envelope_id)
client.recipients.remove(envelope_id, recipient_id)
client.recipients.send_reminder(envelope_id, recipient_id)

# Form fields
client.form_fields.save(envelope_id, request)
client.form_fields.list(envelope_id)
client.form_fields.delete_all(envelope_id)
client.form_fields.delete(envelope_id, field_id)
client.form_fields.get_values(envelope_id)

# Templates
client.templates.create(request)
client.templates.list(status: "active")
client.templates.get(template_id)
client.templates.update(template_id, name: "Renamed")
client.templates.delete(template_id)
client.templates.create_envelope(template_id, request)
client.templates.duplicate(template_id)
client.templates.create_and_upload(file, request)

# Reusable workflows
definitions = client.workflows.list

# Credits
client.credits.get_balance
client.credits.list_transactions(type: "consume")
client.credits.get_usage(start_date: "2026-01-01", end_date: "2026-03-31")
```

Notes on return types:

- `recipients.list` returns a plain `Array<Models::Recipient>` (the endpoint has
  no page/limit filters).
- `form_fields.list` and `form_fields.get_values` return a
  `Models::FieldCollection` — a flat `{ items, total }` value that includes
  `Enumerable` over its `items` (there is no `page_info`).
- `envelopes.list`, `templates.list`, and `credits.list_transactions` return a
  paginated `SignSecure::Page` (see [Pagination](#pagination)).
- `workflows.list` returns an array of definitions. `workflows.create` returns the raw response hash.

---

## Error handling

Retry guidance below applies only to GET requests. A 403 usage limit requires a quota or key change.

Every failure is a subclass of `SignSecure::Error`, so you can rescue broadly
or narrowly:

```ruby
begin
  client.envelopes.get("does-not-exist")
rescue SignSecure::NotFoundError => e
  warn "Not found (request #{e.request_id}): #{e.message}"
rescue SignSecure::ValidationError => e
  warn "Invalid request: #{e.message}"
  warn e.field_errors.inspect   # { "fileName" => ["Required"] }
rescue SignSecure::RateLimitError => e
  if e.status_code == 403
    warn "API key quota exhausted. Check the key's usage limit."
  elsif e.retry_after
    warn "Rate limited. Wait #{e.retry_after}s."
  else
    warn "Rate limited. Back off before trying again."
  end
rescue SignSecure::ApiError => e
  warn "API error #{e.status_code} #{e.code}: #{e.message}"
rescue SignSecure::TimeoutError, SignSecure::NetworkError => e
  warn "Transport problem: #{e.message}"
end
```

The hierarchy:

```
SignSecure::Error
├── SignSecure::ConfigurationError
├── SignSecure::NetworkError                (retryable)
├── SignSecure::TimeoutError                (retryable)
└── SignSecure::ApiError
    ├── SignSecure::AuthenticationError     (401)
    ├── SignSecure::PermissionError         (403)
    ├── SignSecure::NotFoundError           (404)
    ├── SignSecure::ValidationError         (400 / 422)
    ├── SignSecure::ConflictError           (409)
    ├── SignSecure::RateLimitError          (429 / 403 usage-limit)
    └── SignSecure::ServerError             (5xx, retryable)
```

Every `ApiError` carries `status_code`, `code`, `message`, `details`,
`request_id`, and `timestamp`. `ValidationError#field_errors` is a convenience
accessor for per-field messages; `RateLimitError#retry_after` exposes the
server's requested delay.

---

## Pagination

List endpoints return a typed `SignSecure::Page`:

```ruby
page = client.envelopes.list(limit: 20)
page.items       # => Array<SignSecure::Models::EnvelopeSummary>
page.page_info   # => SignSecure::Models::PageInfo
page.page_info.has_next?
```

`Page` includes `Enumerable` over the **current page's** items (`page.each`,
`page.map`, etc.). To walk **every** page transparently, use `auto_paging_each`,
which returns an `Enumerator` when called without a block:

```ruby
client.envelopes.list(status: "pending").auto_paging_each do |envelope|
  puts envelope.title
end

# Enumerable helpers:
all_titles = client.templates.list.auto_paging_each.map(&:name)
```

The iterator re-issues the same request with the same filters and an
incremented `page`, stopping when `has_next?` is `false`. Errors from any page
fetch propagate (they are not swallowed).

---

## Retries and timeouts

Each attempt has a 30-second timeout by default. The client retries GET requests
up to twice on transient failures such as HTTP 429, 5xx, timeouts or connection
errors. A 403 usage limit stops immediately. Writes and PDF uploads are
attempted once. Keep the API error's `requestId` for support.

### Repeat a request safely

A send that times out may still have worked. Give the action a key, and make the
same call with the same key to repeat it:

```ruby
client.with_idempotency_key("order-1042-send").envelopes.send(id)
```

For 24 hours a repeated `POST` returns the first answer and does nothing new.
Use one key for one action. Without a key, check for an existing document before
you try again. See [the error codes](https://docs.signpad.signsecure.in/docs/api-reference#repeat-requests-safely)
for a key that is still in use or was used for another request.

## Versioning

This SDK follows [Semantic Versioning](https://semver.org):

- **MAJOR** — incompatible public API changes.
- **MINOR** — backwards-compatible functionality.
- **PATCH** — backwards-compatible fixes.

The current version is available programmatically:

```ruby
SignSecure::VERSION   # => "1.2.0"
```

It is also sent to the API on every request as
`User-Agent: signsecure-ruby/<version>`. Unknown enum values returned by the
API are preserved verbatim rather than raising, so a server-side enum addition
never breaks an older SDK release. See [CHANGELOG.md](CHANGELOG.md) for release
history.

---

## License

[MIT](LICENSE) © SignSecure
