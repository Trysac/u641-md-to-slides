# frozen_string_literal: true

module Trysac
  module MdToSlides
    # Extracts and parses the simple front matter block at the top of a document.
    module FrontMatter
      # The line that opens and closes the block.
      MARKER = /\A\s*---\s*\z/
      # A line of the block.
      ENTRY = /\A\s*([A-Za-z][\w-]*):(?:\s+(.*))?\z/

      module_function

      # Returns [front_matter_text_or_nil, body_text]. A leading `---` opens front matter only when
      # every line up to the next one is a `key: value` entry; otherwise it is a slide separator.
      def extract(markdown)
        lines = markdown.lines(chomp: true)
        return [nil, markdown] unless lines.first&.match?(MARKER)

        closing = lines.drop(1).index { |line| line.match?(MARKER) }
        entries = closing ? lines[1..closing] : []
        return [nil, markdown] unless entries?(entries)

        [entries.join("\n"), lines.drop(closing + 2).join("\n")]
      end

      # Reports whether the lines are entries, with at least one of them.
      def entries?(lines)
        written = lines.reject { |line| line.strip.empty? }
        written.any? && written.all? { |line| line.match?(ENTRY) }
      end

      # Parses front matter lines into title, lang and warnings.
      def parse(front_matter)
        result = { title: nil, lang: nil, warnings: [] }
        front_matter.each_line(chomp: true) do |line|
          entry = line.match(ENTRY)
          assign(entry[1].downcase, entry[2].to_s.strip, result) if entry
        end
        result
      end

      # Assigns a known front matter key or records a warning for unknown keys.
      def assign(key, value, result)
        case key
        when "title", "lang"
          result[key.to_sym] = value unless value.empty?
        else
          result[:warnings] << "unknown front matter key: #{key}"
        end
      end
    end
  end
end
