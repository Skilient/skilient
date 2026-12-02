/**
 * Replaying the billing goldens (packages/testing/test/billing.golden.test.ts) against the port, at the store level
 * against a bare Postgres. The rules, as the earlier services' replays:
 *
 * 1. The same world (packages/testing/test/fixtures/billing-world.ts). Students' facts are billing's profile.updated
 *    copy as the fixture says; organisations' and universities' facts and the callers' seats are market's
 *    BillingSubjects as the fixture says (Riya the organisation's admin, Omar its billing member, Uma the university's
 *    owner, all on two-factor); names on invoices are people's ProfileCards and market's facts; the organisation's
 *    and the university's province are billing's details (Sindh), with Sindh's tax rate entered 30 days ago.
 * 2. Each case runs in one transaction that is rolled back; each step in a savepoint, so a refusal leaves the case
 *    going. Rows written in one transaction are moved apart with the recorder's own rule.
 * 3. Refusals through src/refusals.ts (SQLSTATE and wording, values filled); a refusal the database itself raises (a
 *    check constraint, the grant and invoice triggers) is its SQLSTATE and message, as on the stack.
 * 4. Private helpers the recorder called as the owner are the port's store and domain functions, called directly; a
 *    caller's subject is resolved with src/authorize.ts from the fixture's seats, as the handlers do.
 * 5. Generated ids, tokens and times are normalised as recorded; invoice numbers are masked against the counter the
 *    case started from, as the recorder masks them.
 * 6. One deliberate difference: deleting an issued invoice is refused by billing's grants (no delete) before the
 *    trigger the stack relied on, with the same SQLSTATE (42501) and Postgres' own wording; that step compares the code.
 * 7. Replayed cases: entitlements (merge, effective with my_entitlements and require_entitlement), quotas (consume,
 *    periods), checkout (pricing, plan changes), invoices (numbering, hiring-fee disputes), events (the outcomes of
 *    paid, failed and refunded deliveries), the tick's counts, account details, licence requests and sponsorship. The
 *    staff tools, add-on checkouts and the documents' full rows are held by the contract test and journeys
 *    (test/journeys/money.journey.test.ts, concurrency.journey.test.ts), listed in docs/azure/billing-status.md.
 *    The tick's own count of what it published (billing's, the stack had none) is left out.
 */
import { readFileSync } from "node:fs";
import { join } from "node:path";
import { normalise } from "@skilient/testing";
import { startPostgres, type TestDatabase } from "@skilient/testing/postgres";
import type postgres from "postgres";
import { afterAll, beforeAll, describe, expect, it } from "vitest";
import * as F from "../../../../packages/testing/test/fixtures/billing-world";
import { requireOrg, requireUni } from "../../src/authorize";
import type { Subject } from "../../src/domain/entitlements";
import { emptySubjects, type Seat } from "../../src/ports";
import { refusalText, REFUSALS, type RefusalReason } from "../../src/refusals";
import * as C from "../../src/store/checkout";
import { keyOf } from "../../src/store/db";
import * as E from "../../src/store/entitlements";
import { issue } from "../../src/store/invoices";
import { disputeHireFee, hireFee, requestLicence, saveDetails, startTrial } from "../../src/store/account";
import { sync as sponsorshipSync } from "../../src/store/sponsorship";
import { day, sponsorshipEnd } from "../../src/domain/dates";
import type { Parties } from "../../src/store/parties";
import { applyIn, record } from "../../src/store/webhooks";
import { tick } from "../../src/store/tick";

const MIGRATIONS = join(import.meta.dirname, "../../migrations");
const DIR = join(import.meta.dirname, "../../../../packages/testing/test/golden/billing");
const load = (file: string) => JSON.parse(readFileSync(join(DIR, file), "utf8")) as Record<string, Record<string, unknown>>;
type Tx = postgres.TransactionSql;
type Out = { ok: true; value: unknown } | { ok: false; code: string; message: string };

// ---- The world's facts, as their owners' batch reads return them ----
const SEATS: Record<string, Seat> = {
  [F.RIYA]: { org: { org_id: F.ORG, role: "admin", status: "active", verified: true }, university: null },
  [F.OMAR]: { org: { org_id: F.ORG, role: "billing", status: "active", verified: true }, university: null },
  [F.UMA]: { org: null, university: { university_id: F.UNI, role: "owner" } },
};
const seatOf = (u: string): Seat => SEATS[u] ?? { org: null, university: null };
const userOf = (u: string, aal?: "aal1" | "aal2") => ({ id: u, aal: aal ?? (F.AAL2.has(u) ? "aal2" : "aal1") }) as never;
const parties = (): Parties => ({
  subjects: {
    ...emptySubjects(),
    orgs: { [F.ORG]: { name: F.COMPANY.name, domain: F.COMPANY.domain, city: F.COMPANY.city, status: "verified", readers: [F.RIYA, F.OMAR], seats_used: 1, live_posts: 0 } },
    universities: { [F.UNI]: { claimed: true, readers: [F.UMA], final_year_requests: [] } },
  },
  cards: new Map(F.USERS.map((u) => [u, { name: F.NAME[u]!, username: F.USERNAME[u]!, role: F.ROLE[u]!, status: "active", universityId: F.UNI, graduationYear: null, onboardingComplete: true }])),
  emails: new Map(F.USERS.map((u) => [u, F.EMAIL[u]!])),
  unis: new Map([[F.UNI, { name: F.UNIVERSITY.name, city: F.UNIVERSITY.city, finalYearBatch: null }]]),
});

