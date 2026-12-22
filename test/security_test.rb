# frozen_string_literal: true

require "minitest/autorun"
require "stringio"
require_relative "../lib/signsecure"

class SecurityTest < Minitest::Test
  def test_default_production_base_url
    assert_equal "https://api.signpad.signsecure.in/api/v1", SignSecure::Configuration::DEFAULT_BASE_URL
  end

  def test_path_segment_validation
    resource = SignSecure::Resources::BaseResource.allocate
    assert_equal "a%2Fb%20%3F", resource.send(:encode_segment, "a/b ?")
    ["", " \t", ".", "..", "a\rb", "a\nb", "a\0b"].each do |value|
      assert_raises(ArgumentError) { resource.send(:encode_segment, value) }
    end
  end

  def test_strings_are_bytes_and_pathname_is_explicit
    uploader = SignSecure::Uploader.new
    assert_equal "existing.pdf", uploader.send(:read_bytes, "existing.pdf")
    assert_equal File.binread(__FILE__), uploader.send(:read_bytes, Pathname.new(__FILE__))
    assert_equal "stream", uploader.send(:read_bytes, StringIO.new("stream"))
  end

  def test_multipart_headers_are_sanitized_and_content_type_validated
    uploader = SignSecure::Uploader.new
    body = uploader.send(
      :build_multipart_body,
      { "field\r\nX-Evil: yes\"\\" => "value" }, "data",
      "C:\\tmp\\a\r\nX-Evil: yes\".pdf", "application/pdf", "boundary"
    )
    refute_includes body, "X-Evil: yes\r\nX-Evil"
    assert_includes body, 'filename="aX-Evil: yes\\".pdf"'
    assert_raises(ArgumentError) do
      uploader.send(:build_multipart_body, {}, "x", "a.pdf", "application/pdf\r\nX:y", "b")
    end
  end
end
