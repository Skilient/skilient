/**
 * Replaying the trust goldens (packages/testing/test/trust.golden.test.ts) against the port. The rules, as the earlier
 * services' replays:
 *
 * 1. The same world (packages/testing/test/fixtures/trust-world.ts). Names and usernames come from the fixture as
 *    people's ProfileCards return them; a post's snapshot as content's ReportTargets returns it; staff roles as
 *    identity's StaffRolesOf returns them (staff sign in with two-factor unless the case says otherwise).
 * 2. Each case runs in one transaction that is rolled back; each step in a savepoint, so a refusal leaves the case
 *    going. Rows written in one transaction are moved apart with the recorder's own rule (`apart`): a second each, in
 *    the order they were written. The replay runs as the database owner, so moving them apart is allowed (trust's role
 *    may not change its audit log; the refusal tests check that).
 * 3. Refusals through src/refusals.ts (SQLSTATE and wording, values filled). A signed-out caller refused by the stack's
 *    grants ("permission denied for function …") is the caller gate here: the same SQLSTATE and message.
 * 4. What the recorder read from other services' tables after a trust write (a post removed or restored, a ranking
 *    penalty, a notification) is the event trust published, applied by its owner's rule: moderation.removed and
 *    moderation.restored for content, case.resolved and case.overturned for ranking, and notify's own `build` for the
 *    notices (with trust's NoticeFacts).
 * 5. The stack's functions returned rows; the replay shapes the port's answers as those rows.
 */
import { readFileSync } from "node:fs";
import { join } from "node:path";
import { normalise } from "@skilient/testing";
import { startPostgres, type TestDatabase } from "@skilient/testing/postgres";
import type postgres from "postgres";
import { afterAll, beforeAll, describe, expect, it } from "vitest";
import * as F from "../../../../packages/testing/test/fixtures/trust-world";
import { build, type Facts } from "../../../notify/src/domain/notices";
import { emptyCommunity, emptyCredentials, emptyWork } from "../../../notify/src/ports";
import { requireStaff, type Role } from "../../src/authorize";
import type { Ports, Subject, TargetFact } from "../../src/ports";
import { refusalText, REFUSALS, type RefusalReason } from "../../src/refusals";
import * as A from "../../src/store/appeals";
import { recordEmail, recordSignal, recordVitals } from "../../src/store/alerts";
import { auditExport, auditFilters, auditSearch, type AuditFilter } from "../../src/store/audit";
import * as C from "../../src/store/cases";
import * as CF from "../../src/store/config";
import { excerptOf } from "../../src/store/db";
import * as FB from "../../src/store/feedback";
import { fillDoc } from "../../src/store/fill";
import { inbox } from "../../src/store/inbox";
import * as S from "../../src/store/sanctions";

/** Config keys added after the stack was recorded (billing's beta switch, W12 2026-12-02): not in the recordings. */
const ADDED_AFTER_RECORDING = ["billing.beta", "events.limits", "events.guests", "events.ticket_fee"];
const MIGRATIONS = join(import.meta.dirname, "../../migrations");
const DIR = join(import.meta.dirname, "../../../../packages/testing/test/golden/trust");
const load = (file: string) => JSON.parse(readFileSync(join(DIR, file), "utf8")) as Record<string, unknown>;
type Tx = postgres.TransactionSql;
type Out = { ok: true; value: unknown } | { ok: false; code: string; message: string };

// ---- The outside world, from the fixture ----
const ports = {
  async cards(ids: readonly string[]) {
    return new Map(ids.filter((i) => F.NAME[i]).map((i) => [i, { name: F.NAME[i]!, username: F.USERNAME[i]! }]));
  },
} as unknown as Ports;
const fill = <T>(d: T) => fillDoc(d, ports, null);
const ROLES = (u: string): Role[] => (F.ROLES[u] ? [F.ROLES[u] as Role] : []);
const user = (u: string, aal: "aal1" | "aal2" = F.STAFF.includes(u) ? "aal2" : "aal1") => ({ id: u, aal });
const staffOf = (u: string, role: Role | null, aal?: "aal1" | "aal2") => requireStaff(user(u, aal), ROLES(u), role);
const STAFF_LIST = F.STAFF.map((u) => ({ userId: u, roles: ROLES(u) }));

/** content's ReportTargets for the fixture's posts. */
function postFact(id: string, at: string): TargetFact | null {
  if (id !== F.POST && id !== F.POST_2) return null;
  return {
    type: "post",
    id,
    reportable: true,
    ownerId: F.AMNA,
    authorId: F.AMNA,
    snapshot: { body: id === F.POST ? F.POST_BODY : F.POST_2_BODY, type: "general", audience: "university", author: `$name:${F.AMNA}`, author_username: `$username:${F.AMNA}`, created_at: at, images: 0 },
  };
}

// ---- Steps ----
const ok = (value: unknown): Out => ({ ok: true, value });
const anon = (fn: string): Out => ({ ok: false, code: "42501", message: `permission denied for function ${fn}` });
const row = (fn: string, v: unknown = null) => [{ [fn]: v }];

