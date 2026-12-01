/**
 * Billing's pure rules: the registry's merge and entitlement (entitlement_value, entitled, check_grant), what is
 * published (aliases, derived keys, null at the free value), prices and quotes (plan_rank, check_gateway,
 * billing_quote, the upgrade credit), dates (counter periods, the final year, sponsorship ends), the gateway adapters'
 * signatures (made by the test), and the paid-action registry's rule: every paid action names a key of its subject.
 */
import { describe, expect, it } from "vitest";
import { day, finalYear, periodStart, sponsorshipEnd } from "../../src/domain/dates";
import { checkGrant, entitled, merge, publishedValues, type Key } from "../../src/domain/entitlements";
import { billingGateways, gatewayFor, readiness, simulatedAllowed } from "../../src/domain/gateways/config";
import { signSimulated, simulatedWebhook } from "../../src/domain/gateways/simulated";
import { WebhookRejected } from "../../src/domain/gateways/types";
import { checkGateway, planRank, quote, upgradeCredit } from "../../src/domain/pricing";
import { PAID_ACTIONS } from "../../src/domain/registry";

const k = (over: Partial<Key>): Key => ({ key: "x.y", subject: "org", kind: "bool", period: "none", free_value: false, levels: null, label: "X", ...over });
const PLAN = k({ key: "org.plan", kind: "enum", free_value: "explore", levels: ["explore", "starter", "growth", "enterprise"] });
const SEATS = k({ key: "org.seats", kind: "int", free_value: 1 });
const CREDITS = k({ key: "contact.credits", kind: "limit", period: "billing_period", free_value: 0 });
const API = k({ key: "api.access" });
const DASH = k({ key: "uni.dashboard", subject: "university", kind: "enum", free_value: "none", levels: ["none", "summary", "full", "accreditation"] });

describe("the registry", () => {
  it("merges grants: any true, the highest number, the highest level", () => {
    expect(merge(API, [false, true])).toBe(true);
    expect(merge(API, [])).toBe(false);
    expect(merge(SEATS, [3, 5])).toBe(5);
    expect(merge(SEATS, [])).toBe(1);
    expect(merge(PLAN, ["growth", "starter"])).toBe("growth");
    expect(merge(PLAN, [])).toBe("explore");
  });
  it("holds a key above its free value, or with a top-up left", () => {
    expect(entitled(SEATS, 1)).toBe(false);
    expect(entitled(SEATS, 2)).toBe(true);
    expect(entitled(PLAN, "explore")).toBe(false);
    expect(entitled(PLAN, "starter")).toBe(true);
    expect(entitled(CREDITS, 0, 3)).toBe(true);
    expect(entitled(CREDITS, 0, 0)).toBe(false);
  });
  it("checks a grant's value as check_grant did", () => {
    expect(checkGrant(SEATS, "user", 2, "admin")).toEqual(["entitlement_belongs_to_a_subject", "org.seats", "org"]);
    expect(checkGrant(SEATS, "org", 1.5, "admin")?.[0]).toBe("that_value_doesn_t_fit_entitlement");
    expect(checkGrant(PLAN, "org", "platinum", "admin")?.[0]).toBe("that_value_doesn_t_fit_entitlement");
    expect(checkGrant(API, "org", true, "add_on")).toEqual(["add_ons_only_top_up_limits"]);
    expect(checkGrant(CREDITS, "org", 5, "add_on")).toBeNull();
  });
  it("publishes each key under its aliases, null at the free value, a limit with its top-ups, and market's uni.dashboard_full", () => {
    const shown = publishedValues([SEATS, API, CREDITS, k({ key: "hire_fee.waived" })], new Map([["org.seats", ["seats"]]]), new Map<string, unknown>([["org.seats", 5], ["api.access", false], ["contact.credits", 25]]), new Map([["contact.credits", 10]]));
    expect(Object.fromEntries(shown)).toEqual({ "org.seats": 5, seats: 5, "api.access": null, "contact.credits": 35 });
    const uni = publishedValues([DASH], new Map(), new Map([["uni.dashboard", "full"]]), new Map());
    expect(Object.fromEntries(uni)).toEqual({ "uni.dashboard": "full", "uni.dashboard_full": true });
    expect(Object.fromEntries(publishedValues([DASH], new Map(), new Map([["uni.dashboard", "summary"]]), new Map()))).toEqual({ "uni.dashboard": "summary", "uni.dashboard_full": null });
  });
});

