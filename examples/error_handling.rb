# frozen_string_literal: true

# Error handling: rescue the typed exception hierarchy and inspect the parsed
# error envelope (code, message, details, request_id).
#
# Run with:
#   SIGNSECURE_API_KEY=signsecure_live_xxx ruby examples/error_handling.rb

require "signsecure"

client = SignSecure::Client.new(api_key: ENV.fetch("SIGNSECURE_API_KEY"))

begin
  # Intentionally fetch a non-existent envelope.
  client.envelopes.get("env_does_not_exist")
rescue SignSecure::AuthenticationError => e
  warn "Auth failed (#{e.request_id}): #{e.message}"
rescue SignSecure::NotFoundError => e
  warn "Not found (#{e.request_id}): #{e.message}"
rescue SignSecure::ValidationError => e
  warn "Validation failed: #{e.message}"
  # Per-field messages, e.g. { "fileName" => ["Required"] }
  warn "Field errors: #{e.field_errors.inspect}" if e.field_errors
rescue SignSecure::PermissionError => e
  warn "Forbidden (#{e.code}): #{e.message}"
rescue SignSecure::ConflictError => e
  warn "Conflict: #{e.message}"
rescue SignSecure::RateLimitError => e
  if e.status_code == 403
    warn "API key quota exhausted. Check the key's usage limit."
  elsif e.retry_after
    warn "Rate limited. Wait #{e.retry_after}s."
  else
    warn "Rate limited. Back off before trying again."
  end
rescue SignSecure::ServerError => e
  warn "Server error #{e.status_code} (#{e.request_id}): #{e.message}"
rescue SignSecure::TimeoutError => e
  warn "Request timed out: #{e.message}"
rescue SignSecure::NetworkError => e
  warn "Network error: #{e.message}"
rescue SignSecure::ApiError => e
  # Catch-all for any other non-2xx response.
  warn "API error #{e.status_code} #{e.code}: #{e.message}"
rescue SignSecure::Error => e
  # Catch-all for anything the SDK can raise (including ConfigurationError).
  warn "SignSecure error: #{e.message}"
end
