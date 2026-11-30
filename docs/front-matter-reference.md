# Front matter reference

The full list of front matter fields the templates actually read. If you add or stop using a field, update this file (and `.claude/CLAUDE.md`'s shorter copy, if that's still in sync with this one).

## Posts (`_posts/*.md`)

Copy-paste template, every field included. Delete whatever you don't need — only `title` and `tags` are required.

```yaml
---
title: "Post Title"
tags: ["Some Tag", "Another Tag"]

# Series (optional) — see add-a-series.md. Must match a key in _data/topics.yml exactly.
series: "Series Name"

# Link to the next chapter in a series (optional). Value is the filename, no date-prefixed
# path and no extension. Verify with `make check-links`.
next_post: 2026-09-09-some-later-post-slug

# Date of a substantial rewrite (optional). Shown next to "Published" on the post, and puts
# the post in a "Recently updated" line on the home page for 30 days.
updated: 2026-09-29

# Excerpt length override for post listings (optional, default is 15-30 depending on context).
intro_truncatewords: 30

# Social/OG preview image, site-root-relative path (optional, read by jekyll-seo-tag).
image: /assets/topic-slug/social-preview.png

# Extra CSS class(es) on the post body wrapper (optional, rarely needed for posts).
css: ""

# Full-width layout instead of the centered reading column (optional, default false).
fluid: false

# External sources / further reading (optional).
biblio:
  - title: "Source Title"
    link: https://example.com/source
---
```

Field-by-field:
- `title`: Post title.
- `tags`: Array of tag names (e.g. `["API Resilience Patterns", "Code Patterns"]`); each tag becomes a `/topic/<slug>/` page.
- `series`: Optional series/collection name; must match a key in `_data/topics.yml` exactly. Adds a collection link above the title and groups the post under a shared topic page. See [add-a-series.md](add-a-series.md).
- `biblio`: Optional array of `{title, link}` objects, rendered as an "External sources" section. On a series page (see [add-a-series.md](add-a-series.md)) the `biblio` lists of all posts in that series are merged, de-duplicated and sorted by title into an "All sources in this series" section.
- `next_post`: Optional post slug, shown as a "Next chapter" link at the end of the post. Verify with `make check-links`. The other posts of the series show up in the progress bar under the series title, no front matter needed.
- `no_next`: Optional boolean; set on the last post of a finished series so it doesn't show "Next chapter: To be continued...".
- `updated`: Optional date of a substantial rewrite. The post header shows "Updated: <date>" next to "Published", and the home page shows the most recently updated post (other than the latest post) in a "Recently updated" line under the Latest card, for 30 days after that date. The 30 days are counted when the site is built, so the line disappears on the first build after that.
- `intro_truncatewords`: Optional override for how many words of the excerpt to show in post listings.
- `image`: Optional path to a social/OG preview image, picked up by the jekyll-seo-tag plugin.
- `css`: Optional extra CSS class(es) applied to the post body wrapper.
- `fluid`: Optional boolean; when true, renders the page in the full-width layout instead of the centered reading column.
- `reviewer`: Optional name of someone who reviewed the post. Shown in the post header as "With thanks to <name>" after the author, not as an author.
- `reviewer_url`: Optional link for the reviewer's name.
- `author`: Defaults to "Ines Panker" via `_config.yml`; can be overridden per post (rare, no example above since it's basically never needed).

## Topic pages (`tags/*.md`)

Pages with `layout: topic` support three fields. Copy-paste template for a brand new plain topic:

```yaml
---
layout: topic
title: My Topic Name
permalink: /topic/my-topic-name/
tags: My Topic Name
---

One or two sentences describing what this topic covers.
```

- `title`: Page title.
- `permalink`: URL for the topic page, e.g. `/topic/algorithms/`.
- `tags`: The single tag name this page filters posts by (a plain string here, not an array — this is the one place it isn't a list).

## Series data (`_data/topics.yml`)

Copy-paste template for a new entry, plus the `collection_tags` line that makes it a "series" instead of a plain topic (see [add-a-series.md](add-a-series.md) for the full walkthrough):

```yaml
My New Series:
  display_title: "My New Series"
  icon: "your-icon-name"   # optional — see add-a-custom-icon.md; omit to use the default "stack" icon
  home_intro: ""           # optional, currently unused, reserved for future use

collection_tags:
  - My New Series
```

- `display_title`: Shown instead of the raw key wherever the series is referenced.
- `icon`: Optional icon name from `_includes/career_icon.html`, used instead of the default "stack" icon on the topic page and homepage cards. See [add-a-custom-icon.md](add-a-custom-icon.md).
- `home_intro`: Short blurb field (currently unused, reserved for future use).

The `collection_tags` key lists which tag names count as a "series" (collection icon, "part of a series" framing) rather than a plain topic.

## Talks (`_data/talk_catalogue.yml`)

One entry per talk, and it holds everything: the pitch shown on `/talks/`, and the landing page at `/talk/<key>/` that the QR code on the closing slide points at.

```yaml
- key: api-resilience
  title: "Their API Went Down. So Why Is My App on Fire?"
  series: API Resilience Patterns
  post_slugs:
    - impact-of-a-deploy
  description: Every API is doing its own thing...
  abstract: |
    Third-party APIs are fickle and entirely out of your control...

    You have a chart on your home page...
```

- `key`: Stable id, and the URL: `/talk/api-resilience/`. Don't change it once a QR code is printed.
- `title`: The one title of the talk. There is no subtitle.
- `description`: The short pitch, shown on the `/talks/` catalogue cards, and on the talk page when there's no `abstract`. Markdown.
- `abstract`: Optional longer text for the talk's own page, markdown, usually several paragraphs.
- `series`: Optional series name, exactly as in `_data/topics.yml`. Every post in it contributes to the reference list.
- `post_slugs`: Optional list of post slugs (the filename without the date prefix and extension). Use it alongside `series`, instead of it, or with several posts.
- `feature: true`: Optional. Shows the talk's card in the catalogue on `/talks/`. Without it the talk still gets its own page, it's just not listed.
- `page: false`: Optional. Skips the landing page for a talk that shouldn't have one yet.

The reference list on the page is collected from the `biblio` of every post named by `series` and `post_slugs` together, deduplicated by link and sorted by title. The series and each named post also get a button at the bottom of the page.

### The pages under `talk/`

`talk/<key>.md` is **generated** — run `make talk-pages` after adding or renaming a talk. The files carry nothing but `layout`, `permalink`, `talk` (the catalogue key) and `title`; `_layouts/talk.html` reads everything else back out of the catalogue. They exist only because a Jekyll generator plugin would be ignored: the `github-pages` gem runs Jekyll in safe mode, so `_plugins/` never loads.

Removing a talk from the catalogue and re-running the script deletes its page too.

## Appearances (`_data/talks.yml`)

One entry per time a talk was given. `talk: <key>` points at the catalogue entry, which is what puts the "↳ Talk page" link in the table on `/talks/`. Leave it out for an old talk that has no catalogue entry. Such a talk can instead have `post_slug: <slug>` (the post's filename without date and extension), which shows a "↳ Blog post" link. The per-appearance `title` is the title as delivered at that event, which often differs from the catalogue title.

`date` is the conference's first day (`2026-11-05`). Talks are sorted newest first by this date, so the order of entries in the file doesn't matter. The page shows it as "Nov 2026" and marks the talk as upcoming while that day hasn't passed yet. That check runs at build time, so a talk stays "upcoming" until the next build after its date.
