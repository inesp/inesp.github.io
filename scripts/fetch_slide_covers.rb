#!/usr/bin/env ruby
# Downloads the cover slide of every deck a talk page can link, into
# assets/slides/<deck-slug>.jpg (the last part of the Speaker Deck URL). Named after
# the deck, not the talk, so the picture always belongs to the deck the page links.
#
# Every deck counts: the catalogue's pinned slides_link and every slides_link in
# _data/talks.yml on a delivery with a talk key (only those have a talk page), because a talk page opened with ?at=<conference> shows that
# conference's deck (see _layouts/talk.html).
#
# Only Speaker Deck links are fetched: their page names the cover in og:image.
# A deck's cover is fetched once. Run it with:  make talk-pages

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

links = load_yaml(CATALOGUE).map { |talk| talk["slides_link"] }
links += load_yaml(DELIVERIES).select { |delivery| present?(delivery["talk"]) }.map { |delivery| delivery["slides_link"] }
links = links.select { |link| present?(link) }.map { |link| link.to_s.strip }.uniq

links.each do |link|
  deck = link.sub(/\?.*\z/, "").chomp("/").split("/").last
  target = File.join(COVER_DIR, "#{deck}.jpg")
  next if File.exist?(target)

  unless link.include?("speakerdeck.com")
    warn "#{deck}: not on Speaker Deck (#{link}), add assets/slides/#{deck}.jpg by hand"
    next
  end

  begin
    image = fetch(cover_url(link))
    raise "not a JPEG" unless image.b.start_with?(JPEG_MAGIC)

    File.binwrite(target, image)
    puts "cover saved: assets/slides/#{deck}.jpg"
  rescue StandardError => error
    warn "#{deck}: could not fetch the cover (#{error.message})"
  end
end
