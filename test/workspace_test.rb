# frozen_string_literal: true

require "minitest/autorun"
require_relative "../lib/signsecure"

class WorkspaceTest < Minitest::Test
  WORKSPACE = "X-SignSecure-Workspace-Id"
  BASE = "https://api.example.test/api/v1"

  Response = Struct.new(:code, :body) do
    def [](_name)
      nil
    end
  end

  def test_authentication_and_get_only_retries
    client = SignSecure::Client.new(
      api_key: "test", base_url: BASE, workspace_id: "slug:acme", max_retries: 1,
      default_headers: { WORKSPACE.downcase => "old", "x-api-key" => "old" }
    )
    requests = []
    client.transport.define_singleton_method(:perform) do |uri, request|
      requests << [uri.to_s, request]
      Response.new(requests.size == 2 ? "200" : "503", "{}")
    end
    client.transport.define_singleton_method(:sleep) { |_duration| nil }

    client.health.check
    assert_raises(SignSecure::ServerError) do
      client.templates.create_envelope("tpl", { "title" => "Offer", "recipientMapping" => [] })
    end

    assert_equal 3, requests.size
    requests.first(2).each do |url, req|
      assert_equal BASE + "/health", url
      assert_nil req["Authorization"]
      assert_nil req["X-API-Key"]
      assert_nil req[WORKSPACE]
    end

    url, post = requests.last
    assert_equal BASE + "/templates/tpl/documents", url
    assert_equal "POST", post.method
    assert_equal "Bearer test", post["Authorization"]
    assert_equal "slug:acme", post[WORKSPACE]
  end

  def test_quota_exhaustion_does_not_retry
    client = SignSecure::Client.new(api_key: "test", max_retries: 1)
    attempts = 0
    client.transport.define_singleton_method(:perform) do |_uri, _request|
      attempts += 1
      Response.new("403", '{"message":"API key usage limit exceeded"}')
    end

    error = assert_raises(SignSecure::RateLimitError) { client.health.info }
    refute error.retryable?
    assert_equal 1, attempts
    assert SignSecure::RateLimitError.new("Wait", status_code: 429).retryable?
  end

  def test_reject_invalid_selectors
    ["", " ", "slug:", "a\r\nb", "a,b"].each do |value|
      assert_raises(SignSecure::ConfigurationError) { SignSecure::Client.new(api_key: "test", workspace_id: value) }
    end
  end
end
