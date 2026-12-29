/** people's pure rules (src/domain): the parts the goldens reach only through the database, and the branches they don't. */
import { describe, expect, it } from "vitest";
import { finalYearOf, graduatedYear, karachiDate } from "../../src/domain/graduation";
import { nextStep, readyToComplete } from "../../src/domain/onboarding";
import { canViewProfile, DEFAULT_DM_POLICY, departmentKey, DM_POLICIES, normaliseUsername, parseChatPrefs, validDmPolicy, validUsername } from "../../src/domain/profile";
import { containsPattern, prefixQuery } from "../../src/domain/search";
import { gettingStarted, navBadges, nextBestAction, todoCounts, type ShellInputs } from "../../src/domain/shell";

const base: ShellInputs = { friendRequests: 0, newFriendRequests: 0, counts: {}, milestones: new Set(), facts: {}, profileFinished: false };

describe("profile rules", () => {
  it("usernames: trimmed of spaces, lower-cased, 3-30 of a-z 0-9 _, not reserved", () => {
    expect(normaliseUsername("  PG_Ali ")).toBe("pg_ali");
    expect(normaliseUsername(null)).toBeNull();
    expect([validUsername("pg_ali"), validUsername("ab"), validUsername("admin"), validUsername("has-dash"), validUsername(null)]).toEqual([true, false, false, false, false]);
  });

  it("visibility: self, then blocks, then global, same university or friends", () => {
    const t = { userId: "t", visibility: "university" as const, universityId: "u1" };
    const rel = { viewerUniversityId: "u1", friends: false, blocked: false };
    expect(canViewProfile("t", t, { ...rel, blocked: true })).toBe(true);
    expect(canViewProfile("v", t, rel)).toBe(true);
    expect(canViewProfile("v", t, { ...rel, blocked: true })).toBe(false);
    expect(canViewProfile("v", t, { ...rel, viewerUniversityId: "u2" })).toBe(false);
    expect(canViewProfile("v", { ...t, visibility: "friends" }, { ...rel, friends: true })).toBe(true);
    expect(canViewProfile("v", { ...t, visibility: "global" }, { ...rel, viewerUniversityId: null })).toBe(true);
    expect(canViewProfile(null, { ...t, visibility: "global" }, rel)).toBe(true);
    expect(canViewProfile(null, t, rel)).toBe(false);
    expect(departmentKey("  CS ")).toBe("cs");
  });

  it("chat preferences: dm_policy defaults to university, accepts everyone/university/friends or empty, rejects others", () => {
    expect(DEFAULT_DM_POLICY).toBe("university");
    expect(DM_POLICIES).toEqual(["everyone", "university", "friends"]);
    expect([validDmPolicy("everyone"), validDmPolicy("university"), validDmPolicy("friends")]).toEqual([true, true, true]);
    expect([validDmPolicy(""), validDmPolicy("nobody"), validDmPolicy("global"), validDmPolicy("UNIVERSITY")]).toEqual([false, false, false, false]);

    expect(parseChatPrefs({ dmPolicy: "", showActive: undefined, readReceipts: undefined })).toEqual({});
    expect(parseChatPrefs({ dmPolicy: "friends" })).toEqual({ dm_policy: "friends" });
    expect(parseChatPrefs({ dmPolicy: "", showActive: false, readReceipts: true })).toEqual({ show_active: false, chat_read_receipts: true });
    expect(parseChatPrefs({ dmPolicy: "everyone", showActive: true, readReceipts: false })).toEqual({
      dm_policy: "everyone",
      show_active: true,
      chat_read_receipts: false,
    });
    expect(parseChatPrefs({ dmPolicy: "invalid" })).toBeNull();
  });
});

describe("search helpers", () => {
  it("prefix query: up to 8 words of 2+ letters, quoted, as prefixes", () => {
    expect(prefixQuery("ali zyx")).toBe("'ali':* & 'zyx':*");
    expect(prefixQuery("a")).toBeNull();
    expect(prefixQuery("o'brien")).toBe("'brien':*");
    expect(prefixQuery("a1 b2 c3 d4 e5 f6 g7 h8 i9")?.split(" & ")).toHaveLength(8);
  });
  it("contains pattern escapes \\ % _", () => {
    expect(containsPattern(" %_\\ ")).toBe("%\\%\\_\\\\%");
  });
});

