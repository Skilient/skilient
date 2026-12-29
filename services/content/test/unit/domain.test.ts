/**
 * Content's pure rules: settings, the feed's quality, score, stages, two-step pool and ordering, the survey's
 * dimension choice and weights, the post link, and the SSRF guard every preview fetch passes.
 */
import { describe, expect, it } from "vitest";
import { resolveConfig } from "../../src/domain/config";
import { computeStage, inSeedAudience, orderFeed, parseCursor, quality, rankFeed, score, scorePool, selectFeedCandidates, type FeedPost, type Reader } from "../../src/domain/feed";
import { validatePostBody } from "../../src/domain/posts";
import { checkUrl, isPrivateAddress, PreviewRefused } from "../../src/domain/links/ssrf";
import { extractLink, urlHash } from "../../src/domain/links/url";
import { chooseDimension, responseWeight } from "../../src/domain/survey";

const c = resolveConfig({});
const now = new Date("2026-11-26T12:00:00Z");
const hoursAgo = (h: number) => new Date(now.getTime() - h * 3_600_000);
const post = (o: Partial<FeedPost> = {}): FeedPost => ({
  id: "p",
  author_id: "a",
  university_id: "u",
  audience: "university",
  type: "general",
  venture_id: null,
  society_id: null,
  stage: "limited",
  created_at: hoursAgo(5),
  author: { university_id: "u", department_hash: "d", graduation_year: 2027 },
  author_skills: [],
  quality_pos: 0,
  quality_total: 0,
  credible_ticks: 0,
  credible_crosses: 0,
  commenters: [],
  answers: 0,
  positives: 0,
  talk_commenters: 0,
  ...o,
});
const reader = (o: Partial<Reader> = {}): Reader => ({
  id: "r",
  university_id: "u",
  department_hash: "x",
  graduation_year: 2028,
  friends: new Set(),
  follows: new Set(),
  skills: new Set(),
  seen: new Set(),
  ...o,
});

describe("settings", () => {
  it("merge a stored value over the launch defaults and ignore one its schema refuses", () => {
    const r = resolveConfig({ "feed.window": { feed_size: 50, candidates: 300 }, "survey.public_min": "three" });
    expect(r["feed.window"]).toEqual({ ...c["feed.window"], feed_size: 50 });
    expect(r["survey.public_min"]).toBe(3);
  });
});

