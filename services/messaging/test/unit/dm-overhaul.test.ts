import { describe, expect, it } from "vitest";
import { isSingleEmoji } from "../../src/domain/text";

describe("Part 5 — any single emoji reactions (Ahmed Q32)", () => {
  it("accepts standard and compound single-grapheme emojis", () => {
    for (const emoji of ["👍", "❤️", "🔥", "🚀", "😭", "🫡", "🇵🇰", "👍🏽", "👩‍💻"]) {
      expect(isSingleEmoji(emoji), `expected ${emoji} to be valid`).toBe(true);
    }
  });

  it("rejects empty strings, ASCII text, whitespace, and multiple emojis", () => {
    for (const bad of ["", " ", "a", "hello", "123", "🔥🚀", "👍 ❤️", "🔥 "]) {
      expect(isSingleEmoji(bad), `expected ${JSON.stringify(bad)} to be rejected`).toBe(false);
    }
  });
});
