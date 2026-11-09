# frozen_string_literal: true

require 'webmock/minitest'
require 'app'

SUCESS_EXPECTED_OUTPUT = <<-TEXT
Links on page: https://www.example.com
https://www.example.com/index.html
https://www.example.com/about.html
https://www.example.com/about.html
https://www.example.com/help.html
https://www.example.com/about.html
https://www.example.com/test_path/contact.html
Links on page: https://www.example.com/index.html
https://www.example.com/index.html
https://www.example.com/about.html
https://www.example.com/about.html
https://www.example.com/help.html
https://www.example.com/about.html
https://www.example.com/test_path/contact.html
Links on page: https://www.example.com/about.html
https://www.example.com/index.html
https://www.example.com/about.html
https://facebook.com
https://nasa.gov
https://www.example.com/about.html
https://www.example.com/help.html
https://www.example.com/about.html
https://www.example.com/test_path/contact.html
Links on page: https://www.example.com/help.html
https://www.example.com/index.html
https://www.example.com/about.html
https://www.example.com/about.html
https://www.example.com/help.html
https://www.example.com/about.html
https://www.example.com/test_path/contact.html
Links on page: https://www.example.com/test_path/contact.html
https://www.example.com/test_path/contact.html
https://www.example.com/test_path/contact.html
https://www.instagram.com
https://www.facebook.com
https://www.twitter.com
https://www.example.com/about.html
TEXT

DOMAIN = 'https://www.example.com'

class AppTest < Minitest::Test
  def setup
    @app = App.new(domain: DOMAIN)
  end

  # Full integration test using duplicate links in order to test 
  # we only call each one once
  def test_app_success
    index = File.read('test/fixtures/index.html')
    contact = File.read('test/fixtures/contact.html')
    about = File.read('test/fixtures/about.html')
    help = File.read('test/fixtures/help.html')

    stub_request(:get, DOMAIN).to_return(body: index)
    stub_request(:get, "#{DOMAIN}/index.html").to_return(body: index)
    stub_request(:get, "#{DOMAIN}/test_path/contact.html").to_return(body: contact)
    stub_request(:get, "#{DOMAIN}/about.html").to_return(body: about)
    stub_request(:get, "#{DOMAIN}/help.html").to_return(body: help)

    output, = capture_io() do
      @app.crawl()
    end

    assert_requested(:get, DOMAIN, times: 1)
    assert_requested(:get, "#{DOMAIN}/index.html", times: 1)
    assert_requested(:get, "#{DOMAIN}/test_path/contact.html", times: 1)
    assert_requested(:get, "#{DOMAIN}/about.html", times: 1)
    assert_requested(:get, "#{DOMAIN}/help.html", times: 1)

    page_heading = /(?=^Links on page: )/
    assert_equal SUCESS_EXPECTED_OUTPUT.split(page_heading).sort,
                 output.split(page_heading).sort
  end

  def test_discovered_url_starts_while_sibling_is_still_fetching
    app = App.new(domain: DOMAIN, number_of_threads: 2)
    slow_started = Queue.new
    child_started = Queue.new
    child_started_before_slow_finished = false

    stub_request(:get, DOMAIN).to_return(body: '<a href="/slow">Slow</a><a href="/fast">Fast</a>')
    stub_request(:get, "#{DOMAIN}/slow").to_return do
      slow_started << true
      child_started_before_slow_finished = child_started.pop(timeout: 3)
      { body: '<a href="/child#details">Child details</a>' }
    end
    stub_request(:get, "#{DOMAIN}/fast").to_return do
      body = slow_started.pop(timeout: 3) ? '<a href="/child">Child</a>' : ''
      { body: }
    end
    stub_request(:get, "#{DOMAIN}/child").to_return do
      child_started << true
      { body: '' }
    end

    output, = capture_io { app.crawl }

    assert child_started_before_slow_finished, 'Expected the child request to start before the slow request finished'
    assert_requested(:get, "#{DOMAIN}/child", times: 1)
    assert_includes output, "Links on page: #{DOMAIN}/child\n"
  end

  def test_app_no_links
    expected_output = "Links on page: https://www.example.com\n"
    no_links = File.read('test/fixtures/no_links.html')
    stub_request(:get, 'https://www.example.com/').to_return(body: no_links)

    assert_output(expected_output) do
      @app.crawl()
    end
  end

  def test_app_site_connection_error
    expected_output = "Site can't be reached, connection refused: www.example.com:443\nLinks on page: https://www.example.com\n"
    stub_request(:get, 'https://www.example.com/').to_raise(Errno::ECONNREFUSED)

    assert_output(expected_output) do
      @app.crawl()
    end
  end
end