async function step(tx: Tx, body: (sp: Tx) => Promise<unknown>): Promise<Out> {
  try {
    // As the API sends it: JSON (times as strings).
    const v = await tx.savepoint((sp) => body(sp));
    return ok(v === undefined ? null : JSON.parse(JSON.stringify(v)));
  } catch (e) {
    const err = e as { metadata?: Headers; message?: string };
    const reason = err.metadata?.get?.("x-refusal") as RefusalReason | null | undefined;
    if (reason && reason in REFUSALS) {
      const values = JSON.parse(err.metadata!.get("x-refusal-values") ?? "[]") as (string | number)[];
      return { ok: false, code: REFUSALS[reason].sqlstate, message: refusalText(reason, values) };
    }
    throw e;
  }
}
function must<T>(o: Out): T {
  if (!o.ok) throw new Error(`a step the case depends on was refused: ${o.code} ${o.message}`);
  return o.value as T;
}

async function apart(tx: Tx, table: string, column = "created_at"): Promise<void> {
  await tx.unsafe(
    `with r as (select ctid, row_number() over (order by ctid desc) - 1 as n from ${table} where ${column} = now())
     update ${table} t set ${column} = now() - r.n * interval '1 second' from r where t.ctid = r.ctid`,
  );
}

/** Trust's events of this transaction, oldest first. */
const eventsNow = (tx: Tx, type: string) =>
  tx<{ payload: Record<string, unknown>; subjects: string[] }[]>`select payload, subjects::text[] from platform.events where type = ${type} and txid = pg_current_xact_id() order by seq`.then((r) => [...r]);

/** What notify writes from trust's events (rule 4), as the stack's rows (type, data), sorted by type. */
async function noticesFrom(tx: Tx, userId: string, entityType: string, types: string[]): Promise<{ type: string; data: Record<string, unknown> }[]> {
  const cases = await tx<{ id: string; target_type: string; snapshot: Record<string, unknown> }[]>`select id::text, target_type, snapshot from trust.report_cases`;
  const facts: Facts = {
    comments: new Map(),
    messages: new Map(),
    work: emptyWork(),
    community: emptyCommunity(),
    credentials: emptyCredentials(),
    names: new Map(),
    trust: { cases: new Map(cases.map((c) => [c.id, { targetType: c.target_type, excerpt: excerptOf(c.snapshot, 120) }])), views: new Map() },
  };
  const out: { type: string; data: Record<string, unknown> }[] = [];
  for (const t of types)
    for (const e of await eventsNow(tx, t))
      for (const op of build({ type: t, payload: e.payload, subjects: e.subjects }, facts))
        if (op.op === "notify" && op.user === userId && op.entityType === entityType) out.push({ type: op.type, data: op.data });
  return out.sort((a, b) => a.type.localeCompare(b.type));
}

// ---- The world ----
let pg: TestDatabase;
let db: postgres.Sql;
beforeAll(async () => {
  pg = await startPostgres();
  await pg.service("trust", MIGRATIONS);
  db = pg.admin;
});
afterAll(async () => {
  await pg?.stop();
});

const ROLLBACK = Symbol("rollback");
async function run(file: string, name: string, body: (tx: Tx) => Promise<Record<string, unknown>>): Promise<void> {
  let actual: unknown;
  try {
    await db.begin(async (tx) => {
      actual = await body(tx);
      throw ROLLBACK;
    });
  } catch (e) {
    if (e !== ROLLBACK) throw e;
  }
  const expected = load(file)[name] as Record<string, unknown>;
  const got = normalise(actual) as Record<string, unknown>;
  // Step by step first, so a difference names its step; then the whole case (uuid numbering spans the case).
  expect(Object.keys(got).sort()).toEqual(Object.keys(expected).sort());
  for (const k of Object.keys(expected)) {
    if (process.env["GOLDEN_DEBUG"] && JSON.stringify(normalise(got[k], { uuids: false })) !== JSON.stringify(normalise(expected[k], { uuids: false })))
      console.log(`DIFF ${name}.${k}\n got ${JSON.stringify(normalise(got[k], { uuids: false }))}\n exp ${JSON.stringify(normalise(expected[k], { uuids: false }))}`);
    expect(normalise(got[k], { uuids: false }), `${name}.${k}`).toEqual(normalise(expected[k], { uuids: false }));
  }
  expect(got).toEqual(expected);
}

const filter = (over: Partial<AuditFilter> = {}): AuditFilter => ({ staff: null, action: null, targetType: null, targetId: null, from: null, to: null, before: null, ...over });

