# frozen_string_literal: true

require_relative "document"
require_relative "errors"
require_relative "fences"
require_relative "front_matter"
require_relative "slide_renderer"
require_relative "text"

module Trysac
  module MdToSlides
    # Represents a parsed slide deck. Use MdToSlides.render for a one-shot conversion.
    class Deck
      # Default maximum size of the Markdown source in bytes.
      DEFAULT_MAX_INPUT_SIZE = 1_000_000 # bytes
      # Default maximum number of slides in a deck.
      DEFAULT_MAX_SLIDES = 100
      # Default maximum size of a single embedded image in bytes.
      DEFAULT_MAX_IMAGE_SIZE = 5_000_000 # bytes per image
      # The line that starts the speaker notes of a slide.
      NOTE = /\A\s*Note:\s*/i

      # @return [String, nil] the document title from the front matter
      # @return [String, nil] the language code from the front matter
      # @return [Array<Hash>] the parsed slides
      # @return [Array<String>] warnings collected while parsing
      attr_reader :title, :lang, :slides, :warnings

      # Parses the Markdown and prepares the slides.
      #
      # @param markdown [String] the Markdown source
      # @param options [Hash] :source_dir, :allow_html, :max_input_size, :max_slides and :max_image_size
      def initialize(markdown, **options)
        raise ArgumentError, "markdown must be a String" unless markdown.is_a?(String)

        @max_input_size = options.fetch(:max_input_size, DEFAULT_MAX_INPUT_SIZE)
        @max_slides = options.fetch(:max_slides, DEFAULT_MAX_SLIDES)
        @renderer = build_renderer(options)
        @warnings = []
        check_input_size(markdown)
        parse_front_matter_and_slides(markdown)
      end

      # Renders the deck as a complete HTML document.
      #
      # @return [String] the HTML document
      def to_html
        Document.render(title: @title, lang: @lang, slides: @slides)
      end

      private

      # Creates the converter of the slides from the options of the deck.
      def build_renderer(options)
        SlideRenderer.new(source_dir: options[:source_dir] && File.expand_path(options[:source_dir]),
                          allow_html: options[:allow_html] || false,
                          max_image_size: options.fetch(:max_image_size, DEFAULT_MAX_IMAGE_SIZE))
      end

      # Raises when the Markdown source exceeds the configured size limit.
      def check_input_size(markdown)
        return if markdown.bytesize <= @max_input_size

        raise ArgumentError, "markdown exceeds maximum allowed size (#{@max_input_size} bytes)"
      end

      # Extracts the front matter and converts each slide of the body.
      def parse_front_matter_and_slides(markdown)
        front_matter, body = FrontMatter.extract(without_byte_order_mark(markdown))
        apply_front_matter(FrontMatter.parse(front_matter)) if front_matter
        slide_markdowns = without_blank_ends(Text.split_slides(body))
        check_slide_count(slide_markdowns)
        @slides = slide_markdowns.map.with_index { |md, i| process_slide(md, i + 1) }
      end

      # Drops the mark some editors write before the first character of a UTF-8 file.
      def without_byte_order_mark(markdown)
        markdown.encoding == Encoding::UTF_8 ? markdown.delete_prefix("\uFEFF") : markdown
      end

      # Drops the empty slide a separator at the very start or end would leave.
      def without_blank_ends(slides)
        slides = slides.drop(1) if slides.first&.strip&.empty?
        slides = slides[...-1] if slides.last&.strip&.empty?
        slides
      end

      # Raises when the deck has more slides than allowed.
      def check_slide_count(slide_markdowns)
        return if slide_markdowns.size <= @max_slides

        raise ArgumentError, "too many slides (#{slide_markdowns.size}), maximum is #{@max_slides}"
      end

      # Stores the title, language and warnings parsed from the front matter.
      def apply_front_matter(info)
        @title = info[:title]
        @lang = info[:lang]
        @warnings.concat(info[:warnings])
      end

      # Converts one slide's Markdown into its slide and notes HTML.
      def process_slide(markdown, index)
        slide, notes = extract_notes(markdown)
        { content: @renderer.render(slide, prefix: "slide-#{index}-"),
          notes: notes.empty? ? "" : @renderer.render(notes, prefix: "notes-#{index}-"),
          index: index }
      end

      # Splits the slide Markdown into slide content and speaker notes. A `Note:` in code is code.
      def extract_notes(markdown)
        lines = markdown.lines(chomp: true)
        note_index = Fences.index_outside(lines, NOTE)
        return [markdown, ""] unless note_index

        notes = lines[note_index..]
        notes[0] = notes[0].sub(NOTE, "")
        [lines[...note_index].join("\n"), notes.join("\n")]
      end
    end
  end
end
