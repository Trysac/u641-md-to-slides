# frozen_string_literal: true

require "spec_helper"

RSpec.describe Trysac::MdToSlides::Deck do
  def contents(markdown)
    described_class.new(markdown).slides.map { |slide| slide[:content] }
  end

  it "reads a leading --- without entries as a separator" do
    expect(contents("---\n# One\n---\n# Two\n---\n")).to eq(["<h1>One</h1>\n", "<h1>Two</h1>\n"])
  end

  it "keeps prose with a colon between separators as a slide" do
    expect(contents("---\nKey: value\nand prose\n---\n# Two").size).to eq(2)
  end

  it "keeps a blank slide in the middle" do
    expect(contents("# One\n---\n\n---\n# Three").size).to eq(3)
  end

  it "leaves the title empty when the entry has no value" do
    expect(described_class.new("---\ntitle:\n---\n# One").title).to be_nil
  end

  it "reads the front matter of a file that starts with a byte order mark" do
    expect(described_class.new("\uFEFF---\ntitle: Demo\n---\n# One").title).to eq("Demo")
  end

  it "keeps Note: inside a code block as code" do
    slide = described_class.new("```\nNote: code\n```\nNote: *spoken*").slides.first
    expect(slide[:content]).to include("Note: code")
    expect(slide[:notes]).to eq("<p><em>spoken</em></p>\n")
  end
end