/** `my_subject` (read) and `billing_subject_of_caller` (pay), as the handlers resolve them. */
function subjectOf(user: string, subject: string, mode: "read" | "pay", aal?: "aal1" | "aal2"): { type: Subject; id: string } {
  if (!["user", "org", "university"].includes(subject)) throw refusal("unknown_subject");
  if (subject === "user") return { type: "user", id: user };
  if (subject === "org") return { type: "org", id: requireOrg(userOf(user, aal), seatOf(user), mode === "read" ? ["admin", "recruiter", "billing"] : ["admin", "billing"], false) };
  return { type: "university", id: requireUni(userOf(user, aal), seatOf(user), mode === "read" ? ["owner", "admin", "career", "coordinator", "comms"] : ["owner"]) };
}
function refusal(reason: RefusalReason): Error {
  const e = new Error(reason) as Error & { metadata: Headers };
  e.metadata = new Headers({ "x-refusal": reason });
  return e;
}

// ---- Steps ----
const ok = (value: unknown): Out => ({ ok: true, value });
async function step(tx: Tx, body: (sp: Tx) => Promise<unknown>): Promise<Out> {
  try {
    const v = await tx.savepoint((sp) => body(sp));
    return ok(v === undefined ? "" : JSON.parse(JSON.stringify(v)));
  } catch (e) {
    const err = e as { metadata?: Headers; code?: string; message?: string };
    const reason = err.metadata?.get?.("x-refusal") as RefusalReason | null | undefined;
    if (reason && reason in REFUSALS) {
      const values = JSON.parse(err.metadata!.get("x-refusal-values") ?? "[]") as (string | number)[];
      return { ok: false, code: REFUSALS[reason].sqlstate, message: refusalText(reason, values) };
    }
    if (typeof err.code === "string") return { ok: false, code: err.code, message: err.message ?? "" };
    if (err.message) return { ok: false, code: "P0001", message: err.message };
    throw e;
  }
}
const val = async (tx: Tx, body: (sp: Tx) => Promise<unknown>) => {
  const o = await step(tx, body);
  if (!o.ok) throw new Error(`a step the case depends on was refused: ${o.code} ${o.message}`);
  return o.value;
};

const NUMBER = /^(SKL|TEST)(-CN)?-(\d{4})-(\d{6})$/;
function masked(v: unknown, base: Record<string, number>): unknown {
  if (typeof v === "string") {
    const m = NUMBER.exec(v);
    if (m) return `${m[1]}${m[2] ?? ""}-<year>-n+${Number(m[4]) - (base[`${m[1]}${m[2] ?? ""}`] ?? 0)}`;
    if (/^[0-9a-f]{64}$/.test(v)) return "<hash>";
    if (/^\d{2} [A-Z][a-z]{2} \d{4}$/.test(v)) return "<date>";
    return v.replace(/\b\d{2} [A-Z][a-z]{2} \d{4}\b/g, "<date>").replace(/(SKL|TEST)(-CN)?-\d{4}-(\d{6})/g, (_s, a: string, b: string | undefined, n: string) => `${a}${b ?? ""}-<year>-n+${Number(n) - (base[`${a}${b ?? ""}`] ?? 0)}`);
  }
  if (Array.isArray(v)) return v.map((x) => masked(x, base));
  if (v && typeof v === "object") return Object.fromEntries(Object.entries(v).map(([k, x]) => [k, masked(x, base)]));
  return v;
}

let pg: TestDatabase;
let sql: postgres.Sql;
const ROLLBACK = new Error("rollback");

async function seed(tx: Tx): Promise<void> {
  // The stack had no beta switch: the recordings are with Student Pro sold, not given.
  await tx`update billing.config set value = '{"free_pro": false}' where key = 'billing.beta'`;
  const year = F.finalYear(new Date());
  for (const u of F.USERS)
    await tx`insert into billing.members (user_id, role, status, university_id, graduation_year, onboarding_complete)
             values (${u}, ${F.ROLE[u]!}, 'active', ${F.ROLE[u] === "recruiter" ? null : F.UNI}, ${u === F.BILAL ? year : year + 2}, true)`;
  await tx`insert into billing.details (subject_type, subject_id, province) values ('org', ${F.ORG}, ${F.COMPANY.province}), ('university', ${F.UNI}, ${F.UNIVERSITY.province})`;
  await tx`insert into billing.tax_rates (province, label, rate, effective_from, reason, entered_by)
           values (${F.SINDH_TAX.province}, ${F.SINDH_TAX.label}, ${F.SINDH_TAX.rate}, (now() at time zone 'Asia/Karachi')::date - 30, ${F.SINDH_TAX.reason}, ${F.SARA})`;
}

/** Runs a case in a rolled-back transaction and compares the replayed keys with the recording. */
async function run(file: string, name: string, keys: readonly string[] | "all", body: (tx: Tx) => Promise<Record<string, unknown>>): Promise<void> {
  let out: Record<string, unknown> = {};
  await sql
    .begin(async (tx) => {
      await seed(tx);
      const base = Object.fromEntries((await tx<{ series: string; last: number }[]>`select series, last from billing.invoice_counters`).map((r) => [r.series, r.last]));
      out = masked(await body(tx), base) as Record<string, unknown>;
      throw ROLLBACK;
    })
    .catch((e: unknown) => {
      if (e !== ROLLBACK) throw e;
    });
  const recorded = load(file)[name]!;
  const pick = (o: Record<string, unknown>) => (keys === "all" ? o : Object.fromEntries(keys.map((k) => [k, o[k]])));
  if (name === "numbering") {
    const r = recorded["refusals"] as Record<string, Record<string, unknown>>;
    recorded["refusals"] = { ...r, delete: { ...r["delete"], message: "<refused>" } };
  }
  expect(normalise(pick(out), { dropKeys: ["idempotency_key"] })).toEqual(pick(recorded));
}

