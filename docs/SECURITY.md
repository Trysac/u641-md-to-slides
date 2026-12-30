# Security

This library produces static HTML slide decks. Threat model:

## Defended

- **Untrusted Markdown input**: input size is limited to 1 MB, slide count to 100, and image size to 5 MB per image.
- **Raw HTML injection**: raw HTML is escaped by default. `allow_html: true` disables this and must be used only with trusted input.
- **Attributes**: without `allow_html`, elements keep only `href`, `src`, `alt`, `title` and `class`; kramdown's attribute and option syntax is off.
- **Unsafe links**: a link keeps its `href` only when it is relative or uses `http`, `https`, `mailto` or `tel`. Entities, spaces and control characters are decoded before the check.
- **Path traversal**: local images must resolve within `source_dir`; paths outside are rejected and raise `Trysac::MdToSlides::MissingAsset`.
- **External resources**: external images are refused. With `allow_html: true`, so are external `src`, `srcset`, `poster`, `data`, `<link>`, `@import` and style `url(...)` addresses.
- **Deterministic output**: the same input and options produce identical bytes.

## Not defended

- `allow_html: true` embeds raw HTML from the input; the library does not sanitize it. Scripts in it run, and they can load anything; CSS `url(...)` values are not checked.
- The library does not provide a content security policy, authentication, a server, or network isolation beyond omitting generated external references.
- Local image files are read from `source_dir`; the library does not inspect their contents beyond embedding them as data.
- Inputs over the size, slide-count, or image-size limits are rejected by the documented limits.

Report security issues through the project's issue tracker.
