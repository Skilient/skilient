import { describe, expect, it } from "vitest";
import { isPreviewablePost, isPubliclyViewablePost, sanitizePublicCard, TEASER_LINE_MAX, teaserLine, type PublicPostVisibilityInput } from "../../src/domain/public-post";
import type { Card } from "../../src/store/cards";

const now = new Date("2026-12-06T12:00:00Z");

const base = (over: Partial<PublicPostVisibilityInput> = {}): PublicPostVisibilityInput => ({
  audience: "global",
  stage: "limited",
  removed_at: null,
  hidden_by_university_at: null,
  venture_id: null,
  venture_visibility: null,
  author_exists: true,
  author_deleted: false,
  author_status: "active",
  author_banned_until: null,
  ...over,
});

describe("isPubliclyViewablePost", () => {
  it("allows active, unmoderated global posts from active or graduate authors", () => {
    expect(isPubliclyViewablePost(base(), now)).toBe(true);
    expect(isPubliclyViewablePost(base({ stage: "full" }), now)).toBe(true);
    expect(isPubliclyViewablePost(base({ stage: "global_boost" }), now)).toBe(true);
    expect(isPubliclyViewablePost(base({ author_status: "graduate" }), now)).toBe(true);
    expect(isPubliclyViewablePost(base({ venture_id: "v1", venture_visibility: "public" }), now)).toBe(true);
    // An expired ban no longer blocks public preview.
    expect(isPubliclyViewablePost(base({ author_banned_until: new Date("2026-12-06T11:59:59Z") }), now)).toBe(true);
  });

  it("refuses university-only posts", () => {
    expect(isPubliclyViewablePost(base({ audience: "university" }), now)).toBe(false);
  });

  it("refuses removed, university-hidden, and moderation-held posts", () => {
    expect(isPubliclyViewablePost(base({ removed_at: new Date("2026-12-06T10:00:00Z") }), now)).toBe(false);
    expect(isPubliclyViewablePost(base({ hidden_by_university_at: new Date("2026-12-06T10:00:00Z") }), now)).toBe(false);
    expect(isPubliclyViewablePost(base({ stage: "held" }), now)).toBe(false);
  });

  it("refuses posts attached to non-public or missing ventures", () => {
    expect(isPubliclyViewablePost(base({ venture_id: "v1", venture_visibility: "university" }), now)).toBe(false);
    expect(isPubliclyViewablePost(base({ venture_id: "v1", venture_visibility: "unlisted" }), now)).toBe(false);
    expect(isPubliclyViewablePost(base({ venture_id: "v1", venture_visibility: null }), now)).toBe(false);
  });

  it("refuses posts from deleted, deleting, missing, or actively banned authors", () => {
    expect(isPubliclyViewablePost(base({ author_deleted: true }), now)).toBe(false);
    expect(isPubliclyViewablePost(base({ author_exists: false }), now)).toBe(false);
    expect(isPubliclyViewablePost(base({ author_status: "deleting" }), now)).toBe(false);
    expect(isPubliclyViewablePost(base({ author_banned_until: new Date("2026-12-07T00:00:00Z") }), now)).toBe(false);
  });
});

describe("isPreviewablePost (the teaser for university-only posts)", () => {
  it("previews university-only posts that pass every other rule", () => {
    expect(isPreviewablePost(base({ audience: "university" }), now)).toBe(true);
    expect(isPubliclyViewablePost(base({ audience: "university" }), now)).toBe(false);
  });

  it("applies the moderation, venture and author rules to teasers too", () => {
    for (const over of [
      { stage: "held" },
      { removed_at: new Date("2026-12-06T10:00:00Z") },
      { hidden_by_university_at: new Date("2026-12-06T10:00:00Z") },
      { venture_id: "v1", venture_visibility: "university" },
      { author_deleted: true },
      { author_status: "deleting" },
      { author_banned_until: new Date("2026-12-07T00:00:00Z") },
    ] as Partial<PublicPostVisibilityInput>[])
      expect(isPreviewablePost(base({ audience: "university", ...over }), now)).toBe(false);
    expect(isPreviewablePost(base({ audience: "friends" }), now)).toBe(false);
  });
});

describe("teaserLine", () => {
  it("keeps only the first non-empty line", () => {
    expect(teaserLine("\n  Hackathon this Friday  \nSecond line with details")).toBe("Hackathon this Friday");
    expect(teaserLine("")).toBe("");
  });

  it("cuts a long line at a word boundary with an ellipsis", () => {
    const long = "word ".repeat(60).trim();
    const t = teaserLine(long);
    expect(t.length).toBeLessThanOrEqual(TEASER_LINE_MAX);
    expect(t.endsWith("word…")).toBe(true);
    const noSpaces = "x".repeat(300);
    expect(teaserLine(noSpaces)).toBe(`${"x".repeat(TEASER_LINE_MAX - 1)}…`);
  });
});

describe("sanitizePublicCard", () => {
  const sampleCard = (over: Partial<Card> = {}): Card => ({
    id: "p1",
    type: "shipped",
    audience: "global",
    body: "Shipped our compiler.",
    created_at: now,
    edited_at: null,
    pinned_until: null,
    stage: "full",
    author_id: "u1",
    author_visible: true,
    author_username: "aisha",
    author_name: "Aisha Khan",
    author_avatar_path: "u1/avatar.webp",
    is_mine: true,
    can_edit: true,
    media: [],
    event: { starts_at: now.toISOString(), place: "Main Hall", url: null, going: 12, interested: 4, mine: "going" },
    poll: {
      closes_at: "2026-12-10T00:00:00Z",
      closed: false,
      my_vote: 1,
      total: 10,
      options: [
        { position: 1, label: "Yes", votes: 7 },
        { position: 2, label: "No", votes: 3 },
      ],
    },
    venture_id: "v1",
    venture: {
      id: "v1",
      title: "Compiler",
      type: "project",
      status: "completed",
      is_member: true,
      my_application: "accepted",
      team: [{ name: "Aisha Khan", username: "aisha" }],
    },
    comment_count: 3,
    link: null,
    author_muted: true,
    society_id: null,
    society: null,
    ...over,
  });

  it("strips private author identifiers, viewer state, open poll votes, and team usernames", () => {
    const out = sanitizePublicCard(sampleCard());
    expect(out.author_id).toBe("");
    expect(out.author_username).toBe("");
    expect(out.author_name).toBe("Aisha Khan");
    expect(out.author_avatar_path).toBe("u1/avatar.webp");
    expect(out.is_mine).toBe(false);
    expect(out.can_edit).toBe(false);
    expect(out.author_muted).toBe(false);
    expect(out.event?.mine).toBeNull();
    expect(out.poll?.my_vote).toBeNull();
    expect(out.poll?.options.map((o) => o.votes)).toEqual([null, null]);
    expect(out.venture).toMatchObject({
      is_member: false,
      my_application: null,
      team: [{ name: "Aisha Khan", username: null }],
    });
  });

  it("hides avatar when author profile is not globally visible and keeps closed poll vote counts", () => {
    const out = sanitizePublicCard(
      sampleCard({
        author_visible: false,
        poll: {
          closes_at: "2026-12-01T00:00:00Z",
          closed: true,
          my_vote: 2,
          total: 10,
          options: [
            { position: 1, label: "Yes", votes: 7 },
            { position: 2, label: "No", votes: 3 },
          ],
        },
      }),
    );
    expect(out.author_avatar_path).toBe("");
    expect(out.poll?.options.map((o) => o.votes)).toEqual([7, 3]);
  });
});