describe("feed", () => {
  it("quality is the platform mean with no answers and falls with Credible crosses", () => {
    expect(quality(post(), c)).toBeCloseTo(0.6);
    expect(quality(post({ credible_ticks: 5, credible_crosses: 5 }), c)).toBeCloseTo(0.6 * (1 - 0.8));
  });

  it("score: friends, programme and batch raise it; seen, age and demotion lower it; relevance is capped", () => {
    const full = (o: Partial<FeedPost> = {}) => post({ stage: "full", ...o });
    const base = score(full(), reader(), now, c);
    expect(score(full(), reader({ friends: new Set(["a"]) }), now, c)).toBeCloseTo(base * 1.4);
    expect(score(full(), reader({ department_hash: "d", graduation_year: 2027 }), now, c)).toBeCloseTo(base * 1.2 * 1.1);
    expect(score(full(), reader({ seen: new Set(["p"]) }), now, c)).toBeCloseTo(base * 0.3);
    expect(score(full({ created_at: hoursAgo(20) }), reader(), now, c)).toBeLessThan(base);
    expect(score(post({ stage: "demoted" }), reader(), now, c)).toBeCloseTo(score(post({ stage: "full" }), reader(), now, c) * 0.3);
    const all = reader({ friends: new Set(["a"]), department_hash: "d", graduation_year: 2027, skills: new Set(["s1", "s2", "s3"]) });
    expect(score(full({ author_skills: ["s1", "s2", "s3"] }), all, now, c) / base).toBeCloseTo(2.0);
  });

  it("a limited post scores less outside its seed audience", () => {
    const p = post({ audience: "global", author: { university_id: "other", department_hash: null, graduation_year: null } });
    expect(inSeedAudience(p, reader())).toBe(false);
    const inside = score(p, reader({ friends: new Set(["a"]) }), now, c) / 1.4;
    expect(score(p, reader(), now, c)).toBeCloseTo(inside * 0.4);
  });

  it("stages: held, demoted, boosted, full, seed, limited", () => {
    const s = (o: Partial<Parameters<typeof computeStage>[0]>) =>
      computeStage(
        {
          stage: "seed",
          type: "general",
          audience: "university",
          created_at: hoursAgo(5),
          reports: 0,
          views: 0,
          hides: 0,
          answers: 0,
          positives: 0,
          commenters: 0,
          commenter_universities: 0,
          credible_ticks: 0,
          credible_crosses: 0,
          nonfriend_commenters: 0,
          ...o,
        },
        now,
        c,
      );
    expect(s({ reports: 3, answers: 10, positives: 10 })).toBe("held");
    expect(s({ views: 10, hides: 3 })).toBe("demoted");
    expect(s({ audience: "global", answers: 10, positives: 6 })).toBe("global_boost");
    expect(s({ audience: "university", answers: 10, positives: 9 })).toBe("full");
    expect(s({ nonfriend_commenters: 3 })).toBe("full");
    // UX-103: new posts skip seed-stage gating and enter 'limited' immediately, even with 0 views.
    expect(s({ created_at: hoursAgo(1) })).toBe("limited");
    expect(s({ created_at: hoursAgo(0.05), views: 0 })).toBe("limited");
    expect(s({ created_at: hoursAgo(1), views: 30 })).toBe("limited");
  });

  it("UX-103: new posts (and legacy seed rows) are immediately visible to non-seed students at small universities", () => {
    const brandNew = post({
      id: "new-post",
      stage: "limited",
      created_at: hoursAgo(0.05),
      author: { university_id: "u", department_hash: "cs", graduation_year: 2027 },
    });
    const legacySeed = post({
      id: "legacy-seed",
      stage: "seed",
      created_at: hoursAgo(0.5),
      author: { university_id: "u", department_hash: "ee", graduation_year: 2026 },
    });
    const outsider = reader({ university_id: "u", department_hash: "bba", graduation_year: 2029 });
    expect(inSeedAudience(brandNew, outsider)).toBe(false);
    expect(inSeedAudience(legacySeed, outsider)).toBe(false);
    const candidates = selectFeedCandidates([brandNew, legacySeed], outsider, now, c);
    expect(candidates.map((x) => x.id).sort()).toEqual(["legacy-seed", "new-post"]);
    expect(orderFeed(candidates, [], c)).toHaveLength(2);
  });

  it("holds 150 posts: older ones fill a quiet week, below every recent post", () => {
    const recent = Array.from({ length: 20 }, (_, i) => post({ id: `new${i}`, author_id: `a${i}`, created_at: hoursAgo(1 + i) }));
    const old = Array.from({ length: 300 }, (_, i) => post({ id: `old${i}`, author_id: `b${i}`, created_at: hoursAgo(24 * (8 + i)) }));
    const feed = rankFeed([...recent, ...old], reader(), now, c);
    expect(feed).toHaveLength(150);
    expect(new Set(feed.slice(0, 20))).toEqual(new Set(recent.map((p) => p.id)));
    // Equal in everything but age, so the fill is the newest of the old.
    expect(new Set(feed.slice(20))).toEqual(new Set(old.slice(0, 130).map((p) => p.id)));
    // Fewer than 150 in all: every one of them.
    expect(rankFeed([...recent, ...old.slice(0, 40)], reader(), now, c)).toHaveLength(60);
    // Shipped posts stay recent for 14 days.
    expect(rankFeed([post({ id: "week", author_id: "x", created_at: hoursAgo(24 * 9) }), post({ id: "shipped", type: "shipped", author_id: "y", created_at: hoursAgo(24 * 10) })], reader(), now, c)).toEqual(["shipped", "week"]);
  });

  it("over 150, the lowest-scoring go first, then the oldest", () => {
    const busy = Array.from({ length: 200 }, (_, i) => post({ id: `p${i}`, author_id: `a${i}`, created_at: hoursAgo(5) }));
    const demoted = Array.from({ length: 30 }, (_, i) => post({ id: `low${i}`, author_id: `l${i}`, stage: "demoted", created_at: hoursAgo(5) }));
    const feed = rankFeed([...demoted, ...busy], reader(), now, c);
    expect(feed).toHaveLength(150);
    expect(feed.some((id) => id.startsWith("low"))).toBe(false);
    // Same score (no gravity), different age: the oldest are the ones dropped.
    const flat = resolveConfig({ "feed.score": { gravity: 0 } });
    const aged = Array.from({ length: 200 }, (_, i) => post({ id: `t${i}`, author_id: `a${i}`, created_at: hoursAgo(1 + i / 2) }));
    expect(new Set(rankFeed([...aged].reverse(), reader(), now, flat))).toEqual(new Set(aged.slice(0, 150).map((p) => p.id)));
  });

  it("the two-step pool keeps near posts and the newest and most-discussed halves", () => {
    const posts = Array.from({ length: 10 }, (_, i) => post({ id: `p${i}`, author_id: i === 9 ? "friend" : `a${i}`, created_at: hoursAgo(i), answers: i === 8 ? 50 : 0 }));
    const kept = scorePool(posts, reader({ friends: new Set(["friend"]) }), 4).map((p) => p.id);
    expect(kept.sort()).toEqual(["p0", "p1", "p8", "p9"]);
    expect(scorePool(posts, reader(), 100)).toHaveLength(10);
  });

  it("ordering avoids the same author twice in a row and puts exploration in every fifth slot", () => {
    const at = hoursAgo(1);
    const order = orderFeed(
      [
        { id: "a1", author_id: "a", score: 10, created_at: at },
        { id: "a2", author_id: "a", score: 9, created_at: at },
        { id: "b1", author_id: "b", score: 1, created_at: at },
        { id: "c1", author_id: "c", score: 0.5, created_at: at },
      ],
      ["x1"],
      c,
    );
    expect(order).toEqual(["a1", "b1", "a2", "c1", "x1"]);
  });

  it("cursors are session:offset", () => {
    expect(parseCursor("9b000000-0000-4000-8000-000000000001:20")).toEqual({ session: "9b000000-0000-4000-8000-000000000001", offset: 20 });
    expect(parseCursor("not-a-cursor")).toBeNull();
    expect(parseCursor("9b000000-0000-4000-8000-000000000001:abc")).toBeNull();
  });
});

