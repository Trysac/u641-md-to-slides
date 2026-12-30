# Project record

## Objective

Turns a Markdown file into one static HTML slide deck with keyboard control, speaker notes and a print style, with no network use.

## Scope

- Splitting slides on `---`, ignoring `---` inside fenced code blocks.
- Extracting speaker notes into `<aside class="notes">`.
- Parsing front matter `title` and `lang`, with a warning for unknown keys.
- Escaping raw HTML by default and allowing it with `allow_html: true`.
- Removing `href` from `javascript:` links.
- Embedding local images as data URIs, with `source_dir` validation and `Trysac::MdToSlides::MissingAsset` errors.
- Producing a complete HTML document with inline CSS and JavaScript, keyboard navigation, hash deep links, progressive enhancement, `aria-label` and print styling.
- Enforcing input, slide-count and image-size limits.
- Providing the `slides:build` Rake task.

## Out of scope

- Themes loaded from the network.
- PDF files.
- Animations.
- A live server.

## Timeline

| Date | Event                                                 |
| ---- | ----------------------------------------------------- |
| 2026 | Repository created from the factory utility template. |

## Effort metrics

Measured values only; a value that has not been measured stays "pending measurement".

| Metric                  | Value               |
| ----------------------- | ------------------- |
| Tokens (input / output) | 3352466 / 197918    |
| Hours (human)           | pending measurement |
| Cost (USD)              | 0.2400              |