// ---- Reports ----
async function submit(tx: Tx, me: string, type: string, target: string, reason: string, detail: string | null, messageIds: string[] = []) {
  if (Array.from(detail ?? "").length > 500) return step(tx, async () => Promise.reject(err("detail_too_long")));
  return step(tx, async (sp) => {
    const [{ now }] = (await sp<{ now: Date }[]>`select now()`) as unknown as [{ now: Date }];
    const fact = type === "post" ? postFact(target, now.toISOString()) : null;
    if (!fact?.reportable) throw err("not_reportable");
    await C.submitReport(sp, { me, type, targetId: target, reason, detail: detail ?? "", messageIds, ownerId: fact.ownerId, snapshot: await fill(fact.snapshot), context: [] });
    return row("submit_report");
  });
}
function err(reason: RefusalReason) {
  return Object.assign(new Error(reason), { metadata: new Headers({ "x-refusal": reason }) });
}
const caseIdOf = async (tx: Tx, target: string) => (await tx<{ id: string }[]>`select id::text from trust.report_cases where target_id = ${target}`)[0]!.id;
async function reportAndRemove(tx: Tx): Promise<string> {
  must(await submit(tx, F.BILAL, "post", F.POST, "spam", F.DETAIL));
  must(await submit(tx, F.CHEN, "post", F.POST, "inappropriate", null));
  await apart(tx, "trust.reports");
  const id = await caseIdOf(tx, F.POST);
  must(await step(tx, (sp) => C.claimCase(sp, F.MONA, id, true)));
  must(await step(tx, (sp) => C.resolveCase(sp, F.MONA, id, "remove", "Selling exam answers", "medium")));
  return id;
}
const claim = (tx: Tx, who: string, id: string, c: boolean) => step(tx, async (sp) => (await C.claimCase(sp, staffOf(who, "moderator"), id, c), row("claim_case")));
const resolve = (tx: Tx, who: string, id: string, action: string, reason: string, severity: string | null) =>
  step(tx, async (sp) => (await C.resolveCase(sp, staffOf(who, "moderator"), id, action, reason, severity ?? ""), row("resolve_case")));
const queue = (tx: Tx, who: string, status: string, aal?: "aal1" | "aal2") => step(tx, async (sp) => fill(await C.opsQueue(sp, staffOf(who, "moderator", aal), status)));
const opsCase = (tx: Tx, who: string, id: string) => step(tx, async (sp) => fill(await C.opsCase(sp, staffOf(who, "moderator"), id)));
const notice = (tx: Tx, who: string, id: string) => step(tx, async (sp) => ((await C.myModerationNotice(sp, who, id)) ? [await C.myModerationNotice(sp, who, id)] : []));

describe("trust goldens replayed: reports", () => {
  it("submit", () =>
    run("reports.json", "submit", async (tx) => {
      const out: Record<string, unknown> = {
        signedOut: anon("submit_report"),
        missing: await submit(tx, F.BILAL, "post", F.MISSING, "spam", null),
        own: await submit(tx, F.AMNA, "post", F.POST, "spam", null),
        tooLong: await submit(tx, F.BILAL, "post", F.POST, "spam", F.LONG_DETAIL),
        messagesOnPost: await submit(tx, F.BILAL, "post", F.POST, "spam", null, [F.MISSING]),
        bilal: await submit(tx, F.BILAL, "post", F.POST, "spam", F.DETAIL),
        again: await submit(tx, F.BILAL, "post", F.POST, "harassment", null),
        chen: await submit(tx, F.CHEN, "post", F.POST, "inappropriate", null),
        tooSoon: await submit(tx, F.CHEN, "post", F.POST_2, "spam", null),
      };
      await apart(tx, "trust.reports");
      const id = await caseIdOf(tx, F.POST);
      out["queueStudent"] = await queue(tx, F.BILAL, "open");
      out["queueNoTwoFactor"] = await queue(tx, F.MONA, "open", "aal1");
      out["queueReviewer"] = await queue(tx, F.TARIQ, "open");
      out["queue"] = await queue(tx, F.MONA, "open");
      out["case"] = await opsCase(tx, F.MONA, id);
      out["caseMissing"] = await opsCase(tx, F.MONA, F.MISSING);
      out["caseOwner"] = await step(tx, (sp) => C.caseOwner(sp, F.MISSING === id ? id : id));
      return out;
    }));

  it("decide", () =>
    run("reports.json", "decide", async (tx) => {
      must(await submit(tx, F.BILAL, "post", F.POST, "spam", F.DETAIL));
      const id = await caseIdOf(tx, F.POST);
      const out: Record<string, unknown> = {
        resolveUnclaimed: await resolve(tx, F.MONA, id, "dismiss", "Not spam", null),
        releaseUnclaimed: await claim(tx, F.MONA, id, false),
        claim: await claim(tx, F.MONA, id, true),
        claimOther: await claim(tx, F.OMAR, id, true),
        resolveOther: await resolve(tx, F.OMAR, id, "dismiss", "Not spam", null),
        shortReason: await resolve(tx, F.MONA, id, "remove", "no", "low"),
        noSeverity: await resolve(tx, F.MONA, id, "remove", "Selling exam answers", null),
        badSeverity: await resolve(tx, F.MONA, id, "remove", "Selling exam answers", "huge"),
        unlistPost: await resolve(tx, F.MONA, id, "unlist", "Selling exam answers", null),
        unknownAction: await resolve(tx, F.MONA, id, "shout", "Selling exam answers", null),
        remove: await resolve(tx, F.MONA, id, "remove", "Selling exam answers", "medium"),
        again: await resolve(tx, F.MONA, id, "dismiss", "Changed my mind", null),
        claimClosed: await claim(tx, F.MONA, id, true),
      };
      out["case"] = await opsCase(tx, F.MONA, id);
      out["resolved"] = await queue(tx, F.MONA, "resolved");
      out["noticeOwner"] = await notice(tx, F.AMNA, id);
      out["noticeOther"] = await notice(tx, F.BILAL, id);
      out["postRemoved"] = ok((await eventsNow(tx, "moderation.removed")).some((e) => e.payload["target_id"] === F.POST));
      out["penalty"] = ok((await eventsNow(tx, "case.resolved")).filter((e) => e.payload["severity"]).map((e) => ({ kind: "penalty", severity: e.payload["severity"] })));
      out["notices"] = ok(await noticesFrom(tx, F.AMNA, "report_case", ["case.resolved"]));
      return out;
    }));

  it("dismiss_warn", () =>
    run("reports.json", "dismiss_warn", async (tx) => {
      must(await submit(tx, F.BILAL, "post", F.POST_2, "misinformation", null));
      const id = await caseIdOf(tx, F.POST_2);
      must(await claim(tx, F.OMAR, id, true));
      const out: Record<string, unknown> = { dismiss: await resolve(tx, F.OMAR, id, "dismiss", "Ordinary club notice", "high") };
      out["afterDismiss"] = await opsCase(tx, F.OMAR, id);
      out["reopen"] = await submit(tx, F.CHEN, "post", F.POST_2, "spam", null);
      must(await claim(tx, F.MONA, id, true));
      out["warn"] = await resolve(tx, F.MONA, id, "warn", "Please keep notices accurate", "low");
      out["afterWarn"] = await opsCase(tx, F.MONA, id);
      out["sanctions"] = ok([...(await tx`select kind, reason, until is null as open_ended from trust.sanctions where case_id = ${id}`)]);
      out["noticeOwner"] = await notice(tx, F.AMNA, id);
      return out;
    }));
});

