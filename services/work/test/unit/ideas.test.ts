import { describe, expect, it } from "vitest";
import { refusalText } from "../../src/refusals";
import {
  canDeleteIdeaComment,
  compareIdeas,
  IDEA_COLLAPSE_THRESHOLD,
  IDEA_DEFAULT_TEAM_SIZE,
  isIdeaCollapsed,
  normalizeIdeaSort,
  validateCommentBody,
  validateIdeaInput,
  validateVoteValue,
  WEEK_MS,
} from "../../src/store/ideas";

const baseInput = () => ({
  title: "Campus bus live tracker",
  problem: "Students wait 20 minutes at campus stops because shuttle locations are never shared.",
  skill_ids: ["typescript", "react", "typescript"],
  team_size: 4,
  link: "https://example.com/spec",
  image_path: "ideas/user-1/sketch.png",
});

describe("validateIdeaInput", () => {
  it("trims fields, deduplicates skills, and defaults team_size 0 to 4", () => {
    const out = validateIdeaInput({
      ...baseInput(),
      title: "  Campus bus tracker  ",
      problem: "  A real problem statement with enough detail to build.  ",
      team_size: 0,
      link: "   ",
      image_path: "",
    });
    expect(out).toEqual({
      title: "Campus bus tracker",
      problem: "A real problem statement with enough detail to build.",
      skill_ids: ["react", "typescript"],
      team_size: IDEA_DEFAULT_TEAM_SIZE,
      link: null,
      image_path: null,
    });
  });

  it("refuses out-of-bounds title, problem, team_size, skills, link, and image_path", () => {
    expect(() => validateIdeaInput({ ...baseInput(), title: "ab" })).toThrow();
    expect(() => validateIdeaInput({ ...baseInput(), title: "a".repeat(121) })).toThrow();
    expect(() => validateIdeaInput({ ...baseInput(), problem: "too short" })).toThrow();
    expect(() => validateIdeaInput({ ...baseInput(), problem: "x".repeat(2001) })).toThrow();
    expect(() => validateIdeaInput({ ...baseInput(), team_size: 1 })).toThrow();
    expect(() => validateIdeaInput({ ...baseInput(), team_size: 7 })).toThrow();
    expect(() => validateIdeaInput({ ...baseInput(), link: "http://insecure.example.com" })).toThrow();
    expect(() => validateIdeaInput({ ...baseInput(), link: `https://example.com/${"a".repeat(500)}` })).toThrow();
    expect(() => validateIdeaInput({ ...baseInput(), image_path: "p".repeat(201) })).toThrow();
    expect(() =>
      validateIdeaInput({
        ...baseInput(),
        skill_ids: ["s1", "s2", "s3", "s4", "s5", "s6", "s7", "s8", "s9", "s10", "s11"],
      }),
    ).toThrow();
  });
});

describe("validateCommentBody & validateVoteValue", () => {
  it("validates comment length 1..1000 after trimming", () => {
    expect(validateCommentBody("  Great idea!  ")).toBe("Great idea!");
    expect(() => validateCommentBody("   ")).toThrow();
    expect(() => validateCommentBody("a".repeat(1001))).toThrow();
  });

  it("accepts only -1, 0, or 1 for votes", () => {
    expect(validateVoteValue(-1)).toBe(-1);
    expect(validateVoteValue(0)).toBe(0);
    expect(validateVoteValue(1)).toBe(1);
    expect(() => validateVoteValue(2)).toThrow();
    expect(() => validateVoteValue(-2)).toThrow();
  });
});

describe("idea sorting", () => {
  const now = Date.UTC(2026, 11, 16, 12, 0, 0);
  const ideas = [
    { id: "old-high", score: 50, created_at: new Date(now - WEEK_MS - 3_600_000) },
    { id: "week-low", score: 2, created_at: new Date(now - 2 * 3_600_000) },
    { id: "week-high", score: 15, created_at: new Date(now - 24 * 3_600_000) },
    { id: "newest", score: 0, created_at: new Date(now - 60_000) },
  ];

  it("defaults empty sort to top_week and refuses unknown sorts", () => {
    expect(normalizeIdeaSort("")).toBe("top_week");
    expect(normalizeIdeaSort(undefined)).toBe("top_week");
    expect(normalizeIdeaSort("top_all")).toBe("top_all");
    expect(normalizeIdeaSort("new")).toBe("new");
    expect(() => normalizeIdeaSort("hot")).toThrow();
  });

  it("top_week ranks last-7-days ideas by score first, followed by older ideas", () => {
    const ordered = [...ideas].sort((a, b) => compareIdeas(a, b, "top_week", now)).map((i) => i.id);
    expect(ordered).toEqual(["week-high", "week-low", "newest", "old-high"]);
  });

  it("top_all ranks strictly by score desc, then created_at desc", () => {
    const ordered = [...ideas].sort((a, b) => compareIdeas(a, b, "top_all", now)).map((i) => i.id);
    expect(ordered).toEqual(["old-high", "week-high", "week-low", "newest"]);
  });

  it("new ranks strictly by created_at desc", () => {
    const ordered = [...ideas].sort((a, b) => compareIdeas(a, b, "new", now)).map((i) => i.id);
    expect(ordered).toEqual(["newest", "week-low", "week-high", "old-high"]);
  });
});

describe("collapse threshold and comment permissions", () => {
  it("collapses ideas at or below the threshold", () => {
    expect(isIdeaCollapsed(IDEA_COLLAPSE_THRESHOLD)).toBe(true);
    expect(isIdeaCollapsed(IDEA_COLLAPSE_THRESHOLD - 1)).toBe(true);
    expect(isIdeaCollapsed(IDEA_COLLAPSE_THRESHOLD + 1)).toBe(false);
    expect(isIdeaCollapsed(0)).toBe(false);
  });

  it("allows comment deletion by comment author or idea author only", () => {
    expect(canDeleteIdeaComment("u1", "u1", "u2")).toBe(true);
    expect(canDeleteIdeaComment("u2", "u1", "u2")).toBe(true);
    expect(canDeleteIdeaComment("u3", "u1", "u2")).toBe(false);
  });

  it("defines refusal text for all new project idea refusal keys", () => {
    for (const key of [
      "idea_not_found",
      "idea_author_only",
      "idea_weekly_limit",
      "students_only_ideas",
      "vote_own_idea",
      "reply_depth",
      "comment_rate_limited",
      "comment_delete_refused",
      "comment_not_found",
    ] as const) {
      expect(refusalText(key).length).toBeGreaterThan(0);
    }
  });
});
