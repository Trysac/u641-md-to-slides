# Testing

## Running

```sh
bundle exec rspec
ruby scripts/check.rb
```

## Policy

The specs use no network and no remote service. `bundle exec rspec` runs the suite; `ruby scripts/check.rb` runs the repository gates.

## Tiers

All specs run in one local tier with `bundle exec rspec`. The suite requires no external tool or download.

## Layout

Specs live in `spec/` and mirror `lib/` under `spec/trysac/md_to_slides/`. Each spec file starts with `require "spec_helper"`. The suite covers slide splitting on `---` (including ignoring `---` inside fenced code blocks), speaker notes, front matter, raw HTML escaping and `allow_html`, links and images in all their Markdown forms, the README examples run as written, local image embedding and `MissingAsset` errors, absence of `http` in `src`, `link`, and `@import`, keyboard script identifiers and `#slide-2` deep linking, the no-JavaScript fallback, slide `aria-label`, print `break-after: page`, and the `slides:build` Rake task's deterministic output.

The specs do not run the keyboard script or the print style in a browser.
