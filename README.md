# md-to-slides

`md-to-slides` turns a Markdown file into one static HTML slide deck. The generated file opens without a network connection, supports keyboard navigation, includes speaker notes, and prints one slide per page.

## Installation

The gem is not published. Add it from the repository to your Gemfile:

```ruby
gem 'u641-md-to-slides', git: 'https://github.com/Trysac/u641-md-to-slides.git'
```

Then run:

```bash
bundle install
```

## Usage

```ruby
require 'trysac/md_to_slides'

markdown = File.read('talk.md')
html = Trysac::MdToSlides.render(markdown, source_dir: Dir.pwd)
File.write('talk.html', html)
```

`Trysac::MdToSlides.render(markdown, source_dir: Dir.pwd, allow_html: false)` returns a complete HTML document. `source_dir` is the directory used to resolve local images; `allow_html` defaults to `false`. Missing images, images outside `source_dir`, and images over the per-image limit raise `Trysac::MdToSlides::MissingAsset`. The default limits are 1 MB of input, 100 slides, and 5 MB per image. Unknown front matter keys produce a warning. The public entry points are `Trysac::MdToSlides.render`, `Trysac::MdToSlides::Deck`, and `Trysac::MdToSlides::MissingAsset`.

The Rake task `slides:build` builds the same output from the command line:

```ruby
# Rakefile
require 'trysac/md_to_slides/tasks'
```

```bash
rake 'slides:build[talk.md,talk.html]'
```

## Behaviour

- A `---` line starts a new slide. Inside a fenced code block it is code. A `---` at the very start or end adds no empty slide.
- Front matter is a leading block between two `---` lines in which every line has the form `key: value`. `title:` and `lang:` set `<title>` and `<html lang="...">`; any other key adds a warning to `Deck#warnings`. A leading `---` followed by anything else is a separator.
- The text after a `Note:` line goes to `<aside class="notes">`, hidden on screen and in print. `Note:` inside a code block is code.
- Markdown is parsed by [kramdown](https://kramdown.gettalong.org), with backtick and tilde fences. Its `{: ...}` and `{:: ...}` extensions are off, and headings get no `id`. Each slide is converted on its own, so link references and footnotes belong to the slide that defines them.
- Raw HTML is shown as text. `allow_html: true` keeps it, and then an external `src`, `srcset`, `poster`, `data`, `<link>`, `@import` or style `url(...)` raises `MissingAsset`. Raw HTML is not sanitized: use the option only with input you trust.
- A link keeps its `href` when it is relative or uses `http`, `https`, `mailto` or `tel`. Any other scheme, such as `javascript:`, loses it.
- Local images become base64 `data:` URIs. An external image raises `MissingAsset`.
- `ArrowRight`, `ArrowLeft`, `Home` and `End` move between slides, and `#slide-2` opens the second one. Without JavaScript all slides show one under another. The specs check that the script has these parts; they do not run it in a browser.
- Each slide has an `aria-label` such as `Slide 1 of 2`. Printing puts each slide on its own page (`break-after: page`).
- The same input and options produce the same bytes.

See [docs/SECURITY.md](docs/SECURITY.md) for the threat model and limits.

## How to verify

```bash
bundle exec rspec
ruby scripts/check.rb
```

## License

MIT
