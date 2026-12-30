# frozen_string_literal: true

module Trysac
  module MdToSlides
    # Finds fenced code blocks, so the splitter, the notes and the parser agree on what is code.
    module Fences
      # An opening fence: up to three spaces, then at least three backticks or tildes.
      OPENING = /^ {0,3}(`{3,}(?=[^`\n]*$)|~{3,})/
      # A line that separates two slides.
      SEPARATOR = /\A\s*---\s*\z/

      module_function

      # Tells for each line whether it belongs to a fenced code block, fences included.
      #
      # @param lines [Array<String>] lines without their line endings
      # @return [Array<Boolean>] one value per line
      def mask(lines)
        fence = nil
        lines.map do |line|
          inside = !fence.nil?
          if inside
            fence = nil if closes?(fence, line)
          else
            fence = line[OPENING, 1]
          end
          inside || !fence.nil?
        end
      end

      # Reports whether the line closes the given fence.
      def closes?(fence, line)
        line.match?(/\A {0,3}#{Regexp.escape(fence[0])}{#{fence.length},}\s*\z/)
      end

      # Returns the index of the first line outside a fence that matches the pattern.
      def index_outside(lines, pattern)
        fenced = mask(lines)
        lines.each_index.find { |index| !fenced[index] && lines[index].match?(pattern) }
      end
    end
  end
end
