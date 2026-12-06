/**
 * Lightweight @-mention autocomplete helpers for comments (UX-085).
 */

export interface MentionCandidate {
  username: string;
  name: string;
  avatarUrl: string | null;
  source: "thread" | "friend";
}

export interface ActiveMention {
  /** Index of the `@` character in the text. */
  start: number;
  /** End index (cursor position) of the partial mention. */
  end: number;
  /** Lowercased prefix typed after `@`. */
  query: string;
}

/** Finds an active `@prefix` right before `caret`, only when `@` starts the string or follows whitespace. */
export function findActiveMention(text: string, caret: number): ActiveMention | null {
  const safeCaret = Math.max(0, Math.min(caret, text.length));
  const before = text.slice(0, safeCaret);
  const match = before.match(/(?:^|\s)@([a-z0-9_]{0,30})$/i);
  if (!match) return null;
  const query = (match[1] ?? "").toLowerCase();
  const start = safeCaret - query.length - 1;
  return { start, end: safeCaret, query };
}

/** Deduplicates candidates by lowercased username (keeping first occurrence, e.g. thread participants first). */
export function mergeMentionCandidates(primary: MentionCandidate[], secondary: MentionCandidate[]): MentionCandidate[] {
  const seen = new Set<string>();
  const out: MentionCandidate[] = [];
  for (const item of [...primary, ...secondary]) {
    const key = item.username.trim().toLowerCase();
    if (!key || seen.has(key)) continue;
    seen.add(key);
    out.push({ ...item, username: key });
  }
  return out;
}

/** Filters mention candidates by username or full name prefix/substring, up to `limit`. */
export function filterMentionCandidates(candidates: MentionCandidate[], query: string, limit = 6): MentionCandidate[] {
  const q = query.trim().toLowerCase();
  if (!q) return candidates.slice(0, limit);
  const startsWith: MentionCandidate[] = [];
  const includes: MentionCandidate[] = [];
  for (const c of candidates) {
    const uname = c.username.toLowerCase();
    const name = c.name.toLowerCase();
    if (uname.startsWith(q) || name.startsWith(q)) {
      startsWith.push(c);
    } else if (uname.includes(q) || name.includes(q)) {
      includes.push(c);
    }
  }
  return [...startsWith, ...includes].slice(0, limit);
}

/** Replaces the active `@query` span with `@username ` and returns the new text & caret position. */
export function applyMention(text: string, active: ActiveMention, username: string): { text: string; caret: number } {
  const insertion = `@${username} `;
  const next = text.slice(0, active.start) + insertion + text.slice(active.end);
  return { text: next, caret: active.start + insertion.length };
}
