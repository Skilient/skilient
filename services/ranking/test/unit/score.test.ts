/**
 * The pure parts of the score (domain/): numeric rounding as Postgres gave it, complexity, the exam-day count,
 * academic years, the tier rules and the 14-day drop rule, and the next tier's requirements. The whole formula is
 * held by the reference run (test/golden/reference.golden.test.ts) and the golden replays.
 */
import { describe, expect, it } from "vitest";
import { addDays, daysBetween, isoDow, pktDate, pktWeek, round, round2 } from "../../src/domain/numbers";
import { academicYear, complexity, examDays, scoreRecord, type Facts, type Formula } from "../../src/domain/score";
import { nextTierRequirements, nextTierState, tierMet } from "../../src/domain/tiers";
import FORMULA_V2 from "./formula-v2.json";
import FORMULA_V3 from "./formula-v3.json";

const f = FORMULA_V2 as unknown as Formula;
const f3 = FORMULA_V3 as unknown as Formula;

describe("numbers", () => {
  it("rounds half away from zero without binary noise", () => {
    expect(round2(118.125)).toBe(118.13);
    expect(round2(((150 * 1.05) * 1.5) / 2)).toBe(118.13);
    expect(round2(150 * 1.075 * 1.3)).toBe(209.63);
    expect(round2(39.375)).toBe(39.38);
    expect(round2(-0.005)).toBe(-0.01);
    expect(round(0.2857142857142857 * 100, 1)).toBe(28.6);
  });

  it("reads PKT dates and ISO weeks", () => {
    const t = new Date("2026-12-08T20:00:00Z"); // 9 December, 01:00 PKT
    expect(pktDate(t)).toBe("2026-12-09");
    expect(pktWeek(t)).toBe("2026-12-07");
    expect(daysBetween("2026-12-01", "2026-12-09")).toBe(8);
    expect(addDays("2026-12-31", 1)).toBe("2027-01-01");
    expect(isoDow("2026-12-13")).toBe(7);
  });
});

describe("the formula's pieces", () => {
  it("complexity: V1 1.05 and V2 1.075 (docs/ranking-reference.md)", () => {
    expect(complexity(4, 16, 4, 1, f)).toBeCloseTo(1.05, 10);
    expect(complexity(2, 4, 8, 4, f)).toBeCloseTo(1.075, 10);
    expect(complexity(9, 99, 99, 99, f)).toBeCloseTo(1.3, 10);
  });

  it("exam days after the last activity, up to today, each day once", () => {
    const periods = [
      { starts_on: "2026-10-15", ends_on: "2026-11-13" },
      { starts_on: "2026-11-10", ends_on: "2026-11-20" },
    ];
    expect(examDays(periods.slice(0, 1), "2026-09-30", "2026-12-09")).toBe(30);
    expect(examDays(periods, "2026-09-30", "2026-12-09")).toBe(37);
    expect(examDays(periods, "2026-11-13", "2026-11-15")).toBe(2);
    expect(examDays([], "2026-09-30", "2026-12-09")).toBe(0);
  });

  it("academic years run September to August", () => {
    expect(academicYear("2026-06-30")).toBe(2025);
    expect(academicYear("2026-09-01")).toBe(2026);
  });
});