// ---- Sanctions ----
const exists = (u: string) => F.USERS.includes(u);
const sanction = (tx: Tx, who: string, target: string, kind: string, until: string | null, reason: string, caseId: string | null = null) =>
  step(tx, async (sp) => {
    const me = staffOf(who, "moderator");
    const [{ now }] = (await sp<{ now: Date }[]>`select now()`) as unknown as [{ now: Date }];
    // `until` is the recorder's SQL expression (relative to now()).
    const u = until ? (await sp.unsafe<{ t: Date }[]>(`select ${until} as t`))[0]!.t : null;
    const s = await S.sanctionUser(sp, { me, roles: ROLES(who), userId: target, kind, until: u, reason, caseId, exists: exists(target), now });
    return row("sanction_user", s.id);
  });
const lift = (tx: Tx, who: string, id: string, reason: string) =>
  step(tx, async (sp) => (await S.liftSanction(sp, { me: staffOf(who, null), roles: ROLES(who), id, reason }), row("lift_sanction")));
const restriction = (tx: Tx, who: string) => step(tx, (sp) => S.myRestriction(sp, who));
const sanctionsList = (tx: Tx, who: string, active: boolean) =>
  step(tx, async (sp) => {
    const me = staffOf(who, null);
    const users = ROLES(who).some((r) => r === "moderator" || r === "super_admin");
    const orgs = ROLES(who).some((r) => r === "accounts" || r === "super_admin");
    if (!users && !orgs) throw err("sanctions_role");
    return fill(await S.opsSanctions(sp, me, active, users, orgs));
  });
const find = (tx: Tx, who: string, query: string) =>
  step(tx, async (sp) => {
    staffOf(who, "moderator");
    const q = query.toLowerCase().replace(/^@/, "");
    const u = F.USERS.find((x) => F.EMAIL[x] === q || F.USERNAME[x] === q);
    if (!u) return null;
    return { user_id: u, name: F.NAME[u], username: F.USERNAME[u], email: F.EMAIL[u], active: S.sanctionJson(await S.activeRestriction(sp, u)) };
  });
const days = (n: number) => `now() + interval '${n} days'`;

