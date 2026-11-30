#!/usr/bin/env ruby
# Checks that every next_post in _posts front matter points to a real post
# file. Run standalone (not a Jekyll plugin) because the github-pages
# gem forces safe mode, which disables custom Jekyll plugins entirely.

require "yaml"
require "date"

posts_dir = File.expand_path("../_posts", __dir__)
files = Dir.glob(File.join(posts_dir, "*.md"))
slugs = files.map { |f| File.basename(f, ".md") }

front_matter = {}
files.each do |f|
  content = File.read(f)
  if content.start_with?("---")
    _, fm, = content.split(/^---\s*$/, 3)
    front_matter[File.basename(f, ".md")] = YAML.safe_load(fm, permitted_classes: [Date, Time]) || {}
  end
end

errors = []

front_matter.each do |slug, data|
  ref = data["next_post"]
  next unless ref
  ref = ref.to_s
  unless slugs.include?(ref)
    errors << "#{slug}: next_post -> '#{ref}' does not match any post file"
  end
end

if errors.any?
  warn "Broken series links found:"
  errors.each { |e| warn "  #{e}" }
  exit 1
else
  puts "All series links check out (#{files.length} posts scanned)."
end
