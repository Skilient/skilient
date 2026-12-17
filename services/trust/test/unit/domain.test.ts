/**
 * Trust's pure rules: sanction limits in the stack's order, config schemas (pg_jsonschema as Zod) and the keys
 * copied by other services, the analytics map (only ids, enums and flags), PostHog's property filter and EU-only
 * hosts (ported from the analytics worker's unit tests), and the refusal wording.
 */
import { refusalReason } from "@skilient/platform";
import { describe, expect, it } from "vitest";
import { captures, ANALYTICS_EVENTS } from "../../src/domain/analytics";
import { isCopiedKey, matches, portalsPayload, sameJson } from "../../src/domain/config";
import { posthogConfig, safeProps, toPostHogEvent } from "../../src/domain/posthog";
import { checkUserSanction } from "../../src/domain/sanctions";
import { refusalText, REFUSALS } from "../../src/refusals";

const now = new Date("2026-11-28T10:00:00Z");
const days = (n: number) => new Date(now.getTime() + n * 86_400_000);
const ME = "11111111-1111-4111-8111-111111111111";
const YOU = "22222222-2222-4222-8222-222222222222";
const sanction = (over: Partial<Parameters<typeof checkUserSanction>[0]>) => {
  try {
    checkUserSanction({ me: ME, roles: ["moderator"], userId: YOU, kind: "warn", until: null, reason: "Be kind", now, exists: true, ...over });
    return null;
  } catch (e) {
    return refusalReason(e);
  }
};

describe("sanction limits (sanction_user, sanctions_role_limits)", () => {
  it("refuses in the stack's order", () => {
    expect(sanction({ reason: "no", kind: "mute" })).toBe("give_reason");
    expect(sanction({ kind: "mute" })).toBe("choose_kind");
    expect(sanction({ userId: ME })).toBe("self_sanction");
    expect(sanction({ exists: false })).toBe("account_not_found");
    expect(sanction({ until: days(1) })).toBe("warn_no_end");
    expect(sanction({ kind: "suspend" })).toBe("suspend_end");
    expect(sanction({ kind: "suspend", until: days(-1) })).toBe("suspend_end");
    expect(sanction({ kind: "suspend", until: days(8) })).toBe("suspend_limit");
    expect(sanction({ kind: "ban" })).toBe("ban_super");
  });
  it("lets moderators suspend for 7 days and super admins ban, permanently or until a future date", () => {
    expect(sanction({ kind: "suspend", until: days(7) })).toBeNull();
    expect(sanction({ kind: "suspend", until: days(30), roles: ["super_admin"] })).toBeNull();
    expect(sanction({ kind: "ban", roles: ["super_admin"] })).toBeNull();
    expect(sanction({ kind: "ban", roles: ["super_admin"], until: days(-1) })).toBe("ban_end");
  });
});

