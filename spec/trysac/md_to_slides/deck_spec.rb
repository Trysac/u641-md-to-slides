# frozen_string_literal: true

require "spec_helper"
require "tmpdir"
require "fileutils"
require "rake"
require "trysac/md_to_slides/tasks"

RSpec.describe Trysac::MdToSlides::Deck do
  describe "rendering slides" do
    it "splits on --- and creates section elements with ids slide-1, slide-2" do
      markdown = "# One\n---\n# Two"
      html = Trysac::MdToSlides.render(markdown)
      expect(html.scan(/<section class="slide" id="slide-(\d+)"/).flatten).to eq(%w[1 2])
      expect(html).to include('aria-label="Slide 1 of 2"')
      expect(html).to include('aria-label="Slide 2 of 2"')
    end

    it "does not split on --- inside a fenced code block" do
      markdown = "# Slide 1\n```\n---\n```\n# Still slide 1\n---\n# Slide 2"
      html = Trysac::MdToSlides.render(markdown)
      expect(html.scan('<section class="slide"').size).to eq(2)
      expect(html).to include("<pre><code>---\n</code></pre>")
    end

    it "extracts Note: lines into a .notes aside" do
      markdown = "# Slide\nContent\nNote: This is a note"
      html = Trysac::MdToSlides.render(markdown)
      expect(html).to include('<aside class="notes">')
      expect(html).to include("This is a note")
    end

    it "hides the notes on the slide" do
      markdown = "# Slide\nContent\nNote: This is a note"
      html = Trysac::MdToSlides.render(markdown)
      expect(html).to include(".notes {\n  display: none;\n}")
      content_part = html.split('<div class="content">')[1].split("</div>")[0]
      expect(content_part).not_to include("This is a note")
    end

    it "parses front matter title and lang and warns on unknown keys" do
      markdown = "---\ntitle: Demo\nlang: es\nfoo: bar\n---\n# Slide"
      deck = described_class.new(markdown)
      expect(deck.title).to eq("Demo")
      expect(deck.lang).to eq("es")
      expect(deck.warnings).to include("unknown front matter key: foo")
    end

    it "writes front matter title and lang into the HTML" do
      markdown = "---\ntitle: Demo\nlang: es\n---\n# Slide"
      html = Trysac::MdToSlides.render(markdown)
      expect(html).to include("<title>Demo</title>")
      expect(html).to include('<html lang="es">')
    end

    it "escapes raw HTML by default" do
      markdown = "<script>alert(1)</script>"
      html = Trysac::MdToSlides.render(markdown)
      expect(html).not_to include("<script>alert(1)</script>")
      expect(html).to include("&lt;script&gt;alert(1)&lt;/script&gt;")
    end

    it "keeps raw HTML when allow_html is true" do
      markdown = "<script>alert(1)</script>"
      html = Trysac::MdToSlides.render(markdown, allow_html: true)
      expect(html).to include("<script>alert(1)</script>")
    end

    it "removes javascript: href from links" do
      markdown = "[Click](javascript:alert(1))"
      html = Trysac::MdToSlides.render(markdown)
      expect(html).to include("<a>Click</a>")
      expect(html).not_to include("href=")
    end

    context "with image embedding" do
      let(:source_dir) { Dir.mktmpdir }

      after { FileUtils.remove_entry(source_dir) }

      it "embeds local images as data URIs" do
        File.write(File.join(source_dir, "image.png"), "\x89PNG\r\n\x1A\n")
        markdown = "![alt](image.png)"
        html = Trysac::MdToSlides.render(markdown, source_dir: source_dir)
        expect(html).to include("data:image/png;base64,")
        expect(html).not_to include("image.png")
      end

      it "raises MissingAsset for missing image" do
        markdown = "![alt](missing.png)"
        expect do
          Trysac::MdToSlides.render(markdown, source_dir: source_dir)
        end.to raise_error(Trysac::MdToSlides::MissingAsset, /missing\.png/)
      end

      it "refuses paths outside source_dir" do
        Dir.mktmpdir do |outside_dir|
          File.write(File.join(outside_dir, "secret.png"), "secret")
          expect do
            Trysac::MdToSlides.render("![alt](../secret.png)", source_dir: source_dir)
          end.to raise_error(Trysac::MdToSlides::MissingAsset, /outside source directory/)
        end
      end
    end

    it "refuses external image URLs" do
      markdown = "# Slide\n![external](http://example.com/image.png)"
      expect do
        Trysac::MdToSlides.render(markdown)
      end.to raise_error(Trysac::MdToSlides::MissingAsset, /external image URLs are not allowed/)
    end

    it "handles arrow keys in JavaScript" do
      html = Trysac::MdToSlides.render("# One\n---\n# Two")
      expect(html).to include("case 'ArrowRight':")
      expect(html).to include("case 'ArrowLeft':")
    end

    it "handles Home and End keys in JavaScript" do
      html = Trysac::MdToSlides.render("# One\n---\n# Two")
      expect(html).to include("case 'Home':")
      expect(html).to include("case 'End':")
    end

    it "opens the second slide from the address #slide-2" do
      html = Trysac::MdToSlides.render("# Slide 2\n---\n# Two")
      expect(html.scan('id="slide-2"').size).to eq(1)
      expect(html).to include("document.getElementById(location.hash.slice(1))")
      expect(html).to include("window.addEventListener('hashchange', handleHash)")
    end

    it "shows all slides stacked when JavaScript is disabled (CSS default)" do
      html = Trysac::MdToSlides.render("# One\n---\n# Two")
      expect(html).to match(/^@media screen \{\n(?:  .*\n)*?  body\.js-enabled \.slide \{\n    display: none;/)
      expect(html).not_to match(/^\s*\.slide \{\n\s*display: none;/)
    end

    it "includes print styles with break-after: page" do
      html = Trysac::MdToSlides.render("# One")
      expect(html).to include("@media print")
      expect(html).to include("break-after: page;")
      expect(html).not_to match(/^body\.js-enabled/)
    end

    it "enforces max_input_size and max_slides" do
      expect do
        Trysac::MdToSlides.render("x" * 1_000_001)
      end.to raise_error(ArgumentError, /exceeds maximum allowed size/)

      many_slides = (1..101).map { |i| "Slide #{i}" }.join("\n---\n")
      expect do
        Trysac::MdToSlides.render(many_slides)
      end.to raise_error(ArgumentError, /too many slides/)
    end
  end

  describe "Rake task" do
    def build_slides(input, output)
      Rake::Task["slides:build"].reenable
      Rake::Task["slides:build"].invoke(input, output)
      File.binread(output)
    end

    it "builds HTML and is deterministic" do
      Dir.mktmpdir do |dir|
        input = File.join(dir, "talk.md")
        output = File.join(dir, "talk.html")
        File.write(input, "# Hello\n---\n# World")
        first = build_slides(input, output)
        second = build_slides(input, output)
        expect(File.exist?(output)).to be true
        expect(second).to eq(first)
      end
    end

    it "accepts relative paths as in slides:build[talk.md,talk.html]" do
      Dir.mktmpdir do |dir|
        Dir.chdir(dir) do
          File.write("talk.md", "# Hello\n---\n# World")
          build_slides("talk.md", "talk.html")
          expect(File.exist?("talk.html")).to be true
        end
      end
    end
  end
end
