# frozen_string_literal: true

require "faraday"
require "faraday/net_http_persistent"

USER_AGENT = 'Andreis Crawler'

class HttpClient
  def initialize(domain)
    @http = Faraday.new(url: domain) do |f|
      f.headers['User-Agent'] = USER_AGENT
      f.adapter :net_http_persistent
    end
  end

  def get(path)
    @http.get(path)
  rescue Exception => e
    puts "Site can't be reached, #{e}"
  end
end
