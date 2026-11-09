# frozen_string_literal: true
require 'http_client'

class HttpUnitTest < Minitest::Test
  def setup
    @domain = "https://example.com/"
    @client = HttpClient.new(@domain)
  end

  # Test Faraday client is initialized correctly
  def test_client_init_correctly
    assert @client.instance_variables.include?(:@http)
    assert @client.instance_eval('@http').url_prefix.to_s == @domain
    assert @client.instance_eval('@http').instance_of?(Faraday::Connection)
  end
end