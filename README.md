# Overview
The crawler uses a fixed pool of threads to fetch and parse pages concurrently. The scheduler queues each URL once per crawl, ignoring fragment identifiers for deduplication. It prefers the shallowest URLs waiting to be fetched, and workers can start deeper pages while shallower requests are still running.
# Tech details
  * ruby as the programming language
  * docker for containerization
  * faraday and faraday-net_http_persistent a popular http wrapper for Net::HTTP and Net:HTTP::Persistent
  * nokogiri for html parsing
  * minitest and webmock for testing and mocking http requests
# Installing

## With Docker

Run command in order to build docker image:

$ docker build -t web_crawler .

Running the test suit:

$ docker run --rm -it web_crawler test

Running the application example:

$ docker run --rm -it -e DOMAIN_TO_CRAWL="https://..." -e NUMBER_OF_THREADS=40 web_crawler

## With rbenv (mac only)

Rune these commands:

$ brew install rbenv

$ rbenv install 4.0.10

$ bundle install

$ NUMBER_OF_THREADS=80 DOMAIN_TO_CRAWL="https://..." rake run
