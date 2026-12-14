import type { Card } from "../store/cards";

/**
 * Inputs for deciding whether a post may be shown on a signed-out share preview (/post/[id]).
 * Mirrors `canPreviewPublicPost` in `src/store/db.ts` (plus the audience); fails closed for every
 * moderated, hidden, venture-private, or banned/deleted-author post.
 */
export interface PublicPostVisibilityInput {
  audience: string;
  stage: string;
  removed_at: Date | null;
  hidden_by_university_at: Date | null;
  venture_id: string | null;
  venture_visibility: string | null;
  author_exists: boolean;
  author_deleted: boolean;
  author_status: string | null;
  author_banned_until: Date | null;
}

/**
 * A global post that passes `isPreviewablePost` is shown in full to a signed-out visitor; a university-only post that
 * passes it is shown as a teaser (decisions 2026-12-14, scope 10).
 */
export function isPubliclyViewablePost(p: PublicPostVisibilityInput, now: Date = new Date()): boolean {
  return p.audience === "global" && isPreviewablePost(p, now);
}

/** Every public-preview rule but the audience. Mirrors `canPreviewPublicPost` in `src/store/db.ts`. */
export function isPreviewablePost(p: PublicPostVisibilityInput, now: Date = new Date()): boolean {
  if (p.audience !== "global" && p.audience !== "university") return false;
  if (p.removed_at !== null) return false;
  if (p.hidden_by_university_at !== null) return false;
  if (p.stage === "held") return false;
  if (!p.author_exists || p.author_deleted) return false;
  if (p.author_status === "deleting") return false;
  if (p.author_banned_until !== null && p.author_banned_until.getTime() > now.getTime()) return false;
  if (p.venture_id !== null && p.venture_visibility !== "public") return false;
  return true;
}

/**
 * Strips viewer-only and private profile fields from a Card before returning it to a signed-out visitor.
 * - Keeps the author's display name and (only when `author_visible` is true, i.e. global profile) avatar.
 * - Blanks `author_id` and `author_username` (there are no public profile pages).
 * - Strips usernames from Shipped venture team lists so no private profile paths leak.
 * - Forces `is_mine`, `can_edit`, `author_muted` to false and clears viewer-specific poll/event state.
 */
export function sanitizePublicCard(c: Card): Card {
  let venture = c.venture;
  if (venture && typeof venture === "object") {
    const v = venture as Record<string, unknown>;
    const team = Array.isArray(v["team"])
      ? (v["team"] as { name?: unknown; username?: unknown }[]).map((m) => ({
          name: typeof m.name === "string" ? m.name : "",
          username: null,
        }))
      : v["team"];
    venture = {
      ...v,
      is_member: false,
      my_application: null,
      team,
    };
  }
  return {
    ...c,
    author_id: "",
    author_username: "",
    author_avatar_path: c.author_visible ? c.author_avatar_path : "",
    is_mine: false,
    can_edit: false,
    author_muted: false,
    event: c.event ? { ...c.event, mine: null } : null,
    poll: c.poll
      ? {
          ...c.poll,
          my_vote: null,
          options: c.poll.options.map((o) => ({ ...o, votes: c.poll!.closed ? o.votes : null })),
        }
      : null,
    venture,
  };
}

export const TEASER_LINE_MAX = 140;

/** A teaser's text: the body's first non-empty line, cut at a word boundary to at most 140 characters. */
export function teaserLine(body: string): string {
  const line = body.split(/\r?\n/).map((l) => l.trim()).find((l) => l.length > 0) ?? "";
  if (line.length <= TEASER_LINE_MAX) return line;
  const cut = line.slice(0, TEASER_LINE_MAX - 1);
  const space = cut.lastIndexOf(" ");
  return `${(space > TEASER_LINE_MAX / 2 ? cut.slice(0, space) : cut).trimEnd()}…`;
}