describe("trust goldens replayed: sanctions", () => {
  it("moderator", () =>
    run("sanctions.json", "moderator", async (tx) => {
      const out: Record<string, unknown> = {
        student: await sanction(tx, F.BILAL, F.AMNA, "warn", null, "Be kind"),
        self: await sanction(tx, F.MONA, F.MONA, "warn", null, "Be kind"),
        missing: await sanction(tx, F.MONA, F.MISSING, "warn", null, "Be kind"),
        shortReason: await sanction(tx, F.MONA, F.AMNA, "warn", null, "no"),
        badKind: await sanction(tx, F.MONA, F.AMNA, "mute", null, "Be kind"),
        warnUntil: await sanction(tx, F.MONA, F.AMNA, "warn", days(1), "Be kind"),
        suspendNoEnd: await sanction(tx, F.MONA, F.AMNA, "suspend", null, "Cool off"),
        suspendTooLong: await sanction(tx, F.MONA, F.AMNA, "suspend", days(F.TOO_LONG_DAYS), "Cool off"),
        ban: await sanction(tx, F.MONA, F.AMNA, "ban", null, "Repeated spam"),
        caseElsewhere: await sanction(tx, F.MONA, F.AMNA, "warn", null, "Be kind", F.MISSING),
        suspend: await sanction(tx, F.MONA, F.AMNA, "suspend", days(F.SUSPEND_DAYS), "Cool off"),
        suspendAgain: await sanction(tx, F.OMAR, F.AMNA, "suspend", days(1), "Cool off more"),
        warn: await sanction(tx, F.OMAR, F.AMNA, "warn", null, "Mind the rules"),
      };
      await apart(tx, "trust.sanctions");
      out["restriction"] = await restriction(tx, F.AMNA);
      out["restrictionOther"] = await restriction(tx, F.BILAL);
      out["active"] = await sanctionsList(tx, F.MONA, true);
      out["recent"] = await sanctionsList(tx, F.OMAR, false);
      out["listReviewer"] = await sanctionsList(tx, F.TARIQ, true);
      out["find"] = await find(tx, F.MONA, F.EMAIL[F.AMNA]!);
      out["findUsername"] = await find(tx, F.MONA, `@${F.USERNAME[F.AMNA]}`);
      const [s] = await tx<{ id: string }[]>`select id::text from trust.sanctions where user_id = ${F.AMNA} and kind = 'suspend'`;
      out["liftReviewer"] = await lift(tx, F.TARIQ, s!.id, "Mistake");
      out["liftShort"] = await lift(tx, F.OMAR, s!.id, "no");
      out["liftMissing"] = await lift(tx, F.OMAR, F.MISSING, "Mistake");
      out["lift"] = await lift(tx, F.OMAR, s!.id, "Mistake");
      out["liftAgain"] = await lift(tx, F.OMAR, s!.id, "Mistake");
      out["restrictionAfter"] = await restriction(tx, F.AMNA);
      out["notices"] = ok(await noticesFrom(tx, F.AMNA, "sanction", ["sanction.changed"]));
      return out;
    }));

  it("ban", () =>
    run("sanctions.json", "ban", async (tx) => {
      const out: Record<string, unknown> = {
        pastEnd: await sanction(tx, F.SARA, F.CHEN, "ban", "now() - interval '1 day'", "Spam ring"),
        ban: await sanction(tx, F.SARA, F.CHEN, "ban", null, "Spam ring"),
        longSuspendSuper: await sanction(tx, F.SARA, F.BILAL, "suspend", days(30), "Spam ring"),
      };
      out["restriction"] = await restriction(tx, F.CHEN);
      const [s] = await tx<{ id: string }[]>`select id::text from trust.sanctions where user_id = ${F.CHEN} and kind = 'ban'`;
      out["liftModerator"] = await lift(tx, F.MONA, s!.id, "Appeal by email");
      out["lift"] = await lift(tx, F.SARA, s!.id, "Appeal by email");
      out["restrictionAfter"] = await restriction(tx, F.CHEN);
      return out;
    }));
});

// ---- Appeals ----
const subjectsOf = async (tx: Tx, userId: string | null, ids: { type: string; id: string }[]): Promise<Subject[]> => A.ownSubjects(tx, { userId, ids });
const submitAppeal = (tx: Tx, who: string, type: string, id: string, body: string, value: (id: string) => unknown = () => row("submit_appeal")) =>
  step(tx, async (sp) => {
    if (!(A.DECISION_TYPES as readonly string[]).includes(type)) throw err("bad_decision_type");
    const [subject] = await subjectsOf(sp, who, [{ type, id }]);
    const [{ now }] = (await sp<{ now: Date }[]>`select now()`) as unknown as [{ now: Date }];
    return value(await A.fileAppeal(sp, { subject: subject ?? null, body, appellant: who, filedBy: null, now }));
  });
const appealsList = (tx: Tx, who: string, open: boolean) => step(tx, async (sp) => fill(await A.opsAppeals(sp, staffOf(who, null), ROLES(who), open, STAFF_LIST)));
const appealCase = (tx: Tx, who: string, id: string) => step(tx, async (sp) => fill(await A.opsAppealCase(sp, staffOf(who, null), ROLES(who), id)));
const claimAppeal = (tx: Tx, who: string, id: string, c: boolean) => step(tx, async (sp) => (await A.claimAppeal(sp, staffOf(who, null), ROLES(who), id, c), row("claim_appeal")));
const decide = (tx: Tx, who: string, id: string, outcome: string, reason: string) =>
  step(tx, async (sp) => (await A.decideAppeal(sp, staffOf(who, null), ROLES(who), id, outcome, reason), row("decide_appeal")));

