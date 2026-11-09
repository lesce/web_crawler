# frozen_string_literal: true

class AppUnitTest < Minitest::Test
  def setup
    @app = App.new(domain: DOMAIN)
  end

  def test_process_href
    # Test relative link without path
    assert_equal @app.send(:process_href, 'index.html', URI("#{DOMAIN}/")).to_s, URI("#{DOMAIN}/index.html").to_s
    # Test relative link with path
    assert_equal @app.send(:process_href, 'index.html', URI("#{DOMAIN}/blog/path/345/test.html")).to_s, URI("#{DOMAIN}/blog/path/345/index.html").to_s
    # Test root relative link with path
    assert_equal @app.send(:process_href, '/index.html', URI("#{DOMAIN}/blog/path/345/")).to_s, URI("#{DOMAIN}/index.html").to_s
  end

  def test_reject_links
    links = ['facebook.com', 'instagram.com', "#{DOMAIN}/blog/post1.html"].map { URI(it) }
    assert_equal @app.send(:reject_outside_links, links), [URI("#{DOMAIN}/blog/post1.html")]
  end

  def test_private_links_with_empty_array
    url = 'https://example.com'
    links = []
    expected_output = "Links on page: https://example.com\n"
    assert_output(expected_output) do
      @app.send(:print_links, links, url)
    end
  end

  def test_private_links
    url = 'https://example.com'
    links = ['link1', 'link2', 'link3']
    expected_output = "Links on page: https://example.com\nlink1\nlink2\nlink3\n"
    assert_output(expected_output) do
      @app.send(:print_links, links, url)
    end
  end
end