describe("prices and quotes", () => {
  it("orders plans by tier, then yearly above monthly", () => {
    expect(planRank({ tier: "starter", interval: "month" })).toBe(10);
    expect(planRank({ tier: "starter", interval: "year" })).toBe(11);
    expect(planRank({ tier: "growth", interval: "month" })).toBe(20);
    expect(planRank({ tier: "campus", interval: "year" })).toBe(31);
  });
  it("takes PKR through the local gateways and USD through the merchant of record", () => {
    expect(checkGateway("safepay", "PKR")).toBe(true);
    expect(checkGateway("safepay", "USD")).toBe(false);
    expect(checkGateway("paddle", "USD")).toBe(true);
    expect(checkGateway("simulated", "USD")).toBe(true);
  });
  it("taxes organisations' PKR invoices at the province's rate, and marks drafts", () => {
    const lines = [{ description: "Starter (monthly)", quantity: 1, unit_amount: 15000, amount: 15000 }];
    const company = { legal_name: "Skilient (Pvt) Ltd", ntn: "1234567-8", strn: "32-77", address: "Karachi" };
    expect(quote({ subject: "org", lines, currency: "PKR", rate: { label: "Sindh", province: "Sindh", rate: 0.13 }, company })).toMatchObject({ subtotal: 15000, tax_total: 1950, total: 16950, draft_reasons: [], document: "invoice" });
    expect(quote({ subject: "org", lines, currency: "PKR", rate: null, company: {} }).draft_reasons).toEqual(["tax_rate_missing", "company_details_missing"]);
    expect(quote({ subject: "user", lines, currency: "PKR", rate: null, company })).toMatchObject({ tax_total: 0, document: "receipt" });
    expect(quote({ subject: "org", lines, currency: "USD", rate: null, company }).tax_lines).toEqual([]);
  });
  it("credits the unused part of the current period on an upgrade", () => {
    const start = new Date("2026-11-01T00:00:00Z");
    expect(upgradeCredit(15000, start, new Date("2026-12-01T00:00:00Z"), new Date("2026-11-21T00:00:00Z"), 45000)).toBe(5000);
    expect(upgradeCredit(15000, start, new Date("2026-12-01T00:00:00Z"), new Date("2026-11-01T00:00:00Z"), 1000)).toBe(999);
  });
});

describe("dates (Pakistan time)", () => {
  it("counter periods start where the stack's did", () => {
    const now = new Date("2026-08-15T21:00:00Z"); // 16 Aug, 02:00 PKT
    expect(periodStart("month", now)?.toISOString()).toBe("2026-07-31T19:00:00.000Z");
    expect(periodStart("quarter", now)?.toISOString()).toBe("2026-06-30T19:00:00.000Z");
    expect(periodStart("billing_period", now, { subscriptionStart: new Date("2026-08-02T10:00:00Z") })?.toISOString()).toBe("2026-08-02T10:00:00.000Z");
    expect(periodStart("licence_year", now, { licenceAnchor: new Date("2025-03-01T00:00:00Z") })?.toISOString()).toBe("2026-03-01T00:00:00.000Z");
    expect(periodStart("licence_year", now)?.toISOString()).toBe("2025-12-31T19:00:00.000Z");
    expect(periodStart("none", now)).toBeNull();
  });
  it("the final year is next year's batch from September", () => {
    expect(finalYear(new Date("2026-08-31T12:00:00Z"), null)).toBe(2026);
    expect(finalYear(new Date("2026-09-01T12:00:00Z"), null)).toBe(2027);
    expect(finalYear(new Date("2026-09-01T12:00:00Z"), 2026)).toBe(2026);
  });
  it("a sponsorship ends at the end of the first month at least 30 days away", () => {
    expect(sponsorshipEnd(new Date("2026-12-02T00:00:00Z"), 30).toISOString()).toBe("2027-01-31T19:00:00.000Z");
    expect(sponsorshipEnd(new Date("2026-11-20T00:00:00Z"), 30).toISOString()).toBe("2026-12-31T19:00:00.000Z");
    expect(day(new Date("2026-12-31T19:00:00Z"))).toBe("01 Jan 2027");
  });
});