describe("config", () => {
  const schema = { type: "object", required: ["seen"], properties: { seen: { type: "number", minimum: 0 } }, additionalProperties: false };
  it("checks values against the key's JSON schema: same keys, same types, no negative numbers", () => {
    expect(matches("feed.diversity", schema, { seen: 0.3 })).toBe(true);
    expect(matches("feed.diversity", schema, { seen: -1 })).toBe(false);
    expect(matches("feed.diversity", schema, { seen: 0.3, extra: 1 })).toBe(false);
    expect(matches("alerts.recipients", { type: "array", items: { type: "string", format: "email" }, maxItems: 5 }, ["ops@skilient.test"])).toBe(true);
    expect(matches("alerts.recipients", { type: "array", items: { type: "string", format: "email" }, maxItems: 5 }, ["not an address"])).toBe(false);
    const recordSchema = {
      type: "object",
      required: ["president", "officer", "places", "finalist", "min_entrants", "volunteer_hour", "volunteer_year_cap", "society_cap", "hold_days", "attended"],
      properties: {
        places: { type: "object", additionalProperties: { type: "number", minimum: 0 } },
        officer: { type: "number", minimum: 0 },
        attended: { type: "number", minimum: 0 },
        finalist: { type: "number", minimum: 0 },
        hold_days: { type: "integer", minimum: 0 },
        president: { type: "number", minimum: 0 },
        society_cap: { type: "number", minimum: 0 },
        min_entrants: { type: "integer", minimum: 1 },
        volunteer_hour: { type: "number", minimum: 0 },
        volunteer_year_cap: { type: "number", minimum: 0 },
      },
      additionalProperties: false,
    };
    const v3Record = { places: { "1": 30, "2": 20, "3": 15 }, officer: 25, attended: 5, finalist: 10, hold_days: 30, president: 35, society_cap: 50, min_entrants: 5, volunteer_hour: 2, volunteer_year_cap: 20 };
    expect(matches("ranking.formula#record", recordSchema, v3Record)).toBe(true);
    expect(matches("ranking.formula#record", recordSchema, { ...v3Record, attended: -1 })).toBe(false);
    const { attended: _missing, ...v2Record } = v3Record;
    expect(matches("ranking.formula#record", recordSchema, v2Record)).toBe(false);
    const ticketFeeSchema = {
      type: "object",
      required: ["rate_pct", "gateway_fee_pct", "pass_gateway_fee", "monthly_payout_cap_pkr", "payout_hold_days", "verified_early_pct", "gateway_enabled"],
      properties: {
        rate_pct: { type: "number", minimum: 0, maximum: 30 },
        gateway_fee_pct: { type: "number", minimum: 0, maximum: 15 },
        pass_gateway_fee: { type: "boolean" },
        monthly_payout_cap_pkr: { type: "integer", minimum: 0 },
        payout_hold_days: { type: "integer", minimum: 0, maximum: 30 },
        verified_early_pct: { type: "integer", minimum: 0, maximum: 100 },
        gateway_enabled: { type: "boolean" },
      },
      additionalProperties: false,
    };
    const defaultTicketFee = { rate_pct: 0, gateway_fee_pct: 2.5, pass_gateway_fee: false, monthly_payout_cap_pkr: 500000, payout_hold_days: 3, verified_early_pct: 80, gateway_enabled: false };
    expect(matches("events.ticket_fee", ticketFeeSchema, defaultTicketFee)).toBe(true);
    expect(matches("events.ticket_fee", ticketFeeSchema, { ...defaultTicketFee, rate_pct: 31 })).toBe(false);
    expect(matches("events.ticket_fee", ticketFeeSchema, { ...defaultTicketFee, payout_hold_days: 1.5 })).toBe(false);
  });
  it("compares values as jsonb does (key order never matters)", () => {
    expect(sameJson({ a: 1, b: [1, { c: 2, d: 3 }] }, { b: [1, { d: 3, c: 2 }], a: 1 })).toBe(true);
    expect(sameJson([1, 2], [2, 1])).toBe(false);
  });
  it("publishes only keys other services copy (never alerts.recipients' addresses), and the portals flag for identity", () => {
    for (const k of ["feed.score", "survey.weights", "ranking.formula", "teacher.limits", "societies.limits", "events.ticket_limits", "events.ticket_fee", "graduates.rule", "billing.live_mode", "billing.add_ons", "billing.lifecycle", "billing.hire_fees", "billing.company", "billing.simulated_testers"]) expect(isCopiedKey(k), k).toBe(true);
    for (const k of ["alerts.recipients", "alerts.limits", "analytics.muted_events", "portals.enabled"]) expect(isCopiedKey(k), k).toBe(false);
    expect(portalsPayload({ recruiter: false, university: true })).toEqual({ recruiter: false, university: true });
    // The removed faculty switch is never passed on (December 2026 rework, part 1).
    expect(portalsPayload({ faculty: true, recruiter: true, university: false })).toEqual({ recruiter: true, university: false });
    expect(portalsPayload(null)).toBeNull();
  });
});