describe("tiers", () => {
  const facts = { peer_verified_entries: 4, active_ventures: 2, counting_endorsements: 3, completed_ventures: 1, max_level: 3, teacher_endorsement: false, hire: false };
  it("tier_met: each tier needs its own milestone and every one below it", () => {
    expect(tierMet(false, 999, 1, facts, f)).toBeNull();
    expect(tierMet(true, 99, 1, facts, f)).toBe("raw");
    expect(tierMet(true, 200, 1, facts, f)).toBe("spark");
    expect(tierMet(true, 300, 1, { ...facts, active_ventures: 1 }, f)).toBe("spark");
    expect(tierMet(true, 600, 1, facts, f)).toBe("shine");
    expect(tierMet(true, 1200, 0.95, facts, f)).toBe("radiant");
    expect(tierMet(true, 1200, 0.85, facts, f)).toBe("shine");
    expect(tierMet(true, 2500, 0.95, facts, f)).toBe("radiant");
    expect(tierMet(true, 1999, 0.99, facts, f)).toBe("radiant");
    expect(tierMet(true, 2500, 0.99, facts, f)).toBe("luminary");
    expect(tierMet(true, 2500, 0.99, { ...facts, teacher_endorsement: true }, f)).toBe("luminary");
  });

  it("rises at once, drops only after 14 days below, to the tier still met", () => {
    expect(nextTierState({ tier: "spark", below_since: null }, "flare", "2026-12-09", 14, daysBetween)).toEqual({ tier: "flare", below_since: null });
    expect(nextTierState({ tier: "flare", below_since: null }, "spark", "2026-12-09", 14, daysBetween)).toEqual({ tier: "flare", below_since: "2026-12-09" });
    expect(nextTierState({ tier: "flare", below_since: "2026-12-09" }, "spark", "2026-12-22", 14, daysBetween)).toEqual({ tier: "flare", below_since: "2026-12-09" });
    expect(nextTierState({ tier: "flare", below_since: "2026-12-09" }, "spark", "2026-12-23", 14, daysBetween)).toEqual({ tier: "spark", below_since: null });
    expect(nextTierState({ tier: "flare", below_since: "2026-12-09" }, null, "2026-12-10", 14, daysBetween)).toEqual({ tier: null, below_since: null });
  });

  it("next_tier_requirements: unscored, the top, and the milestones up to the next tier", () => {
    expect(nextTierRequirements(null, f)).toEqual({ current: null, next: "raw", needs: [{ key: "peer_verified_entries", have: 0, need: 1 }] });
    expect(nextTierRequirements({ ranked: true, tier: "luminary", total: 3000, percentile: 1, facts }, f)).toEqual({ current: "luminary", next: null, needs: [] });
    expect(nextTierRequirements({ ranked: true, tier: "shine", total: 514, percentile: 0.714285714285714, facts: { ...facts, active_ventures: 1, counting_endorsements: 2 } }, f)).toEqual({
      current: "shine",
      next: "radiant",
      needs: [
        { key: "points", have: 514, need: 1000 },
        { key: "active_ventures", have: 1, need: 2 },
        { key: "counting_endorsements", have: 2, need: 3 },
        { key: "top_share", have: 28.6, need: 10 },
      ],
    });
    expect(nextTierRequirements({ ranked: true, tier: "radiant", total: 1500, percentile: 0.95, facts }, f3)).toEqual({
      current: "radiant",
      next: "luminary",
      needs: [
        { key: "points", have: 1500, need: 2000 },
        { key: "top_share", have: 5, need: 2 },
      ],
    });
    expect(nextTierRequirements({ ranked: true, tier: "radiant", total: 2100, percentile: 0.99, facts }, f3)).toEqual({
      current: "radiant",
      next: "luminary",
      needs: [],
    });
  });
});

