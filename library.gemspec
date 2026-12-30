# frozen_string_literal: true

# Factory-owned file: agents must not edit it. The gem's runtime dependencies are added by
# `ruby scripts/add_dependency.rb`; its version lives in the file read below (the release manager).
#
# The version is read from the file, not required: Bundler evaluates this gemspec before SimpleCov starts, and a
# required version.rb would count as uncovered. The optional carriage return keeps the match on a CRLF checkout.
Gem::Specification.new do |spec|
  spec.name = "u641-md-to-slides"
  version_file = File.join(__dir__, "lib/trysac/md_to_slides/version.rb")
  spec.version = File.read(version_file)[/^\s*VERSION = "([^"]+)"\r?$/, 1]
  spec.authors = ["Miguel Gomez"]
  spec.summary = <<~SUMMARY.split.join(" ")
    Turns a Markdown file into one static HTML slide deck with keyboard control, speaker notes and a
    print style, with no network use
  SUMMARY
  # `gem build --strict` (the lint gate) warns when the description repeats the summary.
  spec.description = "#{spec.summary} A Ruby library built by the Trysac software factory."
  spec.homepage = "https://github.com/Trysac/u641-md-to-slides"
  spec.license = "MIT"
  spec.required_ruby_version = ">= 4.0"

  spec.metadata["source_code_uri"] = spec.homepage
  spec.metadata["changelog_uri"] = "#{spec.homepage}/blob/main/CHANGELOG.md"
  spec.metadata["rubygems_mfa_required"] = "true"

  spec.files = Dir["lib/**/*.rb", "CHANGELOG.md", "LICENSE", "README.md"]
  spec.require_paths = ["lib"]

  spec.add_dependency "kramdown", ">=2.5", "<3"

  spec.add_dependency "rake", ">=13", "<14"
end
