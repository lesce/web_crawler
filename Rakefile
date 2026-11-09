# frozen_string_literal: true

require 'minitest/test_task'
require 'benchmark'
require_relative 'lib/app'

Minitest::TestTask.create(:test) do |t|
  t.libs << "test"
  t.libs << "lib/app"
  t.test_globs = ["test/**/*_test.rb"]
end

task :run do
  if ENV['DOMAIN_TO_CRAWL'].nil?
    puts "Please provide a domain to crawl by using DOMAIN_TO_CRAWL environment variable."
  else
    number_of_threads = ENV['NUMBER_OF_THREADS']&.to_i || 4
    App.new(domain: ENV['DOMAIN_TO_CRAWL'], number_of_threads:).crawl
  end
end