# frozen_string_literal: true

require "cgi/escape"
require_relative "stylesheet"
require_relative "script"

module Trysac
  module MdToSlides
    # Builds the final, self-contained HTML document.
    module Document
      module_function

      # Renders the full HTML document for a deck.
      #
      # @param title [String, nil] the document title
      # @param lang [String, nil] the document language code
      # @param slides [Array<Hash>] the rendered slides
      # @return [String] the HTML document
      def render(title:, lang:, slides:)
        title_tag = title ? "<title>#{CGI.escapeHTML(title)}</title>" : "<title>Untitled</title>"
        lang_attr = lang ? %( lang="#{CGI.escapeHTML(lang)}") : ""
        page(title_tag, lang_attr, slides_html(slides))
      end

      # Wraps the slide markup in the HTML document skeleton.
      def page(title_tag, lang_attr, slides_html)
        <<~HTML
          <!DOCTYPE html>
          <html#{lang_attr}>
          <head>
            <meta charset="utf-8">
            <meta name="viewport" content="width=device-width, initial-scale=1">
            #{title_tag}
            <style>
          #{Stylesheet.css}
            </style>
          </head>
          <body>
            <main class="slides">
          #{slides_html}
            </main>
            <script>
          #{Script.javascript}
            </script>
          </body>
          </html>
        HTML
      end

      # Renders every slide, including its notes, as markup.
      def slides_html(slides)
        total = slides.size
        slides.map do |slide|
          notes_html = slide[:notes].empty? ? "" : %(<aside class="notes">\n#{slide[:notes]}\n</aside>\n)
          slide_html(slide, total, notes_html)
        end.join("\n")
      end

      # Renders the section element for a single slide.
      def slide_html(slide, total, notes_html)
        <<~SLIDE
            <section class="slide" id="slide-#{slide[:index]}" aria-label="Slide #{slide[:index]} of #{total}">
              <div class="content">
          #{slide[:content].chomp}
              </div>
          #{notes_html}
            </section>
        SLIDE
      end
    end
  end
end
