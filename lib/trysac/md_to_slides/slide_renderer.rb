# frozen_string_literal: true

require "cgi/escape"
require_relative "errors"
require_relative "parser"
require_relative "text"

module Trysac
  module MdToSlides
    # Converts the Markdown of one slide to HTML. Links and images are checked on the parsed tree,
    # so every way of writing them in Markdown gets the same treatment.
    class SlideRenderer
      # Schemes a link may use. A link without a scheme is relative and stays.
      LINK_SCHEMES = %w[http https mailto tel].freeze
      # Attributes an author can set without raw HTML.
      SAFE_ATTRIBUTES = %w[href src alt title class].freeze
      # Attributes of raw HTML elements that make the browser load a file.
      LOADING_ATTRIBUTES = %w[src srcset poster data].freeze
      # An address outside the document.
      EXTERNAL = %r{(?:https?:|ftp:|//)}i
      # Such an address loaded by a style: an import or a `url(...)`.
      EXTERNAL_STYLE = /(?:@import|url\()[^;)]*?#{EXTERNAL}[^;)\s"']*/i

      # @param source_dir [String, nil] the directory local images are read from
      # @param allow_html [Boolean] whether raw HTML is kept
      # @param max_image_size [Integer] the size limit of one image, in bytes
      def initialize(source_dir:, allow_html:, max_image_size:)
        @source_dir = source_dir
        @allow_html = allow_html
        @max_image_size = max_image_size
      end

      # @param markdown [String] the Markdown of a slide or of its notes
      # @param prefix [String] a prefix that keeps footnote ids unique in the document
      # @return [String] the HTML
      def render(markdown, prefix:)
        parser = @allow_html ? Parser : TextOnlyParser
        options = ::Kramdown::Options.merge(auto_ids: false, syntax_highlighter: nil, math_engine: nil,
                                            footnote_prefix: prefix)
        root, = parser.parse(markdown, options)
        check(root)
        ::Kramdown::Converter::Html.convert(root, options).first
      end

      private

      # Checks an element and everything below it; the text of a footnote is its value.
      def check(element)
        element.attr.select! { |name, _| SAFE_ATTRIBUTES.include?(name) } unless @allow_html
        check_link(element) if element.attr["href"]
        check_media(element)
        element.children.each { |child| check(child) }
        check(element.value) if element.type == :footnote
      end

      # Embeds an image, written in Markdown or in raw HTML, and checks any other raw element.
      def check_media(element)
        raw = element.type == :html_element
        if element.type == :img || (raw && element.value == "img" && element.attr["src"])
          embed(element)
        elsif raw
          check_raw_html(element)
        end
      end

      # Removes the address of a link whose scheme is not allowed.
      def check_link(element)
        address = CGI.unescapeHTML(element.attr["href"])
        scheme = address.gsub(/[[:space:]]|[[:cntrl:]]/, "")[%r{\A([^:/?#]*):}, 1]
        if scheme && !LINK_SCHEMES.include?(scheme.downcase)
          element.attr.delete("href")
        else
          element.attr["href"] = CGI.escapeHTML(address)
        end
      end

      # Replaces the address of an image with its content.
      def embed(element)
        source = CGI.unescapeHTML(element.attr["src"])
        if source.match?(/\A(?:#{EXTERNAL}|data:)/i)
          raise MissingAsset.new(source, @source_dir, "external image URLs are not allowed")
        end

        element.attr["src"] = Text.image_to_data_uri(source, source_dir: @source_dir, max_image_size: @max_image_size)
      end

      # Refuses raw HTML that would load a file from the network.
      def check_raw_html(element)
        address = loaded_addresses(element).find { |value| value.match?(/(?:\A|[\s,])#{EXTERNAL}/o) }
        address ||= style_text(element)[EXTERNAL_STYLE]
        raise MissingAsset.new(address, @source_dir, "external addresses are not allowed") if address
      end

      # Returns the addresses the browser would load for a raw HTML element.
      def loaded_addresses(element)
        names = element.value == "link" ? [*LOADING_ATTRIBUTES, "href"] : LOADING_ATTRIBUTES
        element.attr.values_at(*names).compact.map { |value| CGI.unescapeHTML(value) }
      end

      # Returns the styles of an element: its text when it is a style element, else its attribute.
      def style_text(element)
        return CGI.unescapeHTML(element.attr["style"].to_s) unless element.value == "style"

        element.children.map { |child| child.value.to_s }.join
      end
    end
  end
end
