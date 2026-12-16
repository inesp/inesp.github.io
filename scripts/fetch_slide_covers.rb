#!/usr/bin/env ruby
# Downloads the cover slide of the deck each talk page links, into
# assets/slides/<deck-slug>.jpg (the last part of the Speaker Deck URL), so the talk
# page can show it (see _layouts/talk.html). Named after the deck, not the talk, so
# the picture always belongs to the deck the page links.
#
# Which deck: the same rule the talk page uses. The catalogue's slides_link if the
# talk has one, otherwise the newest delivery in _data/talks.yml that has slides,
# skipping meetups.
#
# Only Speaker Deck links are fetched: their page names the cover in og:image.
# A deck's cover is fetched once; a newer deck gets its own file. Run it with:
#   make talk-pages

require "yaml"
require "date"
require "net/http"
require "uri"
require "fileutils"

ROOT = File.expand_path("..", __dir__)
CATALOGUE = File.join(ROOT, "_data", "talk_catalogue.yml")
DELIVERIES = File.join(ROOT, "_data", "talks.yml")
COVER_DIR = File.join(ROOT, "assets", "slides")
JPEG_MAGIC = "\xFF\xD8\xFF".b

def load_yaml(path)
  YAML.safe_load_file(path, permitted_classes: [Date]) || []
end

def present?(value)
  !value.nil? && !value.to_s.strip.empty?
end

def slides_link_for(talk, deliveries)
  return talk["slides_link"] if present?(talk["slides_link"])

  newest = deliveries
    .select { |delivery| delivery["talk"] == talk["key"] && present?(delivery["slides_link"]) }
    .reject { |delivery| delivery["conf"].to_s.include?("Meetup") }
    .max_by { |delivery| delivery["date"].to_s }
  newest && newest["slides_link"]
end

def fetch(url, limit = 5)
  raise "too many redirects: #{url}" if limit.zero?

  response = Net::HTTP.get_response(URI(url))
  case response
  when Net::HTTPSuccess then response.body
  when Net::HTTPRedirection then fetch(URI.join(url, response["location"]).to_s, limit - 1)
  else raise "HTTP #{response.code} for #{url}"
  end
end

def cover_url(deck_url)
  page = fetch(deck_url)
  image = page[/<meta property="og:image" content="([^"]+)"/, 1]
  raise "no og:image on #{deck_url}" unless image

  image.sub(/\?.*\z/, "")
end

FileUtils.mkdir_p(COVER_DIR)
deliveries = load_yaml(DELIVERIES)

load_yaml(CATALOGUE).each do |talk|
  key = talk["key"].to_s
  next if key.empty?

  link = slides_link_for(talk, deliveries)
  next unless link

  deck = link.chomp("/").split("/").last
  target = File.join(COVER_DIR, "#{deck}.jpg")
  next if File.exist?(target)

  unless link.include?("speakerdeck.com")
    warn "#{key}: slides are not on Speaker Deck (#{link}), add assets/slides/#{deck}.jpg by hand"
    next
  end

  begin
    image = fetch(cover_url(link))
    raise "not a JPEG" unless image.b.start_with?(JPEG_MAGIC)

    File.binwrite(target, image)
    puts "#{key}: cover saved to assets/slides/#{deck}.jpg"
  rescue StandardError => error
    warn "#{key}: could not fetch the cover (#{error.message})"
  end
end
