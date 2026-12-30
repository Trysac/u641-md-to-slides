# frozen_string_literal: true

require "spec_helper"
require "tmpdir"
require "fileutils"

RSpec.describe Trysac::MdToSlides::Text do
  describe ".split_slides" do
    it "splits on --- lines" do
      markdown = "A\n---\nB\n---\nC"
      expect(described_class.split_slides(markdown)).to eq(%w[A B C])
    end

    it "ignores --- inside fenced code blocks with backticks" do
      markdown = "A\n```\n---\n```\nB"
      expect(described_class.split_slides(markdown)).to eq(["A\n```\n---\n```\nB"])
    end

    it "ignores --- inside fenced code blocks with tildes" do
      markdown = "A\n~~~\n---\n~~~\nB"
      expect(described_class.split_slides(markdown)).to eq(["A\n~~~\n---\n~~~\nB"])
    end

    it "handles empty input" do
      expect(described_class.split_slides("")).to eq([])
    end

    it "handles slide separator at start/end" do
      markdown = "---\nA\n---\n"
      expect(described_class.split_slides(markdown)).to eq(["", "A", ""])
    end
  end

  describe ".image_to_data_uri" do
    let(:dir) { Dir.mktmpdir }

    after { FileUtils.remove_entry(dir) }

    it "embeds existing file as base64 data URI" do
      File.write(File.join(dir, "test.png"), "\x89PNG")
      uri = described_class.image_to_data_uri("test.png", source_dir: dir, max_image_size: 100_000)
      expect(uri).to start_with("data:image/png;base64,")
    end

    it "raises MissingAsset for non-existent file" do
      expect do
        described_class.image_to_data_uri("missing.png", source_dir: dir, max_image_size: 100_000)
      end.to raise_error(Trysac::MdToSlides::MissingAsset)
    end

    context "with a file outside source dir" do
      let(:outside_dir) { Dir.mktmpdir }

      before { File.write(File.join(outside_dir, "secret.png"), "secret") }

      after { FileUtils.remove_entry(outside_dir) }

      it "raises MissingAsset for file outside source dir" do
        expect do
          described_class.image_to_data_uri("../secret.png", source_dir: dir, max_image_size: 100_000)
        end.to raise_error(Trysac::MdToSlides::MissingAsset)
      end
    end

    it "finds a file whose address is percent-encoded" do
      File.write(File.join(dir, "my pic.gif"), "GIF")
      uri = described_class.image_to_data_uri("my%20pic.gif", source_dir: dir, max_image_size: 100)
      expect(uri).to eq("data:image/gif;base64,R0lG")
    end

    it "raises MissingAsset for a directory" do
      expect do
        described_class.image_to_data_uri(".", source_dir: dir, max_image_size: 100)
      end.to raise_error(Trysac::MdToSlides::MissingAsset)
    end

    it "raises MissingAsset when image too large" do
      File.write(File.join(dir, "large.png"), "x" * 101)
      expect do
        described_class.image_to_data_uri("large.png", source_dir: dir, max_image_size: 100)
      end.to raise_error(Trysac::MdToSlides::MissingAsset)
    end
  end
end
