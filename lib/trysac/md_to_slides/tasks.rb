# frozen_string_literal: true

require "rake"
require_relative "../md_to_slides"

module Trysac
  module MdToSlides
    # Defines the `slides:build` Rake task.
    module Tasks
      extend Rake::DSL

      # Registers the `slides:build` Rake task.
      def self.define_tasks
        namespace :slides do
          desc "Build HTML slide deck from Markdown"
          task :build, [:input, :output] do |_t, args|
            Tasks.build(args[:input], args[:output])
          end
        end
      end

      # Renders the input Markdown file to the output HTML file.
      def self.build(input, output)
        raise ArgumentError, "both input and output arguments are required" if input.nil? || output.nil?

        input_path = File.expand_path(input)
        markdown = File.read(input_path, mode: "r:bom|utf-8")
        html = MdToSlides.render(markdown, source_dir: File.dirname(input_path))
        File.binwrite(output, html)
        puts "Generated #{output} from #{input}"
      end
    end
  end
end

Trysac::MdToSlides::Tasks.define_tasks if defined?(Rake::DSL)
