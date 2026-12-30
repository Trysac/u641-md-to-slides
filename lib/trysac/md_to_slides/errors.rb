# frozen_string_literal: true

# Namespace for the libraries of this repository.
module Trysac
  module MdToSlides
    # Base error for the library.
    class Error < StandardError; end

    # Raised when an image asset is missing or outside the allowed source directory.
    class MissingAsset < Error
      # @return [String] the asset path as written in the Markdown source
      # @return [String, nil] the source directory the path is resolved against
      attr_reader :path, :source_dir

      # Creates the error for the given asset path.
      #
      # @param path [String] the asset path from the Markdown source
      # @param source_dir [String, nil] the allowed source directory
      # @param reason [String, nil] an optional explicit reason
      def initialize(path, source_dir = nil, reason = nil)
        @path = path
        @source_dir = source_dir
        message = if reason
                    "Image asset #{reason}: #{path}"
                  elsif source_dir
                    "Image asset not found or outside source directory: #{path} (source dir: #{source_dir})"
                  else
                    "Image asset not found: #{path}"
                  end
        super(message)
      end
    end
  end
end
