# frozen_string_literal: true

require "uri"
require_relative "errors"
require_relative "fences"

module Trysac
  module MdToSlides
    # Internal utility functions for the slide deck generation.
    module Text
      # Map of file extensions to MIME types used for embedded images.
      MIME_TYPES = {
        ".png" => "image/png",
        ".jpg" => "image/jpeg",
        ".jpeg" => "image/jpeg",
        ".gif" => "image/gif",
        ".svg" => "image/svg+xml",
        ".webp" => "image/webp",
        ".bmp" => "image/bmp",
        ".ico" => "image/x-icon"
      }.freeze

      module_function

      # Converts a local image path to a data URI.
      def image_to_data_uri(path, source_dir:, max_image_size:)
        raise MissingAsset.new(path, nil) if source_dir.nil?

        real_path = resolve_asset_path(path, source_dir)
        raise MissingAsset.new(path, source_dir, "Image file too large") if File.size(real_path) > max_image_size

        encoded = [File.binread(real_path)].pack("m0")
        "data:#{mime_type_for(real_path)};base64,#{encoded}"
      end

      # Resolves an asset path, refusing files outside source_dir.
      def resolve_asset_path(path, source_dir)
        candidates = [path, decode(path)].map { |name| File.expand_path(name, source_dir) }
        full_path = candidates.find { |file| File.file?(file) }
        raise MissingAsset.new(path, source_dir) unless full_path

        real_source = File.realpath(source_dir)
        real_path = File.realpath(full_path)
        raise MissingAsset.new(path, source_dir) unless inside_source?(real_path, real_source)

        real_path
      end

      # Decodes the %20 style escapes of an address; a malformed one stays as written.
      def decode(path)
        URI.decode_uri_component(path)
      rescue ArgumentError
        path
      end

      # Reports whether the file is below the source directory.
      def inside_source?(real_path, real_source)
        real_path.start_with?(real_source.chomp(File::SEPARATOR) + File::SEPARATOR)
      end

      # Determines MIME type from file extension.
      def mime_type_for(file_path)
        MIME_TYPES.fetch(File.extname(file_path).downcase, "application/octet-stream")
      end

      # Splits markdown into slides, respecting fenced code blocks.
      # Returns array of markdown strings (one per slide).
      def split_slides(markdown)
        return [] if markdown.empty?

        lines = markdown.lines(chomp: true)
        separators = Fences.mask(lines).zip(lines).map { |fenced, line| !fenced && line.match?(Fences::SEPARATOR) }
        slides = [[]]
        lines.zip(separators) { |line, separator| separator ? slides << [] : slides.last << line }
        slides.map { |slide| slide.join("\n") }
      end
    end
  end
end
