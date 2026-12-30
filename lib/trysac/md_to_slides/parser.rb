# frozen_string_literal: true

require "kramdown"
require_relative "fences"

module Trysac
  module MdToSlides
    # The kramdown parser with two changes: backtick fences are code blocks, and the extension
    # syntax (options, raw output, attribute lists on their own line) is off.
    class Parser < ::Kramdown::Parser::Kramdown
      # The line that ends a paragraph; a fence does too.
      PARAGRAPH_END = /#{::Kramdown::Parser::Kramdown::PARAGRAPH_END}|#{Fences::OPENING}/

      # Selects the block and span parsers.
      def initialize(source, options)
        super
        @block_parsers = @block_parsers - %i[block_extensions] - [:codeblock_fenced]
        @block_parsers.unshift(:slide_fence)
        @span_parsers -= %i[span_extensions]
      end

      # Parses a fenced code block; without a closing fence it runs to the end of the slide.
      def parse_slide_fence
        location = @src.current_line_number
        opening = @src.scan(/^.*\n/)
        fence = opening[Fences::OPENING, 1]
        language = opening.strip.delete_prefix(fence).strip[/\A[\w+#.-]+/]
        code = new_block_el(:codeblock, fence_body(fence), nil, location: location, fenced: true)
        code.attr["class"] = "language-#{language}" if language
        @tree.children << code # the result is truthy, which tells kramdown the block was handled
      end
      define_parser(:slide_fence, Fences::OPENING)

      private

      # Consumes the lines up to the closing fence and returns them.
      def fence_body(fence)
        body = +""
        until @src.eos?
          line = @src.scan(/^.*(?:\n|\z)/)
          break if Fences.closes?(fence, line.chomp)

          body << line
        end
        body
      end
    end

    # The parser for untrusted Markdown: HTML tags are plain text, which the converter escapes.
    class TextOnlyParser < Parser
      # Removes the HTML parsers.
      def initialize(source, options)
        super
        @block_parsers -= %i[block_html]
        @span_parsers -= %i[span_html]
      end
    end
  end
end