describe("formula v3 record scoring", () => {
  const AS_OF = new Date("2026-12-16T07:00:00.000Z");
  const VERIFIED_OLD = new Date("2026-01-01T07:00:00.000Z");
  const SIGNED = new Date("2026-11-15T07:00:00.000Z");
  const HOST_A = "00000000-0000-4000-8000-0000000000a1";
  const HOST_B = "00000000-0000-4000-8000-0000000000b1";
  const HOST_C = "00000000-0000-4000-8000-0000000000c1";
  const EVENT = (n: number) => `00000000-0000-4000-8000-00000000e0${String(n).padStart(2, "0")}`;
  const ENTRY = (n: number) => `00000000-0000-4000-8000-00000000d0${String(n).padStart(2, "0")}`;

  const factsWithRecord = (record: Facts["record"]): Facts => ({
    userId: "00000000-0000-4000-8000-000000000001",
    universityId: null,
    completions: [],
    prs: [],
    skills: [],
    endorsements: [],
    credentials: [],
    record,
    posts: [],
    originals: [],
    entries: [],
    confirmations: [],
    answered: [],
    adjustments: [],
    examPeriods: [],
    verifiedEntries: [],
    teacherWeight: 1.5,
  });

  const rec = (
    id: string,
    kind: string,
    overrides: Partial<Facts["record"][number]> = {},
  ): Facts["record"][number] => ({
    id,
    kind,
    issuer_id: HOST_A,
    source_id: null,
    occurred_on: "2026-11-15",
    evidence: {},
    verified_at: VERIFIED_OLD,
    signed_at: SIGNED,
    ...overrides,
  });

  it("awards 5 points each for attended and completed from verified hosts", () => {
    const out = scoreRecord(
      factsWithRecord([
        rec(ENTRY(1), "attended", { source_id: EVENT(1) }),
        rec(ENTRY(2), "completed", { source_id: EVENT(2) }),
      ]),
      f3,
      AS_OF,
    );
    expect(out["points"]).toBe(10);
    expect(out["items"]).toEqual([
      { id: ENTRY(1), kind: "attended", society_id: HOST_A, year: 2026, points: 5 },
      { id: ENTRY(2), kind: "completed", society_id: HOST_A, year: 2026, points: 5 },
    ]);
  });

  it("deduplicates attended and completed sharing a source_id to 5 points total, preferring completed", () => {
    const aFirst = scoreRecord(
      factsWithRecord([
        rec(ENTRY(1), "attended", { source_id: EVENT(1), occurred_on: "2026-11-15" }),
        rec(ENTRY(2), "completed", { source_id: EVENT(1), occurred_on: "2026-11-14" }),
      ]),
      f3,
      AS_OF,
    );
    const cFirst = scoreRecord(
      factsWithRecord([
        rec(ENTRY(2), "completed", { source_id: EVENT(1), occurred_on: "2026-11-14" }),
        rec(ENTRY(1), "attended", { source_id: EVENT(1), occurred_on: "2026-11-15" }),
      ]),
      f3,
      AS_OF,
    );
    expect(aFirst["points"]).toBe(5);
    expect(aFirst["items"]).toEqual([{ id: ENTRY(2), kind: "completed", society_id: HOST_A, year: 2026, points: 5 }]);
    expect(cFirst).toEqual(aFirst);

    // Deterministic tie-break when two entries of the same kind share a source_id: later occurred_on, then smaller id.
    const tiedDate = scoreRecord(
      factsWithRecord([
        rec(ENTRY(4), "attended", { source_id: EVENT(2), occurred_on: "2026-11-15" }),
        rec(ENTRY(3), "attended", { source_id: EVENT(2), occurred_on: "2026-11-16" }),
      ]),
      f3,
      AS_OF,
    );
    expect(tiedDate["items"]).toEqual([{ id: ENTRY(3), kind: "attended", society_id: HOST_A, year: 2026, points: 5 }]);

    const tiedId = scoreRecord(
      factsWithRecord([
        rec(ENTRY(6), "attended", { source_id: EVENT(3), occurred_on: "2026-11-15" }),
        rec(ENTRY(5), "attended", { source_id: EVENT(3), occurred_on: "2026-11-15" }),
      ]),
      f3,
      AS_OF,
    );
    expect(tiedId["items"]).toEqual([{ id: ENTRY(5), kind: "attended", society_id: HOST_A, year: 2026, points: 5 }]);
  });

  it("respects the 30-day hold_days wait for newly verified hosts", () => {
    const verified29DaysAgo = new Date(AS_OF.getTime() - 29 * 86_400_000);
    const verified30DaysAgo = new Date(AS_OF.getTime() - 30 * 86_400_000);
    const held = scoreRecord(
      factsWithRecord([
        rec(ENTRY(1), "attended", { source_id: EVENT(1), verified_at: verified29DaysAgo }),
        rec(ENTRY(2), "completed", { source_id: EVENT(2), verified_at: null }),
      ]),
      f3,
      AS_OF,
    );
    expect(held["points"]).toBe(0);
    expect(held["items"]).toEqual([]);

    const eligible = scoreRecord(
      factsWithRecord([rec(ENTRY(3), "attended", { source_id: EVENT(3), verified_at: verified30DaysAgo })]),
      f3,
      AS_OF,
    );
    expect(eligible["points"]).toBe(5);
  });

  it("caps 11 events from a single host at society_cap (50)", () => {
    const eleven = Array.from({ length: 11 }, (_, i) => rec(ENTRY(i + 1), "attended", { issuer_id: HOST_A, source_id: EVENT(i + 1) }));
    const out = scoreRecord(factsWithRecord(eleven), f3, AS_OF);
    expect(out["points"]).toBe(50);
    expect(out["societies"]).toEqual([{ society_id: HOST_A, raw: 55, points: 50 }]);
  });

  it("caps total Record across hosts at caps.record (100)", () => {
    const entries = [
      ...Array.from({ length: 10 }, (_, i) => rec(ENTRY(i + 1), "attended", { issuer_id: HOST_A, source_id: EVENT(i + 1) })),
      ...Array.from({ length: 10 }, (_, i) => rec(ENTRY(i + 11), "completed", { issuer_id: HOST_B, source_id: EVENT(i + 11) })),
      ...Array.from({ length: 5 }, (_, i) => rec(ENTRY(i + 21), "attended", { issuer_id: HOST_C, source_id: EVENT(i + 21) })),
    ];
    const out = scoreRecord(factsWithRecord(entries), f3, AS_OF);
    expect(out["points"]).toBe(100);
    expect(out["societies"]).toEqual([
      { society_id: HOST_A, raw: 50, points: 50 },
      { society_id: HOST_B, raw: 50, points: 50 },
      { society_id: HOST_C, raw: 25, points: 25 },
    ]);
  });

  it("awards 0 for attended and completed under formula v2 (backward compatible)", () => {
    const out = scoreRecord(
      factsWithRecord([
        rec(ENTRY(1), "attended", { source_id: EVENT(1) }),
        rec(ENTRY(2), "completed", { source_id: EVENT(2) }),
      ]),
      f,
      AS_OF,
    );
    expect(out["points"]).toBe(0);
    expect(out["items"]).toEqual([]);
    expect(out["societies"]).toEqual([]);
  });

  it("scores verified outside organisation event certificates at 5 pts within society_cap (50) and hold_days (30)", () => {
    const ORG_VERIFIED = "00000000-0000-4000-8000-0000000000f1";
    const ORG_NEW = "00000000-0000-4000-8000-0000000000f2";
    const verified29DaysAgo = new Date(AS_OF.getTime() - 29 * 86_400_000);
    const verified30DaysAgo = new Date(AS_OF.getTime() - 30 * 86_400_000);

    // Newly verified (< 30 days) and unverified organisations score 0 under hold_days.
    const held = scoreRecord(
      factsWithRecord([
        rec(ENTRY(1), "attended", { issuer_id: ORG_NEW, source_id: EVENT(1), verified_at: verified29DaysAgo }),
        rec(ENTRY(2), "completed", { issuer_id: ORG_NEW, source_id: EVENT(2), verified_at: null }),
      ]),
      f3,
      AS_OF,
    );
    expect(held["points"]).toBe(0);
    expect(held["items"]).toEqual([]);

    // Once verified for 30+ days, organisation event certificates score 5 pts each, capped at society_cap (50) per org.
    const elevenFromOrg = Array.from({ length: 11 }, (_, i) =>
      rec(ENTRY(i + 1), i % 2 === 0 ? "attended" : "completed", {
        issuer_id: ORG_VERIFIED,
        source_id: EVENT(i + 1),
        verified_at: verified30DaysAgo,
      }),
    );
    const singleOrg = scoreRecord(factsWithRecord(elevenFromOrg), f3, AS_OF);
    expect(singleOrg["points"]).toBe(50);
    expect(singleOrg["societies"]).toEqual([{ society_id: ORG_VERIFIED, raw: 55, points: 50 }]);

    // Separate society and organisation issuers each have their own 50-pt cap up to caps.record (100).
    const mixed = scoreRecord(
      factsWithRecord([
        ...elevenFromOrg,
        ...Array.from({ length: 10 }, (_, i) => rec(ENTRY(i + 20), "attended", { issuer_id: HOST_A, source_id: EVENT(i + 20) })),
      ]),
      f3,
      AS_OF,
    );
    expect(mixed["points"]).toBe(100);
    expect(mixed["societies"]).toEqual([
      { society_id: HOST_A, raw: 50, points: 50 },
      { society_id: ORG_VERIFIED, raw: 55, points: 50 },
    ]);
  });
});