const grant = (tx: Tx, type: string, id: string, k: string, value: unknown, source = "admin") =>
  tx`insert into billing.entitlement_grants (subject_type, subject_id, key, value, source, reason) values (${type}, ${id}, ${k}, ${JSON.stringify(value)}::text::jsonb, ${source}, 'golden grant') returning id::text`;
const SUBJECT_ID: Record<string, string> = { user: F.AMNA, org: F.ORG, university: F.UNI };
const actorFor: Record<string, string> = { user: F.AMNA, org: F.RIYA, university: F.UMA };

async function readKeys(tx: Tx, type: Subject, id: string, keys: readonly string[]) {
  const out: Record<string, unknown> = {};
  for (const k of keys) out[k] = { value: await E.value(tx, type, id, k), entitled: await E.entitled(tx, type, id, k) };
  return out;
}
async function require(tx: Tx, user: string, key: string): Promise<Out> {
  return step(tx, async (sp) => {
    const k = await keyOf(sp, key);
    if (!k) throw refusal("this_isn_t_included_in_any_plan");
    const s = subjectOf(user, k.subject, "read");
    await E.requireEntitlement(sp, s.type, s.id, k.key);
    return "";
  });
}
async function checkout(tx: Tx, who: string, subject: string, plan: string, currency: string, gateway: string, k: string, aal?: "aal1" | "aal2"): Promise<Out> {
  return step(tx, async (sp) => {
    const s = subjectOf(who, subject, "pay", aal);
    return C.createCheckout(sp, who, s.type, s.id, { role: F.ROLE[who], verified: s.type === "org" ? seatOf(who).org?.verified : undefined }, { plan, currency, gateway, key: F.key(k) });
  });
}

beforeAll(async () => {
  pg = await startPostgres();
  sql = await pg.service("billing", MIGRATIONS);
});
afterAll(async () => {
  await pg?.stop();
});

