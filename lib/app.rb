# frozen_string_literal: true

require 'nokogiri'
require_relative 'http_client'

class App
  def initialize(domain:, number_of_threads: 4)
    unless number_of_threads.is_a?(Integer) && number_of_threads.positive?
      raise ArgumentError, 'number_of_threads must be a positive integer'
    end

    @domain = URI(domain)
    @number_of_threads = number_of_threads
    @client = HttpClient.new(@domain)
  end

  def crawl
    jobs = Queue.new
    results = Queue.new
    workers = []
    @number_of_threads.times { workers << Thread.new { fetch_pages(jobs, results) } }

    frontier = { 0 => [@domain] }
    scheduled = Set[fetch_key(@domain)]
    in_flight = 0

    until frontier.empty? && in_flight.zero?
      # Leave pending URLs in the frontier so new, shallower work can take priority.
      while in_flight < workers.size && !frontier.empty?
        depth = frontier.each_key.min
        urls = frontier.fetch(depth)
        jobs << [urls.shift, depth]
        frontier.delete(depth) if urls.empty?
        in_flight += 1
      end
      result = results.pop
      raise result if result.is_a?(Exception)

      url, depth, links = result
      in_flight -= 1

      next_depth = depth + 1
      reject_outside_links(links).each do |link|
        next unless scheduled.add?(fetch_key(link))

        (frontier[next_depth] ||= []) << link
      end
      print_links(links, url)
    end
  ensure
    jobs&.clear
    jobs&.close
    workers&.each(&:join)
  end

  private

  def fetch_pages(jobs, results)
    while (job = jobs.pop)
      url, depth = job
      results << [url, depth, fetch_links(url)]
    end
  rescue Exception => error
    # Forward the failure so the coordinator can shut down the pool and re-raise it.
    results << error
  end

  def fetch_key(url)
    normalized = url.normalize
    normalized.fragment = nil
    normalized.to_s
  end

  def print_links(links, url)
    puts "Links on page: #{url}\n#{links.join("\n")}"
  end

  def reject_outside_links(links)
    links.reject { it.host != @domain.host }
  end

  def fetch_links(url)
    response = @client.get(url)

    return [] unless response&.success?

    Nokogiri::HTML.parse(response.body).search('a').map do |anchor|
      process_href(anchor['href'], url)
    end.compact
  end

  def process_href(href, site)
    begin
      # use URI for parsing links
      uri = URI(href)

      # handle case for relative or root relative links
      if uri.host.nil?
        site_path = File.dirname(site.path)
        # ignore if site_path is / or ex: /index.html or uri is root relative
        if site_path != "." && site_path != "/" && !uri.path&.start_with?('/')
          uri.path = "#{site_path}/#{uri.path}"
        end
        uri.host = site.host
        uri.scheme = site.scheme
      end
      return uri
    rescue
      return nil
    end
  end
end
