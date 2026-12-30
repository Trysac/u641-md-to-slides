# frozen_string_literal: true

require "spec_helper"
require "fileutils"
require "open3"
require "rbconfig"
require "tmpdir"

# The examples of the README, run as they are written.
RSpec.describe "README.md" do
  let(:root) { File.expand_path("../../..", __dir__) }
  let(:dir) { Dir.mktmpdir }

  before { File.write(File.join(dir, "talk.md"), "# One\n---\n# Two\n") }

  after { FileUtils.remove_entry(dir) }

  # Writes the README example that matches a pattern to a file.
  def write_example(name, pattern)
    readme = File.read(File.join(root, "README.md"), encoding: "UTF-8")
    File.write(File.join(dir, name), readme.scan(/^```ruby\n(.*?)^```/m).flatten.grep(pattern).fetch(0))
  end

  # Runs Ruby with the library on its path and returns the deck it wrote.
  def deck_from(*)
    output, status = Open3.capture2e(RbConfig.ruby, "-I", File.join(root, "lib"), *, chdir: dir)
    raise output unless status.success?

    File.read(File.join(dir, "talk.html"), encoding: "UTF-8")
  end

  it "builds the deck with the usage example" do
    write_example("example.rb", /render/)
    expect(deck_from("example.rb")).to include("Slide 2 of 2")
  end

  it "builds the deck with the Rakefile example and slides:build[talk.md,talk.html]" do
    write_example("Rakefile", /Rakefile/)
    expect(deck_from("-S", "rake", "slides:build[talk.md,talk.html]")).to include("Slide 2 of 2")
  end
end
