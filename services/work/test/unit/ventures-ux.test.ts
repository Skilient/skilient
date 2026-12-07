import { describe, expect, it, vi } from "vitest";
import { refusalText } from "../../src/refusals";
import { applyToVenture, REAPPLY_COOLDOWN_DAYS, reapplyCooldownWait } from "../../src/store/applications";
import { confirmContribution } from "../../src/store/contributions";
import { browseVentures } from "../../src/store/reads";
import type { Db, Tx } from "../../src/store/db";

vi.mock("@skilient/platform", async (importOriginal) => {
  const actual = await importOriginal<typeof import("@skilient/platform")>();
  return {
    ...actual,
    rateLimit: vi.fn(async () => true),
  };
});

/** Minimal lazy tagged-template SQL stub: fragments never consume results; only awaited queries do. */
function fakeSql(results: unknown[][]) {
  const queries: { sql: string; values: unknown[] }[] = [];
  const fn = ((first: TemplateStringsArray | string, ...values: unknown[]) => {
    if (!Array.isArray(first)) {
      return { __ident: String(first) };
    }
    const sql = first.join("?").replace(/\s+/g, " ").trim();
    return {
      __sql: sql,
      __values: values,
      then(resolve: (value: unknown) => unknown, reject?: (err: unknown) => unknown) {
        queries.push({ sql, values });
        return Promise.resolve(results.shift() ?? []).then(resolve, reject);
      },
    };
  }) as unknown as Tx & Db;
  return { sql: fn, queries };
}

describe("UX-100: confirmContribution allows confirming the current corrected version", () => {
  const me = "00000000-0000-4000-8000-000000000001";
  const author = "00000000-0000-4000-8000-000000000002";
  const venture = "00000000-0000-4000-8000-000000000010";
  const origId = "00000000-0000-4000-8000-000000000100";
  const corr1Id = "00000000-0000-4000-8000-000000000101";
  const corr2Id = "00000000-0000-4000-8000-000000000102";

  it("confirms the latest corrected version when called with the current correction id", async () => {
    const recompute = vi.fn(async () => {});
    const { sql, queries } = fakeSql([
      // requireUser(me)
      [{ id: me, university_id: "00000000-0000-4000-8000-000000000099" }],
      // lookup entry by corr1Id (a correction of origId)
      [{ venture_id: venture, user_id: author, source: "manual", corrects_id: origId, before_venture: false, visible: true }],
      // requireContributor -> requireUser(me)
      [{ id: me, university_id: "00000000-0000-4000-8000-000000000099" }],
      // requireContributor -> venture membership & open status
      [{ status: "in_progress", member: true }],
      // latest version cur for rootId = origId -> corr1Id
      [{ id: corr1Id }],
      // insert confirmation
      [{ created_at: new Date("2026-11-24T12:00:00Z") }],
      // publish -> appendEvents (platform.events insert)
      [],
      // refreshVentureShell -> queries
      [],
      [],
    ]);

    const ok = await confirmContribution(sql, me, corr1Id, recompute);
    expect(ok).toBe(true);
    expect(recompute).toHaveBeenCalledWith(sql, [author]);
    const insertCall = queries.find((q) => q.sql.includes("insert into work.contribution_confirmations"));
    expect(insertCall?.values).toEqual([corr1Id, me]);
  });

  it("still confirms the latest corrected version when called with the original entry id", async () => {
    const recompute = vi.fn(async () => {});
    const { sql, queries } = fakeSql([
      [{ id: me, university_id: "00000000-0000-4000-8000-000000000099" }],
      [{ venture_id: venture, user_id: author, source: "manual", corrects_id: null, before_venture: false, visible: true }],
      [{ id: me, university_id: "00000000-0000-4000-8000-000000000099" }],
      [{ status: "in_progress", member: true }],
      [{ id: corr1Id }],
      [{ created_at: new Date("2026-11-24T12:00:00Z") }],
      [],
      [],
      [],
    ]);

    const ok = await confirmContribution(sql, me, origId, recompute);
    expect(ok).toBe(true);
    const insertCall = queries.find((q) => q.sql.includes("insert into work.contribution_confirmations"));
    expect(insertCall?.values).toEqual([corr1Id, me]);
  });

  it("refuses confirming an outdated/superseded correction once a newer correction exists", async () => {
    const recompute = vi.fn(async () => {});
    const { sql } = fakeSql([
      [{ id: me, university_id: "00000000-0000-4000-8000-000000000099" }],
      [{ venture_id: venture, user_id: author, source: "manual", corrects_id: origId, before_venture: false, visible: true }],
      [{ id: me, university_id: "00000000-0000-4000-8000-000000000099" }],
      [{ status: "in_progress", member: true }],
      // corr2Id is newer than corr1Id
      [{ id: corr2Id }],
    ]);

    await expect(confirmContribution(sql, me, corr1Id, recompute)).rejects.toMatchObject({ reason: "confirm_original" });
    expect(recompute).not.toHaveBeenCalled();
  });
});

