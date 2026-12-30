# frozen_string_literal: true

require "spec_helper"
require "fileutils"
require "tmpdir"

RSpec.describe Trysac::MdToSlides::SlideRenderer do
  # Returns the HTML of the first slide.
  def slide(markdown, **)
    Trysac::MdToSlides::Deck.new(markdown, **).slides.first[:content]
  end

  describe "code" do
    it "keeps the language of a fence and escapes its text once" do
      expect(slide("Text\n```ruby\na < b # <x> & y\n```"))
        .to end_with(%(<pre><code class="language-ruby">a &lt; b # &lt;x&gt; &amp; y\n</code></pre>\n))
    end

    it "escapes inline code once" do
      expect(slide("Use `a<b>`")).to include("<code>a&lt;b&gt;</code>")
    end

    it "keeps a fence in a list item, and one after the list outside it" do
      html = slide("- a\n  ```\n  in\n  ```\n\n~~~~\n~~~\nout\n~~~~")
      expect(html).to match(%r{<li>a\s*<pre><code>in\n</code></pre>\s*</li>})
      expect(html).to end_with("</ul>\n\n<pre><code>~~~\nout\n</code></pre>\n")
    end

    it "runs a fence without an end to the end of the slide" do
      expect(slide("```\nopen")).to eq("<pre><code>open\n</code></pre>\n")
    end
  end

  describe "text that looks like HTML" do
    it "keeps block quotes and comparisons" do
      expect(slide("> 1 < 2")).to eq("<blockquote>\n  <p>1 &lt; 2</p>\n</blockquote>\n")
    end

    it "writes no tag or attribute the author typed" do
      html = slide(<<~MD)
        <div onclick="a()">x</div>
        {::nomarkdown}<b>y</b>{:/}

        - {: onclick="b()"} item

        # Title {: onclick="c()"}
      MD
      expect(html.scan(/<[^>]*>/).grep(/div|<b>|onclick/)).to be_empty
    end
  end

  describe "links" do
    [
      "javascript:alert(1)", "JaVaScript:alert(1)", "java&#115;cript:alert(1)", "data:text/html,x",
      "vbscript:x", "&#1;javascript:alert(1)", "file:///etc/passwd"
    ].each do |address|
      it "removes the href #{address}" do
        expect(slide("[a](#{address})")).to eq("<p><a>a</a></p>\n")
        expect(slide("[a][r]\n\n[r]: #{address}")).to include("<a>a</a>")
      end
    end

    it "keeps web, mail, relative and slide links" do
      ["https://a.b/?x=1&amp;y=2", "mailto:a@b.c", "notes/a:b.html", "#slide-2"].each do |address|
        expect(slide("[a](#{address})")).to include(%(<a href="#{address}">a</a>))
      end
    end

    it "removes the href from raw HTML links too" do
      expect(slide("<a href=' javascript:alert(1)'>a</a>", allow_html: true)).to eq("<p><a>a</a></p>\n")
    end
  end

  describe "images" do
    let(:dir) { Dir.mktmpdir }

    before { File.binwrite(File.join(dir, "my pic.png"), "x") }

    after { FileUtils.remove_entry(dir) }

    [
      '![a](my%20pic.png "T")', "![a](<my pic.png>)", "![a][r]\n\n[r]: my%20pic.png",
      "text[^1]\n\n[^1]: ![a](my%20pic.png)"
    ].each do |markdown|
      it "embeds #{markdown.lines.last.strip}" do
        expect(slide(markdown, source_dir: dir)).to include('<img src="data:image/png;base64,eA==" alt="a"')
      end
    end

    it "embeds a raw HTML image and keeps its attributes" do
      html = slide('<img src="my pic.png" width="3">', source_dir: dir, allow_html: true)
      expect(html).to include('<img src="data:image/png;base64,eA==" width="3"')
    end

    it "leaves an image in code alone" do
      expect(slide("`![a](none.png)`")).to eq("<p><code>![a](none.png)</code></p>\n")
    end
  end

  describe "footnotes" do
    it "gives them ids that are unique in the deck" do
      html = Trysac::MdToSlides.render("a[^1]\n\n[^1]: x\n---\nb[^1]\n\n[^1]: y")
      ids = html.scan(/ id="([^"]+)"/).flatten
      expect(ids).to include("fn:slide-1-1", "fn:slide-2-1")
      expect(ids.uniq).to eq(ids)
    end
  end
end