describe("trust goldens replayed: appeals", () => {
  it("report_case", () =>
    run("appeals.json", "report_case", async (tx) => {
      const caseId = await reportAndRemove(tx);
      must(await sanction(tx, F.OMAR, F.AMNA, "suspend", days(2), "Cool off", caseId));
      await tx`update trust.report_cases set resolved_at = now() - interval '1 second' where id = ${caseId}`;
      const out: Record<string, unknown> = {
        appealable: await step(tx, async (sp) => A.appealable(sp, await subjectsOf(sp, F.AMNA, []), new Date((await sp<{ now: Date }[]>`select now()`)[0]!.now))),
        appealableOther: await step(tx, async (sp) => A.appealable(sp, await subjectsOf(sp, F.BILAL, []), new Date())),
        signedOut: anon("submit_appeal"),
        badType: await submitAppeal(tx, F.AMNA, "venture", caseId, F.APPEAL_BODY),
        short: await submitAppeal(tx, F.AMNA, "report_case", caseId, "sorry"),
        notMine: await submitAppeal(tx, F.BILAL, "report_case", caseId, F.APPEAL_BODY),
        submit: await submitAppeal(tx, F.AMNA, "report_case", caseId, F.APPEAL_BODY, () => [{ filed: true }]),
        again: await submitAppeal(tx, F.AMNA, "report_case", caseId, F.APPEAL_BODY),
      };
      const [a] = await tx<{ id: string }[]>`select id::text from trust.appeals where decision_id = ${caseId}`;
      out["mine"] = await step(tx, (sp) => A.myAppeals(sp, F.AMNA));
      out["queueMona"] = await appealsList(tx, F.MONA, true);
      out["queueReviewer"] = await appealsList(tx, F.TARIQ, true);
      out["caseReviewer"] = await step(tx, async (sp) => [{ ops_appeal_case: await A.opsAppealCase(sp, F.TARIQ, ROLES(F.TARIQ), a!.id) }]);
      out["claimOriginal"] = await claimAppeal(tx, F.MONA, a!.id, true);
      out["decideUnclaimed"] = await decide(tx, F.OMAR, a!.id, "upheld", "Stands");
      out["claim"] = await claimAppeal(tx, F.OMAR, a!.id, true);
      out["badOutcome"] = await decide(tx, F.OMAR, a!.id, "maybe", "Unsure");
      out["shortReason"] = await decide(tx, F.OMAR, a!.id, "overturned", "ok");
      out["overturn"] = await decide(tx, F.OMAR, a!.id, "overturned", "Removed before anyone bought");
      out["decideAgain"] = await decide(tx, F.OMAR, a!.id, "upheld", "Stands");
      out["case"] = await appealCase(tx, F.OMAR, a!.id);
      out["mineAfter"] = await step(tx, (sp) => A.myAppeals(sp, F.AMNA));
      out["postRestored"] = ok((await eventsNow(tx, "moderation.restored")).some((e) => e.payload["target_id"] === F.POST));
      out["penalties"] = ok((await eventsNow(tx, "case.overturned")).some((e) => e.payload["case_id"] === caseId) ? 0 : 1);
      out["restriction"] = await restriction(tx, F.AMNA);
      out["notice"] = ok(await noticesFrom(tx, F.AMNA, "appeal", ["appeal.decided"]));
      return out;
    }));

  it("sanction", () =>
    run("appeals.json", "sanction", async (tx) => {
      const s = must<[{ sanction_user: string }]>(await sanction(tx, F.MONA, F.AMNA, "suspend", days(2), "Cool off"))[0].sanction_user;
      const file = (who: string, reason: string) =>
        step(tx, async (sp) => {
          const me = staffOf(who, null);
          if (Array.from(reason.trim()).length < 3) throw err("give_reason");
          const [subject] = await subjectsOf(sp, null, [{ type: "sanction", id: s }]);
          await A.fileAppeal(sp, { subject: subject!, body: F.APPEAL_BODY, appellant: subject!.ownerId, filedBy: me, now: new Date() });
          return [{ filed: true }];
        });
      const out: Record<string, unknown> = { fileShortReason: await file(F.OMAR, "no"), fileStudent: await file(F.BILAL, "By phone"), file: await file(F.OMAR, "By phone") };
      const [a] = await tx<{ id: string }[]>`select id::text from trust.appeals where decision_id = ${s}`;
      must(await claimAppeal(tx, F.OMAR, a!.id, true));
      out["releaseOther"] = await claimAppeal(tx, F.SARA, a!.id, false);
      out["uphold"] = await decide(tx, F.OMAR, a!.id, "upheld", "The suspension stands");
      out["case"] = await appealCase(tx, F.OMAR, a!.id);
      out["closed"] = await appealsList(tx, F.OMAR, false);
      out["restriction"] = ok((await S.myRestriction(tx, F.AMNA)) !== null);
      return out;
    }));
});

