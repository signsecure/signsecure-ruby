# frozen_string_literal: true

# Pagination: work with a single Page, and walk every page automatically.
#
# Run with:
#   SIGNSECURE_API_KEY=signsecure_live_xxx ruby examples/pagination.rb

require "signsecure"

client = SignSecure::Client.new(api_key: ENV.fetch("SIGNSECURE_API_KEY"))

# --- One page at a time ----------------------------------------------------
page = client.envelopes.list(limit: 20, status: SignSecure::Enums::EnvelopeStatus::PENDING)

puts "Page #{page.page_info.page} of #{page.page_info.total_pages} " \
     "(#{page.page_info.total} total)"
page.items.each { |envelope| puts " - #{envelope.title} [#{envelope.status}]" }
puts "Has next page? #{page.page_info.has_next?}"

# --- Auto-paginate across all pages ---------------------------------------
puts "\nAll envelopes across every page:"
client.envelopes.list(limit: 20).auto_paging_each do |envelope|
  puts " * #{envelope.id}: #{envelope.title}"
end

# --- Enumerable helpers (auto_paging_each returns an Enumerator, block-less)
titles = client.templates.list.auto_paging_each.map(&:name)
puts "\nTemplate names: #{titles.join(', ')}"
