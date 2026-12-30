# frozen_string_literal: true

require_relative "md_to_slides/errors"
require_relative "md_to_slides/text"
require_relative "md_to_slides/deck"

module Trysac
  # Render Markdown documents into static, self-contained HTML slide decks.
  module MdToSlides
    # Render Markdown to a self-contained HTML slide deck.
    #
    # @param markdown [String] the Markdown source
    # @param options [Hash] :source_dir, :allow_html, :max_input_size, :max_slides and :max_image_size
    # @return [String] HTML document
    def self.render(markdown, **)
      Deck.new(markdown, **).to_html
    end
  end
end