// ---- Feedback ----
describe("trust goldens replayed: feedback", () => {
  it("feedback", () =>
    run("feedback.json", "feedback", async (tx) => {
      const send = (who: string, type: string, body: string, shot: string | null, page: string, device: string) =>
        step(tx, async (sp) => (await FB.submitFeedback(sp, { me: who, type, body, screenshot: shot, screenshotOk: false, page, device, version: "1.0" }), [{ sent: true }]));
      const out: Record<string, unknown> = {
        signedOut: anon("submit_feedback"),
        short: await send(F.BILAL, "bug", "hi", null, "/leaderboard", "desktop"),
        badScreenshot: await send(F.BILAL, "bug", F.FEEDBACK_BODY, `${F.BILAL}/missing.webp`, "/leaderboard", "desktop"),
        submit: await send(F.BILAL, "bug", F.FEEDBACK_BODY, null, "/leaderboard", "desktop"),
        idea: await send(F.CHEN, "idea", "Dark mode for the CV page please", null, "/me/cv", "phone"),
      };
      await apart(tx, "trust.feedback");
      const [f] = await tx<{ id: string }[]>`select id::text from trust.feedback where user_id = ${F.BILAL}`;
      const queue = (who: string, open: boolean) => step(tx, async (sp) => fill(await FB.feedbackQueue(sp, staffOf(who, null), open)));
      const claimF = (who: string, id: string) => step(tx, async (sp) => (await FB.claimFeedback(sp, staffOf(who, null), id, true), row("claim_feedback")));
      const respond = (status: string, reply: string | null) => step(tx, async (sp) => (await FB.respondFeedback(sp, staffOf(F.TARIQ, null), f!.id, status, reply ?? ""), row("respond_feedback")));
      out["mine"] = await step(tx, (sp) => FB.myFeedback(sp, F.BILAL));
      out["queueStudent"] = await queue(F.BILAL, true);
      out["queue"] = await queue(F.TARIQ, true);
      out["respondUnclaimed"] = await respond("planned", null);
      out["claim"] = await claimF(F.TARIQ, f!.id);
      out["claimOther"] = await claimF(F.MONA, f!.id);
      out["claimMissing"] = await claimF(F.MONA, F.MISSING);
      out["case"] = await step(tx, async (sp) => fill(await FB.feedbackCase(sp, staffOf(F.TARIQ, null), f!.id)));
      out["nothing"] = await respond("received", null);
      out["respond"] = await respond("shipped", F.FEEDBACK_REPLY);
      out["mineAfter"] = await step(tx, (sp) => FB.myFeedback(sp, F.BILAL));
      out["closed"] = await queue(F.TARIQ, false);
      out["notice"] = ok(await noticesFrom(tx, F.BILAL, "feedback", ["feedback.updated"]));
      return out;
    }));
});

// ---- Config ----
describe("trust goldens replayed: config", () => {
  it("set", () =>
    run("config.json", "set", async (tx) => {
      const [v] = await tx<{ version: number }[]>`select max(version) as version from trust.config where key = 'societies.limits'`;
      const cur = v!.version;
      const set = (who: string, value: unknown, reason: string, expected: number, key = "societies.limits") =>
        step(tx, async (sp) => [{ version: await CF.setConfig(sp, { me: staffOf(who, "super_admin"), key, value, reason, expected }) }]);
      const out: Record<string, unknown> = {
        moderator: await set(F.MONA, F.SOCIETIES_LIMITS_V2, "Longer review", cur),
        unknown: await set(F.SARA, F.SOCIETIES_LIMITS_V2, "Longer review", cur, "no.such_key"),
        shortReason: await set(F.SARA, F.SOCIETIES_LIMITS_V2, "no", cur),
        stale: await set(F.SARA, F.SOCIETIES_LIMITS_V2, "Longer review", cur - 1 + 7),
        badShape: await set(F.SARA, F.SOCIETIES_LIMITS_BAD, "Longer review", cur),
        extraKey: await set(F.SARA, { ...F.SOCIETIES_LIMITS_V2, extra: 1 }, "Longer review", cur),
        save: await set(F.SARA, F.SOCIETIES_LIMITS_V2, "Longer review", cur),
        same: await set(F.SARA, F.SOCIETIES_LIMITS_V2, "Longer review", cur + 1),
      };
      out["history"] = await step(tx, async (sp) => {
        const { current: _current, ...h } = (await fill(await CF.opsConfigHistory(sp, "societies.limits"))) as Record<string, unknown>;
        return h;
      });
      out["historyMissing"] = await step(tx, async (sp) => [{ ops_config_history: await CF.opsConfigHistory(sp, "no.such_key") }]);
      out["keysStudent"] = await step(tx, async () => (staffOf(F.BILAL, null), []));
      out["keys"] = await step(tx, async (sp) =>
        (await CF.opsConfigKeys(sp))
          .filter((k) => !ADDED_AFTER_RECORDING.includes(String(k["key"])))
          .map((k) => ({ key: k["key"], area: k["area"], description: k["description"], applies: k["applies"] }))
          .sort((a, b) => String(a.key).localeCompare(String(b.key))),
      );
      out["schemas"] = ok(
        Object.fromEntries(
          (await tx<{ key: string; schema: unknown }[]>`select key, schema from trust.config_keys order by key`).filter((r) => !ADDED_AFTER_RECORDING.includes(r.key)).map((r) => [r.key, r.schema]),
        ),
      );
      return out;
    }));
});