describe("onboarding and graduation", () => {
  it("the saved step only moves forward and stops at 6", () => {
    expect([nextStep(1, 1), nextStep(4, 1), nextStep(6, 5), nextStep(2, 9)]).toEqual([2, 4, 6, 6]);
    expect(readyToComplete({ username: "a", universityId: "u", department: "d", graduationYear: 2027 })).toBe(true);
    expect(readyToComplete({ username: null, universityId: "u", department: "d", graduationYear: 2027 })).toBe(false);
  });
  it("graduates on 1 September, Asia/Karachi", () => {
    expect(graduatedYear({ year: 2027, month: 8, day: 31 })).toBe(2026);
    expect(graduatedYear({ year: 2027, month: 9, day: 1 })).toBe(2027);
    expect(karachiDate(new Date("2027-08-31T19:30:00Z"))).toEqual({ year: 2027, month: 9, day: 1 });
    expect(finalYearOf(2028, new Date())).toBe(2028);
    expect(finalYearOf(null, new Date("2027-09-02T00:00:00Z"))).toBe(2028);
  });
});

describe("shell rules", () => {
  it("badges and to-dos add people's requests to the copied counts; openings stop at 99", () => {
    const i = { ...base, friendRequests: 2, newFriendRequests: 2, counts: { "ventures.applications": 1, "ventures.invites": 2, "todo.confirm": 3, "todo.endorse": 4, openings: 150 } };
    expect(navBadges(i)).toEqual({ chat: 0, notifications: 0, friends: 2, ventures: 3, openings: 99 });
    expect(todoCounts(i)).toEqual({ total: 12, requests: 2, applications: 1, invites: 2, confirm: 3, endorse: 4 });
  });
  it("requests already looked at leave the badges and stay in the to-dos", () => {
    const i = { ...base, friendRequests: 2, newFriendRequests: 0, counts: { "ventures.applications": 1, "ventures.invites": 2, "ventures.new": 0 } };
    expect(navBadges(i)).toMatchObject({ friends: 0, ventures: 0 });
    expect(todoCounts(i)).toMatchObject({ total: 5, requests: 2, applications: 1, invites: 2 });
  });
  it("the checklist uses copied milestones and the formula's points", () => {
    const g = gettingStarted({ ...base, profileFinished: true, milestones: new Set(["cv.built"] as const), facts: { "tier.points": { l2: 15, venture: 150, endorsement: 15 } } });
    expect([g.done, g.items.find((x) => x.key === "venture")?.points]).toEqual([2, 150]);
  });
  it("the next step: ranking's first need, then the to-dos", () => {
    expect(nextBestAction(base).key).toBe("join_venture");
    expect(nextBestAction({ ...base, milestones: new Set(["venture.member"] as const) }).key).toBe("log_contribution");
    expect(nextBestAction({ ...base, facts: { "tier.next": { next: "flare", needs: [{ key: "points", need: 100, have: 40.5 }] } } }).title).toBe("Earn 60 more points to reach Flare");
    expect(nextBestAction({ ...base, facts: { "tier.next": { next: "flare", needs: [{ key: "points", need: 100, have: 40.5 }] } } }).href).toBe("/settings/github");
    expect(nextBestAction({ ...base, milestones: new Set(["github.connected"] as const), facts: { "tier.next": { next: "flare", needs: [{ key: "points", need: 100, have: 40.5 }] } } }).href).toBe("/ventures");
    expect(nextBestAction({ ...base, facts: { "tier.next": { next: null, needs: [] } } }).key).toBe("top");
    expect(nextBestAction({ ...base, facts: { "tier.next": { next: null, needs: [] } } }).href).not.toBe("/me/score");
    expect(nextBestAction({ ...base, facts: { "tier.next": { next: "spark", needs: [] } } }).key).toBe("waiting");
    expect(nextBestAction({ ...base, friendRequests: 1, facts: { "tier.next": { next: "spark", needs: [{ key: "other", need: 1, have: 0 }] } } }).title).toBe("You have 1 thing waiting");
    expect(nextBestAction({ ...base, facts: { "tier.next": { next: "spark", needs: [{ key: "other", need: 1, have: 0 }] } } }).href).not.toBe("/me/score");
  });
});
