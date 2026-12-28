# frozen_string_literal: true

require "minitest/autorun"
require_relative "../lib/signsecure"

class IdempotencyTest < Minitest::Test
  KEY = "Idempotency-Key"

  Response = Struct.new(:code, :body) do
    def [](_name)
      nil
    end
  end

  def setup
    @requests = requests = []
    @answer = answer = Response.new("200", "{}")
    @client = SignSecure::Client.new(api_key: "test", workspace_id: "slug:acme",
                                     default_headers: { KEY.downcase => "old" })
    @client.transport.define_singleton_method(:perform) do |_uri, request|
      requests << request
      answer
    end
  end

  def test_key_goes_with_posts_only_and_leaves_the_first_client_alone
    @client.envelopes # Its resource client must not be shared with the copy.
    once = @client.with_idempotency_key("order-1042-send")
    once.envelopes.send("env")
    once.transport.request(:patch, "/envelopes/env", body: {})
    once.transport.request(:get, "/envelopes/env")
    @client.envelopes.send("env")

    assert_equal %w[POST PATCH GET POST], @requests.map(&:method)
    assert_equal %w[order-1042-send old old old], @requests.map { |request| request[KEY] }
    assert_equal "Bearer test", @requests.first["Authorization"]
    assert_equal "slug:acme", @requests.first["X-SignSecure-Workspace-Id"]
    assert_nil @client.config.idempotency_key
  end

  def test_a_write_is_sent_once_and_a_key_in_use_is_a_conflict
    @answer.code = "409"
    @answer.body = '{"code":"IDEMPOTENCY_IN_PROGRESS","message":"Still running"}'
    error = assert_raises(SignSecure::ConflictError) { @client.with_idempotency_key("k").envelopes.send("env") }
    assert_equal "IDEMPOTENCY_IN_PROGRESS", error.code
    assert_equal 1, @requests.size
  end

  def test_refuses_a_key_the_api_would_refuse
    ["", " ", "a b", "a\r\nb", "a\n", "caf\u00e9", "x" * 256, nil].each do |key|
      assert_raises(SignSecure::ConfigurationError) { @client.with_idempotency_key(key) }
    end
    assert @client.with_idempotency_key("x" * 255)
  end

  def test_signature_methods
    choice = [SignSecure::Enums::SignatureMethod::AADHAAR_OTP, SignSecure::Enums::SignatureMethod::AADHAAR_BIOMETRIC]
    input = SignSecure::Models::RecipientInput.new(name: "Asha", signature_method: "all", signature_methods: choice)
    assert_equal %w[aadhaar_otp aadhaar_biometric], input.to_h["signatureMethods"]
    assert_equal choice, SignSecure::Models::RecipientInput.from_hash(input.to_h).signature_methods
    refute SignSecure::Models::RecipientInput.new(name: "Asha").to_h.key?("signatureMethods")
    recipient = SignSecure::Models::Recipient.from_hash("id" => "r", "signatureMethods" => choice)
    assert_equal choice, recipient.signature_methods
    assert_nil SignSecure::Models::Recipient.from_hash("id" => "r", "signatureMethods" => nil).signature_methods
  end
end