describe("survey", () => {
  const dims = [
    { dimension: "informative", post_types: ["general"], tie_priority: 0, questions: [1] },
    { dimension: "interesting", post_types: ["general"], tie_priority: 0, questions: [3] },
    { dimension: "credible", post_types: ["general"], tie_priority: 2, questions: [7] },
    { dimension: "useful", post_types: ["general"], tie_priority: 0, questions: [] },
  ];
  it("asks the dimension furthest behind its share; safety signals win ties; no question, no dimension", () => {
    expect(chooseDimension("general", {}, dims, c, () => 0)?.dimension).toBe("credible");
    expect(chooseDimension("general", { informative: 1 }, dims, c, () => 0)?.dimension).toBe("credible");
    expect(chooseDimension("general", { credible: 5 }, dims, c, () => 0)?.dimension).toBe("informative");
    expect(chooseDimension("poll", {}, dims, c, () => 0)).toBeNull();
  });
  it("weighs friends, new accounts and straight-liners, rounded to 3 places", () => {
    expect(responseWeight({ friendOrTeammate: false, newAccount: false, prior: 0, variation: false }, c)).toBe(1);
    expect(responseWeight({ friendOrTeammate: true, newAccount: true, prior: 0, variation: false }, c)).toBe(0.25);
    expect(responseWeight({ friendOrTeammate: false, newAccount: false, prior: 20, variation: false }, c)).toBe(0.3);
    expect(responseWeight({ friendOrTeammate: false, newAccount: false, prior: 20, variation: true }, c)).toBe(1);
  });
});

describe("links", () => {
  it("the post's link is the first http(s) URL without trailing punctuation", () => {
    expect(extractLink("see https://example.test/a, and more")).toBe("https://example.test/a");
    expect(extractLink("(http://plain.example.test/path).")).toBe("http://plain.example.test/path");
    expect(extractLink("not http ftp://files.example.test/f")).toBeNull();
    expect(extractLink(`https://long.test/${"x".repeat(3000)}`)).toHaveLength(2000);
    expect(urlHash("https://example.test/a")).toMatch(/^[0-9a-f]{64}$/);
  });
  it("the SSRF guard refuses private addresses and non-https or odd URLs", () => {
    for (const ip of ["10.0.0.1", "127.0.0.1", "169.254.169.254", "192.168.1.1", "::1", "fd00::1"]) expect(isPrivateAddress(ip)).toBe(true);
    expect(isPrivateAddress("93.184.216.34")).toBe(false);
    expect(() => checkUrl("http://user:pw@example.test/")).toThrow(PreviewRefused);
  });
});

describe("post body and image-only rules", () => {
  it("allows empty body when at least one image is attached on image-capable post types", () => {
    expect(validatePostBody("", 1, "general")).toBeNull();
    expect(validatePostBody("", 4, "invite")).toBeNull();
    expect(validatePostBody("", 1, "event")).toBeNull();
    expect(validatePostBody("caption", 1, "general")).toBeNull();
  });

  it("refuses empty body without images and over-length bodies", () => {
    expect(validatePostBody("", 0, "general")).toBe("post_empty");
    expect(validatePostBody("", 0, "poll")).toBe("post_empty");
    expect(validatePostBody("", 0, "event")).toBe("post_empty");
    expect(validatePostBody("", 0, "announcement")).toBe("post_empty");
    expect(validatePostBody("x".repeat(2001), 0, "general")).toBe("post_length");
    expect(validatePostBody("x".repeat(2001), 2, "general")).toBe("post_length");
  });

  it("still refuses images on poll and announcement posts", () => {
    expect(validatePostBody("Question?", 1, "poll")).toBe("images_wrong_type");
    expect(validatePostBody("", 1, "poll")).toBe("images_wrong_type");
    expect(validatePostBody("Notice", 1, "announcement")).toBe("images_wrong_type");
  });
});