describe("gateways", () => {
  const secret = "x".repeat(40);
  const g = (env: Record<string, string>, production = false) => billingGateways((n) => env[n], { appUrl: "https://app.test", production });

  it("verifies the simulated gateway's signature and timestamp, and refuses anything else", async () => {
    const adapter = g({ SIMULATED_GATEWAY_SECRET: secret }).simulated;
    const hook = await simulatedWebhook(secret, "payment.succeeded", { session_id: "s1", amount: 399, currency: "PKR" });
    const [e] = await adapter.verifyWebhook(hook.body, hook.headers);
    expect(e).toMatchObject({ type: "payment.succeeded", live: false, event: { session_id: "s1", gateway: "simulated" } });
    const forged = new Headers(hook.headers);
    forged.set("x-simulated-signature", await signSimulated("y".repeat(40), hook.body, Math.floor(Date.now() / 1000)));
    await expect(adapter.verifyWebhook(hook.body, forged)).rejects.toEqual(new WebhookRejected("bad_signature"));
    await expect(adapter.verifyWebhook(hook.body, new Headers())).rejects.toEqual(new WebhookRejected("missing_signature"));
    await expect(adapter.verifyWebhook(hook.body, hook.headers, Date.now() + 6 * 60_000)).rejects.toEqual(new WebhookRejected("stale"));
    await expect(g({}).simulated.verifyWebhook(hook.body, hook.headers)).rejects.toEqual(new WebhookRejected("not_configured"));
  });
  it("chooses the gateway per currency; the simulated one in production only while no real one is configured", () => {
    expect(gatewayFor(g({ SIMULATED_GATEWAY_SECRET: secret }), "PKR")).toEqual({ ok: true, gateway: "simulated" });
    expect(gatewayFor(g({}), "PKR")).toEqual({ ok: false, reason: "not_configured" });
    expect(gatewayFor(g({ SIMULATED_GATEWAY_SECRET: secret, BILLING_GATEWAY_LOCAL: "safepay" }), "PKR")).toEqual({ ok: false, reason: "not_configured" });
    const real = { SIMULATED_GATEWAY_SECRET: secret, PADDLE_API_KEY: "k".repeat(20), PADDLE_WEBHOOK_SECRET: "w".repeat(20) };
    expect(simulatedAllowed(g(real, true))).toBe(false);
    expect(simulatedAllowed(g({ ...real, BILLING_ALLOW_SIMULATED: "1" }, true))).toBe(true);
    expect(simulatedAllowed(g(real, false))).toBe(true);
    const ready = readiness(g({ SIMULATED_GATEWAY_SECRET: secret }), (n) => (n === "SIMULATED_GATEWAY_SECRET" ? secret : undefined));
    expect(ready.map((r) => [r.id, r.configured, r.missing.length > 0])).toEqual([
      ["simulated", true, false],
      ["safepay", false, true],
      ["paddle", false, true],
    ]);
    expect(JSON.stringify(ready)).not.toContain(secret);
  });
});

describe("the paid-action registry", () => {
  it("names a registry key of the action's subject for every paid action", () => {
    const keys: Record<string, string> = {
      "recruit.shortlists": "org",
      "contact.credits": "org",
      "recruit.saved_searches": "org",
      "competitions.run": "org",
      "api.access": "org",
      "uni.hackathons": "university",
      "uni.job_fairs": "university",
      "cv.refresh_on_demand": "user",
    };
    for (const a of PAID_ACTIONS) expect([a.name, keys[a.key]]).toEqual([a.name, a.subject]);
    expect(new Set(PAID_ACTIONS.map((a) => a.name)).size).toBe(PAID_ACTIONS.length);
  });
});
