# frozen_string_literal: true

require "spec_helper"

RSpec.describe Trysac::MdToSlides::Text do
  describe ".split_slides property: fence state is respected" do
    def generate_markdown(rng)
      lines = []
      fence = nil
      20.times do
        fence, line = next_token(rng, fence)
        lines << line
      end
      lines << (fence * 3) if fence
      lines.join("\n")
    end

    def next_token(rng, fence)
      if fence.nil? && rng.rand < 0.1
        marker = rng.rand < 0.5 ? "`" : "~"
        [marker, "#{marker * 3} lang"]
      elsif fence && rng.rand < 0.3
        [nil, fence * 3]
      else
        [fence, rng.rand < 0.2 ? "---" : "line #{rng.rand(100)}"]
      end
    end

    def count_outside_separators(lines)
      separators = 0
      fence = nil
      lines.each do |line|
        fence, delta = separator_step(line, fence)
        separators += delta
      end
      separators
    end

    def separator_step(line, fence)
      return [nil, 0] if fence && line.start_with?(fence * 3)
      return [fence, 0] if fence

      match = line.match(/^\s{0,3}(`{3,}|~{3,})/)
      return [match[1][0], 0] if match

      [nil, line.match?(/^\s*---\s*$/) ? 1 : 0]
    end

    it "never splits inside an open fence regardless of content" do
      rng = Random.new(12_345)
      100.times do
        markdown = generate_markdown(rng)
        result = described_class.split_slides(markdown)
        expect(result.size).to eq(count_outside_separators(markdown.lines) + 1)
      end
    end
  end
end