// ---- Audit and inbox ----
describe("trust goldens replayed: audit and inbox", () => {
  it("audit", () =>
    run("audit.json", "audit", async (tx) => {
      const caseId = await reportAndRemove(tx);
      must(await sanction(tx, F.OMAR, F.AMNA, "warn", null, "Mind the rules"));
      await apart(tx, "trust.audit_log");
      const search = (who: string, f: Partial<AuditFilter>, limit = 50) => step(tx, async (sp) => fill(await auditSearch(sp, filter(f), (staffOf(who, null), limit))));
      const [{ now }] = (await tx<{ now: Date }[]>`select now()`) as unknown as [{ now: Date }];
      const from = new Date(now.getTime() - 60_000).toISOString();
      const out: Record<string, unknown> = {
        student: await search(F.BILAL, {}),
        all: await search(F.TARIQ, {}),
        byAction: await search(F.TARIQ, { action: "report.remove" }),
        byStaff: await search(F.TARIQ, { staff: F.OMAR }),
        byTarget: await search(F.TARIQ, { targetType: "report_case", targetId: caseId }),
        limited: await search(F.TARIQ, {}, 1),
        filters: await step(tx, async (sp) =>
          (((await fill(await auditFilters(sp)))["staff"] as { id: string; name: string | null }[]) ?? [])
            .map((s) => ({ id: s.id, name: s.name ?? "Former staff" }))
            .sort((a, b) => a.name.localeCompare(b.name)),
        ),
        exportModerator: await step(tx, (sp) => auditExport(sp, staffOf(F.MONA, "super_admin"), "Quarterly review", filter())),
        exportShort: await step(tx, (sp) => auditExport(sp, staffOf(F.SARA, "super_admin"), "no", filter())),
        export: await step(tx, async (sp) => (await auditExport(sp, staffOf(F.SARA, "super_admin"), "Quarterly review", filter({ action: "report.remove", from }))).length),
      };
      out["exportAudited"] = ok([...(await tx`select action, target_type, target_id, reason, before, after from trust.audit_log where action = 'audit.export'`)]);
      return out;
    }));

  it("inbox", () =>
    run("inbox.json", "inbox", async (tx) => {
      must(await submit(tx, F.BILAL, "post", F.POST, "spam", null));
      must(await step(tx, (sp) => FB.submitFeedback(sp, { me: F.CHEN, type: "bug", body: F.FEEDBACK_BODY, screenshot: null, screenshotOk: false, page: "/feed", device: "desktop", version: "1.0" })));
      const id = await caseIdOf(tx, F.POST);
      must(await claim(tx, F.MONA, id, true));
      await tx`update trust.report_cases set opened_at = now() - interval '30 hours' where id = ${id}`;
      await tx`update trust.feedback set created_at = now() - interval '2 hours' where user_id = ${F.CHEN}`;
      const box = (who: string, queue = "", aal?: "aal1" | "aal2") =>
        step(tx, async (sp) => {
          const me = staffOf(who, null, aal);
          const roles = ROLES(who);
          const has = (r: Role) => roles.includes(r) || roles.includes("super_admin");
          const deciders = (["moderator", "trust_reviewer", "accounts", "super_admin"] as Role[]).filter(has);
          return fill(await inbox(sp, { me, moderator: has("moderator"), deciders, others: [], queue }));
        });
      return {
        student: await box(F.BILAL),
        noTwoFactor: await box(F.MONA, "", "aal1"),
        moderator: await box(F.MONA),
        moderatorOther: await box(F.OMAR),
        reviewerReports: await box(F.TARIQ, "reports"),
        feedbackOnly: await box(F.TARIQ, "feedback"),
      };
    }));
});

// ---- Signals ----
describe("trust goldens replayed: signals", () => {
  it("vitals", () =>
    run("signals.json", "vitals", async (tx) => {
      const vitals = (route: string, metrics: string) => step(tx, async (sp) => (await recordVitals(sp, route, JSON.parse(metrics)), row("record_web_vitals")));
      const email = (kind: string) => step(tx, async (sp) => (await recordEmail(sp, "ab".repeat(32), kind), row("record_brevo_email_signal")));
      const out: Record<string, unknown> = {
        badRoute: await vitals("feed", '{"LCP": 1200}'),
        badMetric: await vitals("/feed", '{"FID": 12}'),
        badValue: await vitals("/feed", '{"LCP": -1}'),
        notNumber: await vitals("/feed", '{"LCP": "fast"}'),
        ok: await vitals("/feed", '{"LCP": 1200, "INP": 80, "CLS": 0.02}'),
        signalAnon: anon("record_service_signal"),
        signal: await step(tx, async (sp) => (await recordSignal(sp, "github_headroom", 0.5), row("record_service_signal"))),
        emailBad: await email("email_opened"),
        email: await email("email_bounced"),
        emailAgain: await email("email_bounced"),
      };
      out["vitals"] = ok([...(await tx`select route, metric, value::float as value from trust.web_vitals where route = '/feed' order by metric`)]);
      out["signals"] = ok([...(await tx`select kind, value::float as value from trust.service_signals where created_at = now() order by kind`)]);
      return out;
    }));
});