describe("analytics (the stack's analytics triggers)", () => {
  const U = "33333333-3333-4333-8333-333333333333";
  it("maps each forwarded event to its capture, once-only where the trigger used track_once", () => {
    expect(captures("post.created", { author_id: U, type: "general", audience: "university", body: "never sent" })).toEqual([
      { user: U, event: "post_created", props: { type: "general", audience: "university" } },
    ]);
    expect(captures("onboarding.advanced", { user_id: U, step: 3 })).toEqual([{ user: U, event: "onboarding_step", props: { step: 3 }, once: "onboarding_step_3" }]);
    expect(captures("comment.created", { author_id: U, parent_author_id: null })[0]!.props).toEqual({ reply: false });
    expect(captures("tier.changed", { user_id: U, tier: "spark" })).toEqual([{ user: U, event: "$set", props: {}, set: { tier: "spark" } }]);
    expect(captures("venture.updated", { owner_id: U, status: "recruiting", visibility: "public" })[0]!.event).toBe("venture_created");
    expect(captures("venture.updated", { owner_id: U, status: "recruiting", previous_status: "recruiting" })).toEqual([]);
    expect(captures("event.registered", { user_id: U, status: "confirmed", reason: "promoted" })).toEqual([]);
    expect(captures("application.changed", { candidate_id: U })).toEqual([]);
  });
  it("names an owner for every forwarded event", () => {
    for (const [type, owner] of Object.entries(ANALYTICS_EVENTS)) expect(owner, type).toMatch(/^svc_[a-z]+(\|svc_[a-z]+)?$/);
  });
});

describe("PostHog (ported from the analytics worker)", () => {
  it("keeps only flat, safe properties", () => {
    expect(safeProps({ type: "general", n: 3, ok: true, none: null, email: "a@b.test", text: "has spaces", nested: { a: 1 }, BadKey: "x" })).toEqual({
      props: { type: "general", n: 3, ok: true, none: null },
      dropped: ["email", "text", "nested", "BadKey"],
    });
  });
  it("builds a batch event only from a valid capture, without geo lookup", () => {
    const uuid = "44444444-4444-4444-8444-444444444444";
    const user = "55555555-5555-4555-8555-555555555555";
    expect(toPostHogEvent({ uuid, event: "post_created", distinct_id: user, at: "2026-11-28T10:00:00Z", props: { type: "general" } })).toEqual({
      event: { event: "post_created", uuid, timestamp: "2026-11-28T10:00:00.000Z", properties: { type: "general", distinct_id: user, $lib: "skilient-outbox", $geoip_disable: true } },
      dropped: [],
    });
    expect(toPostHogEvent({ uuid, event: "Bad Event", distinct_id: user, at: "2026-11-28T10:00:00Z" })).toBeNull();
    expect(toPostHogEvent({ uuid, event: "post_created", distinct_id: "someone@example.test", at: "2026-11-28T10:00:00Z" })).toBeNull();
  });
  it("accepts PostHog EU only, and waits without a key", () => {
    const secret = JSON.stringify({ project_key: "phc_abc123", project_id: "42", personal_key: "phx_x" });
    expect(posthogConfig(null, () => undefined)).toBeNull();
    expect(posthogConfig(secret, () => undefined)).toMatchObject({ host: "https://eu.i.posthog.com", apiHost: "https://eu.posthog.com", projectId: "42" });
    expect(() => posthogConfig(secret, (n) => (n === "POSTHOG_HOST" ? "https://us.i.posthog.com" : undefined))).toThrow(/EU/);
    expect(() => posthogConfig(JSON.stringify({ project_key: "nope" }), () => undefined)).toThrow(/project key/);
  });
});

describe("refusals", () => {
  it("carry today's wording and SQLSTATE, with values filled", () => {
    expect(refusalText("already_restricted", ["suspend"])).toBe("this account already has an active suspend; lift it first");
    expect(refusalText("stale_version", [3])).toBe("someone saved a newer version (v3); reload and try again");
    for (const [k, v] of Object.entries(REFUSALS)) expect(v.sqlstate, k).toMatch(/^[0-9A-Z]{5}$/);
  });
});
