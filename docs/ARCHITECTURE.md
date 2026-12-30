# Architecture

`md-to-slides` is split into a small set of classes:

- `Trysac::MdToSlides` – public entry point with the `render` method.
- `Trysac::MdToSlides::Deck` – parses the Markdown, manages options, and produces the final HTML.
- `Trysac::MdToSlides::FrontMatter` – separates and parses the `key: value` block at the top.
- `Trysac::MdToSlides::Fences` – finds fenced code blocks; the splitter, the notes and the parser share it.
- `Trysac::MdToSlides::Text` – splits slides and converts images to data URIs.
- `Trysac::MdToSlides::Parser` and `TextOnlyParser` – kramdown parsers with fences and without its extension syntax; the second one reads HTML tags as text.
- `Trysac::MdToSlides::SlideRenderer` – converts one slide and checks its links, images and raw elements.
- `Trysac::MdToSlides::Document`, `Stylesheet` and `Script` – the HTML document, its CSS and its JavaScript.
- `Trysac::MdToSlides::MissingAsset` – error raised when an image is missing, outside the source directory, or too large.
- `Trysac::MdToSlides::Tasks` – defines the `slides:build` Rake task.

The rendering pipeline:

1. The input Markdown is checked against size and slide-count limits.
2. Front matter (if present) is parsed to extract `title` and `lang`.
3. The body is split into slides on `---` lines, ignoring fenced code blocks.
4. Each slide is processed:
   - Speaker notes (lines after `Note:`) are extracted into a separate fragment.
   - kramdown parses the slide and the notes into a tree; without `allow_html`, HTML tags are text.
   - The tree is checked: unsafe links lose their address, local images become data URIs, external ones raise an error.
   - kramdown converts the tree to HTML and escapes text once.
5. The final HTML document is assembled with inline CSS, JavaScript, and the slides.

Design decisions:

- **Self-contained output**: No external resources are referenced; all styles, scripts, and images are inlined.
- **Progressive enhancement**: The basic content is visible without JavaScript; JavaScript adds one-slide-at-a-time navigation.
- **Checks on the tree, not on the source text**: reference links, titles, entities and footnotes get the same treatment as the plain forms, and code is never touched.
- **Security**: Raw HTML is escaped by default, dangerous links are stripped, and image paths are validated against the source directory.