describe("UX-099: reapply cooldown after declined application", () => {
  it("formats remaining cooldown days clearly and clears once 7 days pass", () => {
    const decided = new Date("2026-11-24T10:00:00Z");
    expect(REAPPLY_COOLDOWN_DAYS).toBe(7);
    expect(reapplyCooldownWait(decided, new Date("2026-11-24T11:00:00Z"))).toBe("7 days");
    expect(reapplyCooldownWait(decided, new Date("2026-11-30T15:00:00Z"))).toBe("1 day");
    expect(reapplyCooldownWait(decided, new Date("2026-12-01T10:00:00Z"))).toBeNull();
  });

  it("refuses immediate reapplication to the same role within the 7-day cooldown", async () => {
    const me = "00000000-0000-4000-8000-000000000001";
    const owner = "00000000-0000-4000-8000-000000000002";
    const uni = "00000000-0000-4000-8000-000000000099";
    const venture = "00000000-0000-4000-8000-000000000010";
    const role = "00000000-0000-4000-8000-000000000020";

    const { sql } = fakeSql([
      // requireUser
      [{ id: me, university_id: uni }],
      // venture visibility & membership
      [{ owner_id: owner, status: "recruiting", visibility: "public", university_id: uni, visible: true, member: false }],
      // team member count
      [{ n: 2 }],
      // role lookup
      [{ filled: 0, slots: 1 }],
      // recent declined application 1 hour ago
      [{ decided_at: new Date(Date.now() - 3_600_000) }],
    ]);

    await expect(applyToVenture(sql, me, venture, role, "Trying again", [])).rejects.toMatchObject({ reason: "reapply_cooldown" });
  });
});

describe("UX-072: browseVentures hides abandoned ventures by default", () => {
  it("excludes abandoned status in SQL when status filter is null and allows explicit abandoned filter", async () => {
    const { sql, queries } = fakeSql([[], []]);
    await browseVentures(sql, "00000000-0000-4000-8000-000000000001", {
      type: "project",
      status: null,
      open_roles: false,
      my_university: false,
      before: null,
      limit: 20,
    });
    expect(queries[0]?.sql).toContain("v.status <> 'abandoned'");
    expect(queries[0]?.values).toContain(null);

    await browseVentures(sql, "00000000-0000-4000-8000-000000000001", {
      type: "project",
      status: "abandoned",
      open_roles: false,
      my_university: false,
      before: null,
      limit: 20,
    });
    expect(queries[1]?.values).toContain("abandoned");
  });
});

describe("UX-150 & UX-099: refusal wording includes wait times", () => {
  it("states the wait time on venture creation and generic rate limits", () => {
    expect(refusalText("venture_create_rate_limited")).toMatch(/24 hours/i);
    expect(refusalText("rate_limited")).toMatch(/wait/i);
  });

  it("fills remaining wait time in reapply_cooldown", () => {
    expect(refusalText("reapply_cooldown", ["5 days"])).toBe("your last application was declined recently. You can reapply in 5 days");
  });
});
