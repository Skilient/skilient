/** Quick reaction bar (shown first) plus extended emoji palette; any single emoji is accepted (part 5, Ahmed Q32). */
export const REACTIONS = ["👍", "❤️", "😂", "🎉", "😮", "🙏"] as const;
export const EXTENDED_REACTIONS = [
  "👍", "❤️", "😂", "🎉", "😮", "🙏",
  "🔥", "🚀", "👏", "💯", "🙌", "🤩",
  "😭", "🤔", "👀", "🫡", "🤝", "⚡",
  "✅", "💡", "🎯", "🇵🇰", "💪", "✨",
] as const;

export function isSingleEmoji(raw: string): boolean {
  if (!raw || raw.length > 16 || /\s/.test(raw)) return false;
  if (typeof Intl !== "undefined" && "Segmenter" in Intl) {
    const seg = new Intl.Segmenter("en", { granularity: "grapheme" });
    if ([...seg.segment(raw)].length !== 1) return false;
  }
  return /\p{Extended_Pictographic}|\p{Regional_Indicator}{2}/u.test(raw);
}