describe("billing goldens replayed on the port", () => {
  it("entitlements: merge", () =>
    run("entitlements.json", "merge", "all", async (tx) => {
      const before: Record<string, unknown> = {};
      for (const [type, keys] of Object.entries(F.READ_KEYS)) before[type] = await readKeys(tx, type as Subject, SUBJECT_ID[type]!, keys);
      for (const [type, id, k, v, source] of F.MERGE_GRANTS) await grant(tx, type, id, k, v, source);
      const after: Record<string, unknown> = {};
      for (const [type, keys] of Object.entries(F.READ_KEYS)) after[type] = await readKeys(tx, type as Subject, SUBJECT_ID[type]!, keys);
      await tx`update billing.entitlement_grants set ends_at = now() - interval '1 second', starts_at = now() - interval '2 days' where subject_id = ${F.AMNA} and key = 'cv.pdf_export'`;
      await tx`update billing.entitlement_grants set revoked_at = now(), revoked_reason = 'golden revoke' where subject_id = ${F.ORG} and key = 'org.seats'`;
      const ended = await readKeys(tx, "user", F.AMNA, ["cv.pdf_export"]);
      const revoked = await readKeys(tx, "org", F.ORG, ["org.seats", "seats"]);
      const refused: Record<string, unknown> = {};
      for (const [n, [type, k, v]] of Object.entries({
        wrongSubject: ["user", "org.seats", 2],
        badBool: ["user", "cv.pdf_export", 1],
        badEnum: ["org", "org.plan", "platinum"],
        negative: ["org", "org.seats", -1],
        fraction: ["org", "org.seats", 1.5],
        addOnBool: ["org", "api.access", true],
      } as Record<string, [string, string, unknown]>)) {
        const o = await step(tx, (sp) => grant(sp, type, SUBJECT_ID[type]!, k, v, n === "addOnBool" ? "add_on" : "admin"));
        refused[n] = o.ok ? { ok: true, value: [{ id: "<uuid>" }] } : o;
      }
      return { before, after, ended, revoked, refused };
    }));

  it("entitlements: effective, my_entitlements, require_entitlement", () =>
    run("entitlements.json", "effective", "all", async (tx) => {
      await grant(tx, "user", F.AMNA, "cv.pdf_export", true);
      await grant(tx, "org", F.ORG, "contact.credits", 10);
      await grant(tx, "org", F.ORG, "talent.full_profile", true);
      await grant(tx, "university", F.UNI, "uni.plan", "growth");
      await grant(tx, "university", F.UNI, "uni.job_fairs", 1);
      const effective: Record<string, unknown> = {};
      for (const [type, id] of Object.entries(SUBJECT_ID)) effective[type] = await E.effective(tx, type as Subject, id);
      const mine: Record<string, unknown> = {};
      const my = (who: string, subject: string, aal?: "aal1" | "aal2") =>
        step(tx, async (sp) => {
          const s = subjectOf(who, subject, "read", aal);
          return { ...(await E.effective(sp, s.type, s.id)), subject_type: s.type, subject_id: s.id };
        });
      for (const [type, who] of Object.entries(actorFor)) mine[type] = await my(who, type);
      mine["orgAal1"] = await my(F.RIYA, "org", "aal1");
      mine["studentAsOrg"] = await my(F.AMNA, "org");
      mine["badSubject"] = await my(F.AMNA, "team");
      const req: Record<string, unknown> = {};
      for (const [n, [who, k]] of Object.entries({
        studentHas: [F.AMNA, "cv.pdf_export"],
        studentLacks: [F.AMNA, "cv.refresh_on_demand"],
        studentAlias: [F.AMNA, "privacy.viewer_names"],
        unknown: [F.AMNA, "nope.key"],
        orgMetered: [F.RIYA, "contact.credits"],
        orgBool: [F.OMAR, "talent.full_profile"],
        orgLacks: [F.RIYA, "api.access"],
        studentOrgKey: [F.AMNA, "api.access"],
        uniLimit: [F.UMA, "uni.job_fairs"],
        uniLacks: [F.UMA, "uni.hackathons"],
      } as Record<string, [string, string]>))
        req[n] = await require(tx, who, k);
      return { effective, mine, require: req };
    }));

  it("quotas: consume and release with top-ups", () =>
    run("quotas.json", "consume", "all", async (tx) => {
      await grant(tx, "org", F.ORG, "contact.credits", 3);
      await tx`insert into billing.entitlement_grants (subject_type, subject_id, key, value, source, ends_at) values
                 ('org', ${F.ORG}, 'contact.credits', '2', 'add_on', now() + interval '80 days'), ('org', ${F.ORG}, 'contact.credits', '4', 'add_on', now() + interval '10 days')`;
      const take: unknown[] = [];
      const c = (n: number, key = "contact.credits", type: Subject = "org", id = F.ORG) => step(tx, (sp) => E.consume(sp, type, id, key, n));
      take.push(await c(2), await c(3));
      const afterFive = await E.quotaStatus(tx, "org", F.ORG, "contact.credits");
      const topups1 = [...(await tx`select value, consumed, (ends_at < now() + interval '30 days') as sooner from billing.entitlement_grants where subject_id = ${F.ORG} and source = 'add_on' order by ends_at`)];
      take.push(await c(5), await c(4));
      const full = await E.quotaStatus(tx, "org", F.ORG, "contact.credits");
      take.push(await c(1));
      await E.release(tx, "org", F.ORG, "contact.credits", 4);
      const released = await E.quotaStatus(tx, "org", F.ORG, "contact.credits");
      await E.release(tx, "org", F.ORG, "contact.credits", 3);
      const topups2 = [...(await tx`select value, consumed from billing.entitlement_grants where subject_id = ${F.ORG} and source = 'add_on' order by ends_at`)];
      const refused = { notLimit: await c(1, "api.access"), wrongSubject: await c(1, "contact.credits", "user", F.AMNA), zero: await c(0), tooMany: await c(1001), alias: await c(1, "competitions.create") };
      return { take, afterFive, topups1, full, released, topups2, refused };
    }));

  it("quotas: counter periods", () =>
    run("quotas.json", "periods", "all", async (tx) => {
      const k = async (name: string) => (await keyOf(tx, name))!;
      const same = async (a: string | null, sqlExpr: string) => {
        const [r] = await tx.unsafe<{ same: boolean }[]>(`select $1::text::timestamptz = ${sqlExpr} as same`, [a]);
        return r!.same;
      };
      const starts: Record<string, unknown> = {
        contactNoSubscription: await same(await E.periodStart(tx, "org", F.ORG, await k("contact.credits")), `date_trunc('month', now() at time zone 'Asia/Karachi') at time zone 'Asia/Karachi'`),
        competitionsQuarter: await same(await E.periodStart(tx, "org", F.ORG, await k("competitions.run")), `date_trunc('quarter', now() at time zone 'Asia/Karachi') at time zone 'Asia/Karachi'`),
        fairsNoLicence: await same(await E.periodStart(tx, "university", F.UNI, await k("uni.job_fairs")), `date_trunc('year', now() at time zone 'Asia/Karachi') at time zone 'Asia/Karachi'`),
        notLimit: (await E.periodStart(tx, "org", F.ORG, await k("api.access"))) === null,
      };
      await tx`insert into billing.entitlement_grants (subject_type, subject_id, key, value, source, starts_at, reason) values ('university', ${F.UNI}, 'uni.plan', '"growth"', 'admin', now() - interval '400 days', 'golden licence')`;
      starts["fairsLicenceAnniversary"] = await same(await E.periodStart(tx, "university", F.UNI, await k("uni.job_fairs")), `(now() - interval '400 days') + interval '1 year'`);
      await tx`insert into billing.subscriptions (subject_type, subject_id, plan_id, status, gateway, live, payment_method, current_period_start, current_period_end)
               values ('org', ${F.ORG}, 'recruiter_starter_monthly', 'active', 'simulated', false, 'card', now() - interval '5 days', now() + interval '25 days')`;
      starts["contactSubscription"] = await same(await E.periodStart(tx, "org", F.ORG, await k("contact.credits")), `now() - interval '5 days'`);
      await grant(tx, "org", F.ORG, "contact.credits", 2);
      await tx`insert into billing.usage_counters (subject_type, subject_id, key, period_start, used) values ('org', ${F.ORG}, 'contact.credits', now() - interval '35 days', 2)`;
      const take = await step(tx, (sp) => E.consume(sp, "org", F.ORG, "contact.credits", 2));
      const counters = [...(await tx`select used, (period_start = now() - interval '5 days') as current from billing.usage_counters where subject_id = ${F.ORG} order by period_start`)];
      return { starts, take, counters };
    }));

  it("checkout: pricing", () =>
    run("checkout.json", "pricing", "all", async (tx) => {
      const out: Record<string, unknown> = {};
      for (const [n, [subject, plan, currency, gateway]] of Object.entries(F.CHECKOUTS)) out[n] = await checkout(tx, actorFor[subject]!, subject, plan, currency, gateway, n);
      out["repeat"] = await checkout(tx, F.AMNA, "user", "student_pro_monthly", "PKR", "simulated", "studentMonthly");
      out["billingMember"] = await checkout(tx, F.OMAR, "org", "recruiter_growth_monthly", "PKR", "simulated", "billingMember");
      out["orgAal1"] = await checkout(tx, F.RIYA, "org", "recruiter_growth_monthly", "PKR", "simulated", "orgAal1x");
      out["shortKey"] = await step(tx, (sp) => C.createCheckout(sp, F.AMNA, "user", F.AMNA, { role: "student" }, { plan: "student_pro_monthly", currency: "PKR", gateway: "simulated", key: "short" }));
      await tx`update billing.details set province = null where subject_id = ${F.ORG}`;
      out["noProvince"] = await checkout(tx, F.RIYA, "org", "recruiter_starter_yearly", "PKR", "simulated", "noProvince");
      out["noProvinceUsd"] = await checkout(tx, F.RIYA, "org", "recruiter_starter_yearly", "USD", "simulated", "noProvinceUsd");
      await tx`update billing.details set province = 'Punjab' where subject_id = ${F.ORG}`;
      SEATS[F.RIYA]!.org!.verified = false;
      out["unverified"] = await checkout(tx, F.RIYA, "org", "recruiter_starter_yearly", "PKR", "simulated", "unverified");
      SEATS[F.RIYA]!.org!.verified = true;
      out["noTaxRate"] = await checkout(tx, F.RIYA, "org", "recruiter_starter_yearly", "PKR", "simulated", "noTaxRate");
      out["faculty"] = await checkout(tx, F.UMA, "user", "student_pro_monthly", "PKR", "simulated", "facultyUser");
      return out;
    }));

  it("checkout: changes over a current plan", () =>
    run("checkout.json", "changes", "all", async (tx) => {
      await tx`insert into billing.subscriptions (subject_type, subject_id, plan_id, status, gateway, live, payment_method, currency, period_amount, current_period_start, current_period_end)
               values ('org', ${F.ORG}, 'recruiter_starter_monthly', 'active', 'simulated', false, 'wallet', 'PKR', 15000, now() - interval '20 days', now() + interval '10 days')`;
      const upgrade = await checkout(tx, F.RIYA, "org", "recruiter_growth_monthly", "PKR", "simulated", "upgrade");
      const renew = await checkout(tx, F.RIYA, "org", "recruiter_starter_monthly", "PKR", "simulated", "renewPrepaid");
      const yearlySame = await checkout(tx, F.RIYA, "org", "recruiter_starter_yearly", "PKR", "simulated", "yearlyUp");
      await tx`update billing.subscriptions set current_period_end = now() + interval '20 days' where subject_id = ${F.ORG}`;
      const samePlan = await checkout(tx, F.RIYA, "org", "recruiter_starter_monthly", "PKR", "simulated", "samePlan");
      await tx`update billing.subscriptions set plan_id = 'recruiter_growth_monthly' where subject_id = ${F.ORG}`;
      const downgrade = await checkout(tx, F.RIYA, "org", "recruiter_starter_monthly", "PKR", "simulated", "downgrade");
      await tx`update billing.subscriptions set status = 'past_due', plan_id = 'recruiter_starter_monthly' where subject_id = ${F.ORG}`;
      const pastDue = await checkout(tx, F.RIYA, "org", "recruiter_starter_monthly", "PKR", "simulated", "pastDue");
      return { upgrade, renew, yearlySame, samePlan, downgrade, pastDue };
    }));

  it("invoices: numbering (SKL, TEST and -CN series, gapless) and the immutability refusals", () =>
    run("invoices.json", "numbering", ["numbers", "refusals"], async (tx) => {
      const q = { lines: [{ description: "Line", quantity: 1, unit_amount: 1000, amount: 1000 }], subtotal: 1000, tax_lines: [], tax_total: 0, total: 1000, currency: "PKR" as const, draft_reasons: [] };
      const p = parties();
      const billTo = { name: p.subjects.orgs[F.ORG]!.name, address: F.COMPANY.city, province: F.COMPANY.province, ntn: null, domain: F.COMPANY.domain };
      const numberOf = async (id: unknown) => (await tx<{ number: string }[]>`select number from billing.invoices where id = ${String(id)}`)[0]!.number;
      const one = (live: boolean, kind: "invoice" | "credit_note" = "invoice", credits: string | null = null) =>
        val(tx, (sp) => issue(sp, { type: "org", id: F.ORG, kind, purpose: kind === "credit_note" ? "refund" : "hire_fee", quote: kind === "credit_note" ? { ...q, subtotal: -1000, total: -1000, lines: [] } : q, live, status: "issued", credits, billTo }));
      const numbers: unknown[] = [];
      numbers.push(await numberOf(await one(false)), await numberOf(await one(false)), await numberOf(await one(true)));
      const [first] = await tx<{ id: string }[]>`select id::text from billing.invoices where subject_id = ${F.ORG} order by number limit 1`;
      numbers.push(await numberOf(await one(false, "credit_note", first!.id)));
      numbers.push(await numberOf(await one(true)));
      const refusals = {
        change: await step(tx, (sp) => sp`update billing.invoices set total = 1 where id = ${first!.id}`),
        delete: await step(tx, (sp) => sp`delete from billing.invoices where id = ${first!.id}`),
        statusOnly: await step(tx, async (sp) => [...(await sp`update billing.invoices set status = 'void', voided_at = now(), void_reason = 'golden' where id = ${first!.id} returning status`)]),
        creditWithoutTarget: await step(tx, (sp) => issue(sp, { type: "org", id: F.ORG, kind: "credit_note", purpose: "refund", quote: { ...q, subtotal: -1, total: -1, lines: [] }, live: false, status: "issued", billTo })),
      };
      await tx`update billing.config set value = '{"legal_name":"Skilient Golden (Pvt) Ltd","trading_name":"Skilient","ntn":"1234567-8","strn":"32-77-1234-567-89","address":"1 Golden Road, Karachi","email":"","phone":"","bank":{}}' where key = 'billing.company'`;
      numbers.push(await numberOf(await one(true)));
      return { numbers, refusals: { ...refusals, delete: { ...refusals.delete, message: "<refused>" } } };
    }));

  it("events: a paid checkout, a duplicate delivery, an amount mismatch, a gateway mismatch, an unknown session", () =>
    run("events.json", "paid", ["first", "again", "mismatch", "wrongGateway", "orgPaid", "unknownSession"], async (tx) => {
      const p = parties();
      const sessionOf = async (who: string, subject: string, plan: string, k: string) => {
        const o = await checkout(tx, who, subject, plan, "PKR", "simulated", k);
        if (!o.ok) throw new Error(o.message);
        return o.value as C.Opened;
      };
      const deliver = async (gateway: string, eventId: string, type: string, event: Record<string, unknown>, live = false) => {
        const r = await record(tx, gateway, { eventId, type, payload: {}, event, live });
        if (r.duplicate) return { recorded: { duplicate: true }, applied: null };
        return { recorded: { duplicate: false }, applied: await step(tx, (sp) => applyIn(sp, r.id!, p)) };
      };
      const pay = (s: C.Opened, payment: string, extra: Record<string, unknown> = {}) =>
        deliver("simulated", `evt_${payment}`, "payment.succeeded", { session_id: s.session_id, payment_id: payment, amount: s.amount, currency: s.currency, method: "card", saved_method_ref: "pm_golden_card", ...extra });
      const student = await sessionOf(F.AMNA, "user", "student_pro_monthly", "paid-student");
      const org = await sessionOf(F.RIYA, "org", "recruiter_starter_monthly", "paid-org");
      const first = await pay(student, "pay_golden_student");
      const again = await pay(student, "pay_golden_student");
      const mismatch = await deliver("simulated", "evt_mismatch", "payment.succeeded", { session_id: org.session_id, payment_id: "pay_golden_short", amount: 1, currency: "PKR", method: "card" });
      const wrongGateway = await deliver("safepay", "evt_wrong_gw", "payment.succeeded", { session_id: org.session_id, payment_id: "pay_golden_wrong", amount: org.amount, currency: "PKR", method: "card" });
      const orgPaid = await pay(org, "pay_golden_org", { method: "wallet", saved_method_ref: "" });
      const r = await record(tx, "simulated", { eventId: "evt_unknown", type: "payment.succeeded", payload: {}, event: { session_id: F.UNI, payment_id: "pay_x", amount: 1, currency: "PKR" }, live: false });
      const unknownSession = await step(tx, (sp) => applyIn(sp, r.id!, p));
      return { first, again, mismatch, wrongGateway, orgPaid, unknownSession };
    }));

  it("events: failed checkout and renewal, cancelled checkout, a trial converting, an upgrade", () =>
    run("events.json", "failed", ["failedCheckout", "cancelled", "renewalFailed", "secondFail", "trial", "converted", "upgraded"], async (tx) => {
      const p = parties();
      const opened = async (who: string, subject: string, plan: string, k: string) => {
        const o = await checkout(tx, who, subject, plan, "PKR", "simulated", k);
        if (!o.ok) throw new Error(o.message);
        return o.value as C.Opened;
      };
      const deliver = async (gateway: string, eventId: string, type: string, event: Record<string, unknown>) => {
        const r = await record(tx, gateway, { eventId, type, payload: {}, event, live: false });
        return r.duplicate ? { recorded: { duplicate: true }, applied: null } : { recorded: { duplicate: false }, applied: await step(tx, (sp) => applyIn(sp, r.id!, p)) };
      };
      const s = await opened(F.AMNA, "user", "student_pro_monthly", "failed-student");
      const failedCheckout = await deliver("simulated", "evt_fail_checkout", "payment.failed", { session_id: s.session_id, reason: "card_declined" });
      const credits = (await val(tx, (sp) => C.createAddOnCheckout(sp, F.RIYA, F.ORG, true, [], { kind: "contact_credits", quantity: 10, job: null, currency: "PKR", gateway: "simulated", key: F.key("cancel-credits") }))) as C.Opened;
      const cancelled = await deliver("simulated", "evt_cancel", "checkout.cancelled", { session_id: credits.session_id });
      const org = await opened(F.RIYA, "org", "recruiter_starter_monthly", "failed-org");
      await deliver("simulated", "evt_pay_golden_org_first", "payment.succeeded", { session_id: org.session_id, payment_id: "pay_golden_org_first", amount: org.amount, currency: "PKR", method: "card", saved_method_ref: "pm_golden_card" });
      const [sub] = await tx<{ id: string }[]>`select id::text from billing.subscriptions where subject_id = ${F.ORG} and status = 'active'`;
      await tx`update billing.subscriptions set current_period_end = now() - interval '1 minute', current_period_start = now() - interval '30 days' where id = ${sub!.id}`;
      await tick(tx);
      const renewalFailed = await deliver("worker", "charge:golden-renew-1", "payment.failed", { subscription_id: sub!.id, gateway: "simulated", reason: "card_declined" });
      const secondFail = await deliver("worker", "charge:golden-renew-2", "payment.failed", { subscription_id: sub!.id, gateway: "simulated", reason: "card_declined" });
      const trial = await step(tx, async (sp) => (await startTrial(sp, F.BILAL, { role: "student", status: "active" })) !== null);
      const pro = await opened(F.BILAL, "user", "student_pro_yearly", "trial-convert");
      const converted = await deliver("simulated", "evt_pay_golden_trial", "payment.succeeded", { session_id: pro.session_id, payment_id: "pay_golden_trial", amount: pro.amount, currency: "PKR", method: "card", saved_method_ref: "pm_golden_card" });
      const up = await opened(F.RIYA, "org", "recruiter_growth_monthly", "failed-upgrade");
      const upgraded = await deliver("simulated", "evt_up", "payment.succeeded", { session_id: up.session_id, payment_id: "pay_golden_up", amount: up.amount, currency: "PKR", method: "card", saved_method_ref: "pm_up" });
      return { failedCheckout, cancelled, renewalFailed, secondFail, trial, converted, upgraded };
    }));

  const opened = async (tx: Tx, who: string, subject: string, plan: string, k: string) => {
    const o = await checkout(tx, who, subject, plan, "PKR", "simulated", k);
    if (!o.ok) throw new Error(o.message);
    return o.value as C.Opened;
  };
  const deliverer = (tx: Tx) => async (gateway: string, eventId: string, type: string, event: Record<string, unknown>) => {
    const r = await record(tx, gateway, { eventId, type, payload: {}, event, live: false });
    return r.duplicate ? { recorded: { duplicate: true }, applied: null } : { recorded: { duplicate: false }, applied: await step(tx, (sp) => applyIn(sp, r.id!, parties())) };
  };
  const counts = (o: Record<string, number>) => {
    const c = { ...o };
    delete c["published"];
    return c;
  };

  it("events: a renewal charged by the worker; refunds in part and in full; an add-on paid and refunded", () =>
    run("events.json", "refunds", ["renewed", "partial", "full", "nothing", "addOnPaid", "addOnRefund", "unknown"], async (tx) => {
      const deliver = deliverer(tx);
      const org = await opened(tx, F.RIYA, "org", "recruiter_starter_monthly", "refund-org");
      await deliver("simulated", "evt_pay_golden_r1", "payment.succeeded", { session_id: org.session_id, payment_id: "pay_golden_r1", amount: org.amount, currency: "PKR", method: "card", saved_method_ref: "pm_golden_card" });
      const [sub] = await tx<{ id: string }[]>`select id::text from billing.subscriptions where subject_id = ${F.ORG} and status = 'active'`;
      await tx`update billing.subscriptions set current_period_end = now() - interval '1 minute', current_period_start = now() - interval '30 days' where id = ${sub!.id}`;
      await tick(tx);
      const renewed = await deliver("worker", "charge:golden-renew-ok", "payment.succeeded", { subscription_id: sub!.id, gateway: "simulated", payment_id: "pay_golden_r2", amount: 16950, currency: "PKR", method: "card" });
      const partial = await deliver("simulated", "re_golden_1", "payment.refunded", { payment_id: "pay_golden_r2", amount: 1000, currency: "PKR" });
      const full = await deliver("simulated", "re_golden_2", "payment.refunded", { payment_id: "pay_golden_r2" });
      const nothing = await deliver("simulated", "re_golden_3", "payment.refunded", { payment_id: "pay_golden_r2", amount: 5 });
      const credits = (await val(tx, (sp) => C.createAddOnCheckout(sp, F.RIYA, F.ORG, true, [], { kind: "contact_credits", quantity: 10, job: null, currency: "PKR", gateway: "simulated", key: F.key("refund-credits") }))) as C.Opened;
      const addOnPaid = await deliver("simulated", "evt_pay_golden_credits", "payment.succeeded", { session_id: credits.session_id, payment_id: "pay_golden_credits", amount: credits.amount, currency: "PKR", method: "card", saved_method_ref: "pm_golden_card" });
      const addOnRefund = await deliver("simulated", "re_golden_4", "payment.refunded", { payment_id: "pay_golden_credits" });
      const r = await record(tx, "simulated", { eventId: "re_golden_x", type: "payment.refunded", payload: {}, event: { payment_id: "nope" }, live: false });
      const unknown = await step(tx, (sp) => applyIn(sp, r.id!, parties()));
      return { renewed, partial, full, nothing, addOnPaid, addOnRefund, unknown };
    }));

  it("tick: trials, ended periods, grace, retries, licences, reminders", () =>
    run("tick.json", "tick", ["first", "second", "retry", "grace"], async (tx) => {
      const deliver = deliverer(tx);
      await startTrial(tx, F.AMNA, { role: "student", status: "active" });
      await tx`update billing.subscriptions set trial_ends_at = now() - interval '1 minute' where subject_id = ${F.AMNA}`;
      await tx`
        insert into billing.subscriptions (subject_type, subject_id, plan_id, status, gateway, live, payment_method, currency, period_amount, current_period_start, current_period_end) values
          ('user', ${F.BILAL}, 'student_pro_monthly', 'active', 'simulated', false, 'wallet', 'PKR', 399, now() - interval '28 days', now() + interval '2 days'),
          ('org', ${F.ORG}, 'recruiter_starter_monthly', 'active', 'simulated', false, 'card', 'PKR', 15000, now() - interval '31 days', now() - interval '1 hour'),
          ('university', ${F.UNI}, 'uni_basic_yearly', 'active', 'manual', false, 'bank_transfer', 'PKR', 300000, now() - interval '60 days', now() + interval '300 days')`;
      await tx`update billing.subscriptions set saved_method_ref = 'pm_golden' where subject_id = ${F.ORG}`;
      const q = { lines: [{ description: "Basic licence", quantity: 1, unit_amount: 300000, amount: 300000 }], subtotal: 300000, tax_lines: [], tax_total: 0, total: 300000, currency: "PKR" as const, draft_reasons: [] };
      await issue(tx, { type: "university", id: F.UNI, kind: "invoice", purpose: "licence", quote: q, live: false, status: "issued", dueAt: new Date(Date.now() - 20 * 86_400_000), billTo: {} });
      const first = counts(await tick(tx));
      const second = counts(await tick(tx));
      const [sub] = await tx<{ id: string }[]>`select id::text from billing.subscriptions where subject_id = ${F.ORG}`;
      await deliver("worker", "charge:golden-tick-1", "payment.failed", { subscription_id: sub!.id, gateway: "simulated", reason: "card_declined" });
      await tx`update billing.subscriptions set next_retry_at = now() - interval '1 minute' where id = ${sub!.id}`;
      const retry = counts(await tick(tx));
      await deliver("worker", "charge:golden-tick-2", "payment.failed", { subscription_id: sub!.id, gateway: "simulated", reason: "card_declined" });
      await tx`update billing.subscriptions set grace_ends_at = now() - interval '1 minute' where id = ${sub!.id}`;
      const grace = counts(await tick(tx));
      return { first, second, retry, grace };
    }));

  it("invoices: disputing a hiring fee", () =>
    run("invoices.json", "hireFees", ["dispute"], async (tx) => {
      await hireFee(tx, { hire_id: crypto.randomUUID(), org_id: F.ORG, kind: "intern", hired_at: new Date().toISOString() }, {});
      const [f] = await tx<{ id: string }[]>`select id::text from billing.hire_fees where org_id = ${F.ORG}`;
      const as = (who: string, kind: string, reason: string) =>
        step(tx, async (sp) => {
          const s = subjectOf(who, "org", "pay");
          await disputeHireFee(sp, s.id, f!.id, kind, reason);
          return "";
        });
      return {
        dispute: {
          short: await as(F.RIYA, "candidate_withdrew", "short"),
          kind: await as(F.RIYA, "other", "The candidate never started."),
          student: await as(F.AMNA, "candidate_withdrew", "The candidate never started."),
          ok: await as(F.OMAR, "candidate_withdrew", "The candidate never started."),
          again: await as(F.RIYA, "candidate_withdrew", "The candidate never started."),
        },
      };
    }));

  it("account: details, licence requests and sponsorship", () =>
    run("account.json", "details", ["details", "licence", "growth", "again", "ending", "endsAt", "restored", "endDate"], async (tx) => {
      const pay = (who: string, subject: string, body: (sp: Tx, s: { type: Subject; id: string }) => Promise<void>) =>
        step(tx, async (sp) => {
          const s = subjectOf(who, subject, "pay");
          await body(sp, s);
          return "";
        });
      await tx`update billing.details set ntn = null, address = null`;
      const details = {
        org: await pay(F.OMAR, "org", (sp, s) => saveDetails(sp, s.type, s.id, { province: "Punjab", ntn: "7654321-0", address: "2 Golden Street, Lahore" })),
        badProvince: await pay(F.RIYA, "org", (sp, s) => saveDetails(sp, s.type, s.id, { province: "Mars" })),
        uni: await pay(F.UMA, "university", (sp, s) => saveDetails(sp, s.type, s.id, { ntn: "1112223-4", address: "Golden Campus, Karachi" })),
        student: await pay(F.AMNA, "user", (sp, s) => saveDetails(sp, s.type, s.id, {})),
        saved: [
          ...(await tx`select address as billing_address, ntn as billing_ntn, province from billing.details where subject_id = ${F.ORG}`),
          ...(await tx`select address as billing_address, ntn as billing_ntn, province from billing.details where subject_id = ${F.UNI}`),
        ],
      };
      const licence = {
        badLevel: await pay(F.UMA, "university", (sp, s) => requestLicence(sp, F.UMA, s.id, "gold", "")),
        long: await pay(F.UMA, "university", (sp, s) => requestLicence(sp, F.UMA, s.id, "basic", "x".repeat(1001))),
        ok: await pay(F.UMA, "university", (sp, s) => requestLicence(sp, F.UMA, s.id, "campus", "  For all students  ")),
        notOwner: await pay(F.RIYA, "university", (sp, s) => requestLicence(sp, F.RIYA, s.id, "campus", "")),
        tasks: [...(await tx`select kind, subject_type::text, detail - 'by' as detail from billing.tasks where subject_id = ${F.UNI}`)],
      };
      const facts = { claimed: parties().subjects.universities, unis: parties().unis };
      await grant(tx, "university", F.UNI, "uni.plan", "growth");
      await grant(tx, "university", F.UNI, "uni.sponsored_pro", "final_year");
      const growth = await sponsorshipSync(tx, facts);
      const again = await sponsorshipSync(tx, facts);
      await tx`update billing.entitlement_grants set revoked_at = now(), revoked_reason = 'golden downgrade' where subject_id = ${F.UNI} and key = 'uni.sponsored_pro'`;
      const ending = await sponsorshipSync(tx, facts);
      const end = sponsorshipEnd(new Date(), 30);
      const [e] = await tx<{ ok: boolean }[]>`select bool_and(ends_at = ${end.toISOString()}::timestamptz) as ok from billing.entitlement_grants where source = 'sponsorship' and source_id = ${F.UNI}`;
      await grant(tx, "university", F.UNI, "uni.sponsored_pro", "all");
      const restored = await sponsorshipSync(tx, facts);
      return { details, licence, growth, again, ending, endsAt: e!.ok, restored, endDate: `${day(end).slice(0, 2)}:${String(end.getTime() > Date.now() + 30 * 86_400_000)}` };
    }));
});
