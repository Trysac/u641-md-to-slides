# frozen_string_literal: true

require "spec_helper"

# The document must load nothing from the network: no `http` address in `src`, `link` or `@import`.
RSpec.describe "the generated document" do
  # Every address a browser would load by itself, taken from the text of a document.
  def loaded_addresses(html)
    tags = html.scan(/<[a-z][^>]*>/i)
    sources = tags.flat_map { |tag| tag.scan(/\s(?:src|srcset|poster|data)\s*=\s*["']?([^"'\s>]+)/i) }
    links = tags.grep(/\A<link/i).flat_map { |tag| tag.scan(/href\s*=\s*["']?([^"'\s>]+)/i) }
    (sources + links + html.scan(/@import\s+([^;]+)/i)).flatten
  end

  def external(html)
    loaded_addresses(html).grep(%r{(?:http|//)}i)
  end

  it "finds external addresses when there are some" do
    html = %(<img src="http://a.b/c.png"><link href='https://a.b/c.css'><style>@import url(http://a.b/d.css);</style>)
    expect(external(html).size).to eq(3)
  end

  it "counts 0 in a document with links, code and typed HTML" do
    html = Trysac::MdToSlides.render(<<~MD)
      # Slide
      [site](https://example.com) and `code`

      <img src="http://example.com/a.png"> <link rel="stylesheet" href="http://example.com/a.css">
    MD
    expect(html).to include('<a href="https://example.com">site</a>')
    expect(external(html).size).to eq(0)
  end

  [
    "![a](http://example.com/a.png)", "![a](//example.com/a.png)", "![a][r]\n\n[r]: https://example.com/a.png",
    "<img src='http://example.com/a.png'>", "<script src='//example.com/a.js'></script>",
    "<div><link rel='stylesheet' href='http://example.com/a.css'></div>",
    "<style>@import url(http://example.com/a.css);</style>",
    "<style>body { background: url('https://example.com/a.png') }</style>",
    "<p style='background: url(//example.com/a.png)'>a</p>",
    "<video poster='https://example.com/a.png'></video>"
  ].each do |markdown|
    it "refuses #{markdown.lines.last} with allow_html: true" do
      expect { Trysac::MdToSlides.render(markdown, allow_html: true) }
        .to raise_error(Trysac::MdToSlides::MissingAsset, /not allowed: .*example\.com/)
    end
  end
end
