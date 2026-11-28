/**
 * Trust golden recordings (W10). Records what the current stack (local Supabase) returns for the ported trust
 * functions, so the trust service can be held to the same results. The sheet is docs/azure/trust-function-bins.md;
 * the world is test/fixtures/trust-world.ts.
 *
 *   GOLDEN_STACK_DB_URL=postgresql://postgres:postgres@127.0.0.1:54322/postgres GOLDEN_RECORD=1 pnpm exec vitest run test/trust.golden.test.ts
 *
 * Without GOLDEN_RECORD it compares the stack with the files. Without GOLDEN_STACK_DB_URL the file is skipped. Every
 * case runs in its own transaction that is rolled back. Rows written in one transaction share a timestamp, so rows
 * that a read orders by time are moved apart as the owner, in the order they were written (`apart`). Every step a
 * later one depends on checks it worked (`ok`), and private helpers run as the owner, so no step is recorded without
 * reaching the stack. Generated ids and times are recorded as their type (normalised).
 */
import { join } from "node:path";
import type postgres from "postgres";
import { describe, expect, it } from "vitest";
import { actAs, assertLocalStack, attempt, callCurrentStackSql, golden, type SqlOutcome, type StackActor } from "../src/golden";
import * as F from "./fixtures/trust-world";

const DB = process.env["GOLDEN_STACK_DB_URL"];
if (DB !== undefined) assertLocalStack(DB);
const DIR = join(import.meta.dirname, "golden", "trust");

type Tx = postgres.TransactionSql;
const OWNER: StackActor = { role: "postgres" };
const ANON: StackActor = { role: "anon", claims: { role: "anon" } };
const as = (user: string, aal: "aal1" | "aal2" = F.STAFF.includes(user) ? "aal2" : "aal1"): StackActor => ({
  role: "authenticated",
  claims: { sub: user, role: "authenticated", aal, email: F.EMAIL[user] },
});

async function seed(tx: Tx): Promise<void> {
  const u = F.UNIVERSITY;
  await tx.unsafe(`insert into public.universities (id, name, slug, live_at) values ($1, $2, $3, now() - interval '1 day')`, [u.id, u.name, u.slug]);
  await tx.unsafe(`insert into public.university_domains (university_id, domain, kind, source) values ($1, $2, 'both', 'ops')`, [u.id, u.domain]);
  for (const id of F.USERS) {
    await tx.unsafe(
      `insert into auth.users (instance_id, id, aud, role, email, encrypted_password, email_confirmed_at, raw_app_meta_data, raw_user_meta_data, created_at, updated_at)
       values ('00000000-0000-0000-0000-000000000000', $1, 'authenticated', 'authenticated', $2, '', now() - interval '30 days',
               '{"provider":"email","providers":["email"]}'::jsonb, $3::text::jsonb, now() - interval '30 days', now())`,
      [id, F.EMAIL[id]!, JSON.stringify({ full_name: F.NAME[id] })],
    );
    await tx.unsafe(`update public.profiles set username = $2, department = 'Computer Science', graduation_year = 2027, onboarding_complete = true, visibility = 'global' where user_id = $1`, [
      id,
      F.USERNAME[id]!,
    ]);
    await tx.unsafe(`update public.onboarding_state set step = 6, completed_at = now() where user_id = $1`, [id]);
  }
  for (const id of F.STAFF) await tx.unsafe(`insert into public.staff_roles (user_id, role) values ($1, $2::public.staff_role)`, [id, F.ROLES[id]!]);
  await tx.unsafe(`insert into public.posts (id, author_id, university_id, audience, type, body) values ($1, $2, $3, 'university', 'general', $4)`, [F.POST, F.AMNA, F.UNI, F.POST_BODY]);
  await tx.unsafe(`insert into public.posts (id, author_id, university_id, audience, type, body) values ($1, $2, $3, 'university', 'general', $4)`, [F.POST_2, F.AMNA, F.UNI, F.POST_2_BODY]);
}

/** One step as an actor, in a savepoint: its rows, or the SQLSTATE and message it was refused with. */
async function step<T = unknown>(tx: Tx, actor: StackActor, sql: string, args: unknown[] = []): Promise<SqlOutcome<T>> {
  return attempt(tx, async (sp) => {
    await actAs(sp, actor);
    const rows = await sp.unsafe(sql, args as never[]);
    await actAs(sp, OWNER);
    return rows as unknown as T;
  });
}
function ok<T>(o: SqlOutcome<T>): T {
  if (!o.ok) throw new Error(`a step the case depends on was refused: ${o.code} ${o.message}`);
  return o.value;
}
/** The single value of a one-row, one-column step (refusals unchanged). */
async function one(tx: Tx, actor: StackActor, sql: string, args: unknown[] = []): Promise<SqlOutcome<unknown>> {
  const r = await step<Record<string, unknown>[]>(tx, actor, sql, args);
  return r.ok ? { ok: true, value: Object.values(r.value[0] ?? {})[0] ?? null } : r;
}

/**
 * Rows of `table` stamped with this transaction's now() move a second apart, in the order they were written, the
 * newest staying at now(). Append-only triggers are off for the update (owner only, rolled back with the case).
 */
async function apart(tx: Tx, table: string, column = "created_at"): Promise<void> {
  await tx.unsafe(`set local session_replication_role = replica`);
  await tx.unsafe(
    `with r as (select ctid, row_number() over (order by ctid desc) - 1 as n from ${table} where ${column} = now())
     update ${table} t set ${column} = now() - r.n * interval '1 second' from r where t.ctid = r.ctid`,
  );
  await tx.unsafe(`set local session_replication_role = origin`);
}

/** Bilal reports Amna's post, Chen too; Mona claims and removes it with a medium severity. */
async function reportAndRemove(tx: Tx): Promise<string> {
  ok(await step(tx, as(F.BILAL), `select public.submit_report('post', $1, 'spam', $2)`, [F.POST, F.DETAIL]));
  ok(await step(tx, as(F.CHEN), `select public.submit_report('post', $1, 'inappropriate', null)`, [F.POST]));
  await apart(tx, "public.reports");
  const [c] = ok(await step<{ id: string }[]>(tx, OWNER, `select id::text from public.report_cases where target_id = $1`, [F.POST]));
  ok(await step(tx, as(F.MONA), `select public.claim_case($1, true)`, [c!.id]));
  ok(await step(tx, as(F.MONA), `select public.resolve_case($1, 'remove', 'Selling exam answers', 'medium')`, [c!.id]));
  return c!.id;
}

async function run(name: string, file: string, body: (tx: Tx) => Promise<unknown>): Promise<void> {
  const out = await callCurrentStackSql(DB!, async (tx) => {
    await seed(tx);
    return body(tx);
  });
  if (!out.ok) throw new Error(`case ${name} failed on the stack: ${out.code} ${out.message}`);
  const r = golden(join(DIR, file), name, out.value);
  if (r.status === "differs") expect(r.actual).toEqual(r.expected);
}

describe.skipIf(!DB)("trust goldens on the current stack: reports", () => {
  it("submit_report: refusals, two reporters, the queue and the case for moderators with two-factor", () =>
    run("submit", "reports.json", async (tx) => {
      const out: Record<string, unknown> = {
        signedOut: await step(tx, ANON, `select public.submit_report('post', $1, 'spam', null)`, [F.POST]),
        missing: await step(tx, as(F.BILAL), `select public.submit_report('post', $1, 'spam', null)`, [F.MISSING]),
        own: await step(tx, as(F.AMNA), `select public.submit_report('post', $1, 'spam', null)`, [F.POST]),
        tooLong: await step(tx, as(F.BILAL), `select public.submit_report('post', $1, 'spam', $2)`, [F.POST, F.LONG_DETAIL]),
        messagesOnPost: await step(tx, as(F.BILAL), `select public.submit_report('post', $1, 'spam', null, array[$2::uuid])`, [F.POST, F.MISSING]),
        bilal: await step(tx, as(F.BILAL), `select public.submit_report('post', $1, 'spam', $2)`, [F.POST, F.DETAIL]),
        again: await step(tx, as(F.BILAL), `select public.submit_report('post', $1, 'harassment', null)`, [F.POST]),
        chen: await step(tx, as(F.CHEN), `select public.submit_report('post', $1, 'inappropriate', null)`, [F.POST]),
        tooSoon: await step(tx, as(F.CHEN), `select public.submit_report('post', $1, 'spam', null)`, [F.POST_2]),
      };
      await apart(tx, "public.reports");
      const [c] = ok(await step<{ id: string }[]>(tx, OWNER, `select id::text from public.report_cases where target_id = $1`, [F.POST]));
      out["queueStudent"] = await step(tx, as(F.BILAL), `select * from public.ops_queue('open')`);
      out["queueNoTwoFactor"] = await step(tx, as(F.MONA, "aal1"), `select * from public.ops_queue('open')`);
      out["queueReviewer"] = await step(tx, as(F.TARIQ), `select * from public.ops_queue('open')`);
      out["queue"] = await step(tx, as(F.MONA), `select * from public.ops_queue('open')`);
      out["case"] = await one(tx, as(F.MONA), `select public.ops_case($1)`, [c!.id]);
      out["caseMissing"] = await one(tx, as(F.MONA), `select public.ops_case($1)`, [F.MISSING]);
      out["caseOwner"] = await one(tx, as(F.MONA), `select public.ops_case_owner($1)::text`, [c!.id]);
      return out;
    }));

  it("claim_case and resolve_case: claim rules, reasons, severities, removal, the owner's notice", () =>
    run("decide", "reports.json", async (tx) => {
      ok(await step(tx, as(F.BILAL), `select public.submit_report('post', $1, 'spam', $2)`, [F.POST, F.DETAIL]));
      const [c] = ok(await step<{ id: string }[]>(tx, OWNER, `select id::text from public.report_cases where target_id = $1`, [F.POST]));
      const id = c!.id;
      const out: Record<string, unknown> = {
        resolveUnclaimed: await step(tx, as(F.MONA), `select public.resolve_case($1, 'dismiss', 'Not spam', null)`, [id]),
        releaseUnclaimed: await step(tx, as(F.MONA), `select public.claim_case($1, false)`, [id]),
        claim: await step(tx, as(F.MONA), `select public.claim_case($1, true)`, [id]),
        claimOther: await step(tx, as(F.OMAR), `select public.claim_case($1, true)`, [id]),
        resolveOther: await step(tx, as(F.OMAR), `select public.resolve_case($1, 'dismiss', 'Not spam', null)`, [id]),
        shortReason: await step(tx, as(F.MONA), `select public.resolve_case($1, 'remove', 'no', 'low')`, [id]),
        noSeverity: await step(tx, as(F.MONA), `select public.resolve_case($1, 'remove', 'Selling exam answers', null)`, [id]),
        badSeverity: await step(tx, as(F.MONA), `select public.resolve_case($1, 'remove', 'Selling exam answers', 'huge')`, [id]),
        unlistPost: await step(tx, as(F.MONA), `select public.resolve_case($1, 'unlist', 'Selling exam answers', null)`, [id]),
        unknownAction: await step(tx, as(F.MONA), `select public.resolve_case($1, 'shout', 'Selling exam answers', null)`, [id]),
        remove: await step(tx, as(F.MONA), `select public.resolve_case($1, 'remove', 'Selling exam answers', 'medium')`, [id]),
        again: await step(tx, as(F.MONA), `select public.resolve_case($1, 'dismiss', 'Changed my mind', null)`, [id]),
        claimClosed: await step(tx, as(F.MONA), `select public.claim_case($1, true)`, [id]),
      };
      out["case"] = await one(tx, as(F.MONA), `select public.ops_case($1)`, [id]);
      out["resolved"] = await step(tx, as(F.MONA), `select * from public.ops_queue('resolved')`);
      out["noticeOwner"] = await step(tx, as(F.AMNA), `select * from public.my_moderation_notice($1)`, [id]);
      out["noticeOther"] = await step(tx, as(F.BILAL), `select * from public.my_moderation_notice($1)`, [id]);
      out["postRemoved"] = await one(tx, OWNER, `select removed_at is not null from public.posts where id = $1`, [F.POST]);
      out["penalty"] = await step(tx, OWNER, `select kind, severity from public.ranking_adjustments where case_id = $1`, [id]);
      out["notices"] = await step(tx, OWNER, `select type, data from public.notifications where user_id = $1 and entity_type = 'report_case' order by type`, [F.AMNA]);
      return out;
    }));

  it("dismiss and warn: a dismissed case, a warning with a sanction row, a report reopening a closed case", () =>
    run("dismiss_warn", "reports.json", async (tx) => {
      ok(await step(tx, as(F.BILAL), `select public.submit_report('post', $1, 'misinformation', null)`, [F.POST_2]));
      const [c] = ok(await step<{ id: string }[]>(tx, OWNER, `select id::text from public.report_cases where target_id = $1`, [F.POST_2]));
      ok(await step(tx, as(F.OMAR), `select public.claim_case($1, true)`, [c!.id]));
      const out: Record<string, unknown> = {
        dismiss: await step(tx, as(F.OMAR), `select public.resolve_case($1, 'dismiss', 'Ordinary club notice', 'high')`, [c!.id]),
      };
      out["afterDismiss"] = await one(tx, as(F.OMAR), `select public.ops_case($1)`, [c!.id]);
      out["reopen"] = await step(tx, as(F.CHEN), `select public.submit_report('post', $1, 'spam', null)`, [F.POST_2]);
      ok(await step(tx, as(F.MONA), `select public.claim_case($1, true)`, [c!.id]));
      out["warn"] = await step(tx, as(F.MONA), `select public.resolve_case($1, 'warn', 'Please keep notices accurate', 'low')`, [c!.id]);
      out["afterWarn"] = await one(tx, as(F.MONA), `select public.ops_case($1)`, [c!.id]);
      out["sanctions"] = await step(tx, OWNER, `select kind, reason, until is null as open_ended from public.sanctions where case_id = $1`, [c!.id]);
      out["noticeOwner"] = await step(tx, as(F.AMNA), `select * from public.my_moderation_notice($1)`, [c!.id]);
      return out;
    }));
});

describe.skipIf(!DB)("trust goldens on the current stack: sanctions", () => {
  it("sanction_user and lift_sanction: moderator limits, one restriction at a time, my_restriction, the list", () =>
    run("moderator", "sanctions.json", async (tx) => {
      const days = (n: number) => `now() + interval '${n} days'`;
      const out: Record<string, unknown> = {
        student: await step(tx, as(F.BILAL), `select public.sanction_user($1, 'warn', null, 'Be kind')`, [F.AMNA]),
        self: await step(tx, as(F.MONA), `select public.sanction_user($1, 'warn', null, 'Be kind')`, [F.MONA]),
        missing: await step(tx, as(F.MONA), `select public.sanction_user($1, 'warn', null, 'Be kind')`, [F.MISSING]),
        shortReason: await step(tx, as(F.MONA), `select public.sanction_user($1, 'warn', null, 'no')`, [F.AMNA]),
        badKind: await step(tx, as(F.MONA), `select public.sanction_user($1, 'mute', null, 'Be kind')`, [F.AMNA]),
        warnUntil: await step(tx, as(F.MONA), `select public.sanction_user($1, 'warn', ${days(1)}, 'Be kind')`, [F.AMNA]),
        suspendNoEnd: await step(tx, as(F.MONA), `select public.sanction_user($1, 'suspend', null, 'Cool off')`, [F.AMNA]),
        suspendTooLong: await step(tx, as(F.MONA), `select public.sanction_user($1, 'suspend', ${days(F.TOO_LONG_DAYS)}, 'Cool off')`, [F.AMNA]),
        ban: await step(tx, as(F.MONA), `select public.sanction_user($1, 'ban', null, 'Repeated spam')`, [F.AMNA]),
        caseElsewhere: await step(tx, as(F.MONA), `select public.sanction_user($1, 'warn', null, 'Be kind', $2)`, [F.AMNA, F.MISSING]),
        suspend: await step(tx, as(F.MONA), `select public.sanction_user($1, 'suspend', ${days(F.SUSPEND_DAYS)}, 'Cool off')`, [F.AMNA]),
        suspendAgain: await step(tx, as(F.OMAR), `select public.sanction_user($1, 'suspend', ${days(1)}, 'Cool off more')`, [F.AMNA]),
        warn: await step(tx, as(F.OMAR), `select public.sanction_user($1, 'warn', null, 'Mind the rules')`, [F.AMNA]),
      };
      await apart(tx, "public.sanctions");
      out["restriction"] = await one(tx, as(F.AMNA), `select public.my_restriction()`);
      out["restrictionOther"] = await one(tx, as(F.BILAL), `select public.my_restriction()`);
      out["active"] = await one(tx, as(F.MONA), `select public.ops_sanctions(true)`);
      out["recent"] = await one(tx, as(F.OMAR), `select public.ops_sanctions(false)`);
      out["listReviewer"] = await one(tx, as(F.TARIQ), `select public.ops_sanctions(true)`);
      out["find"] = await one(tx, as(F.MONA), `select public.ops_find_account($1)`, [F.EMAIL[F.AMNA]]);
      out["findUsername"] = await one(tx, as(F.MONA), `select public.ops_find_account($1)`, [`@${F.USERNAME[F.AMNA]}`]);
      const [s] = ok(await step<{ id: string }[]>(tx, OWNER, `select id::text from public.sanctions where user_id = $1 and kind = 'suspend'`, [F.AMNA]));
      out["liftReviewer"] = await step(tx, as(F.TARIQ), `select public.lift_sanction($1, 'Mistake')`, [s!.id]);
      out["liftShort"] = await step(tx, as(F.OMAR), `select public.lift_sanction($1, 'no')`, [s!.id]);
      out["liftMissing"] = await step(tx, as(F.OMAR), `select public.lift_sanction($1, 'Mistake')`, [F.MISSING]);
      out["lift"] = await step(tx, as(F.OMAR), `select public.lift_sanction($1, 'Mistake')`, [s!.id]);
      out["liftAgain"] = await step(tx, as(F.OMAR), `select public.lift_sanction($1, 'Mistake')`, [s!.id]);
      out["restrictionAfter"] = await one(tx, as(F.AMNA), `select public.my_restriction()`);
      out["notices"] = await step(tx, OWNER, `select type, data from public.notifications where user_id = $1 and entity_type = 'sanction' order by type`, [F.AMNA]);
      return out;
    }));

  it("bans: super admins only, permanent or dated, lifted by a super admin only", () =>
    run("ban", "sanctions.json", async (tx) => {
      const out: Record<string, unknown> = {
        pastEnd: await step(tx, as(F.SARA), `select public.sanction_user($1, 'ban', now() - interval '1 day', 'Spam ring')`, [F.CHEN]),
        ban: await step(tx, as(F.SARA), `select public.sanction_user($1, 'ban', null, 'Spam ring')`, [F.CHEN]),
        longSuspendSuper: await step(tx, as(F.SARA), `select public.sanction_user($1, 'suspend', now() + interval '30 days', 'Spam ring')`, [F.BILAL]),
      };
      out["restriction"] = await one(tx, as(F.CHEN), `select public.my_restriction()`);
      const [s] = ok(await step<{ id: string }[]>(tx, OWNER, `select id::text from public.sanctions where user_id = $1 and kind = 'ban'`, [F.CHEN]));
      out["liftModerator"] = await step(tx, as(F.MONA), `select public.lift_sanction($1, 'Appeal by email')`, [s!.id]);
      out["lift"] = await step(tx, as(F.SARA), `select public.lift_sanction($1, 'Appeal by email')`, [s!.id]);
      out["restrictionAfter"] = await one(tx, as(F.CHEN), `select public.my_restriction()`);
      return out;
    }));
});

describe.skipIf(!DB)("trust goldens on the current stack: appeals", () => {
  it("my_appealable, submit_appeal, the staff queue, the original decider kept out, overturned", () =>
    run("report_case", "appeals.json", async (tx) => {
      const caseId = await reportAndRemove(tx);
      ok(await step(tx, as(F.OMAR), `select public.sanction_user($1, 'suspend', now() + interval '2 days', 'Cool off', $2)`, [F.AMNA, caseId]));
      // The case was decided before the suspension (my_appealable orders by when each was decided).
      await tx.unsafe(`update public.report_cases set resolved_at = now() - interval '1 second' where id = $1`, [caseId]);
      const out: Record<string, unknown> = {
        appealable: await one(tx, as(F.AMNA), `select public.my_appealable()`),
        appealableOther: await one(tx, as(F.BILAL), `select public.my_appealable()`),
        signedOut: await step(tx, ANON, `select public.submit_appeal('report_case', $1, $2)`, [caseId, F.APPEAL_BODY]),
        badType: await step(tx, as(F.AMNA), `select public.submit_appeal('venture', $1, $2)`, [caseId, F.APPEAL_BODY]),
        short: await step(tx, as(F.AMNA), `select public.submit_appeal('report_case', $1, 'sorry')`, [caseId]),
        notMine: await step(tx, as(F.BILAL), `select public.submit_appeal('report_case', $1, $2)`, [caseId, F.APPEAL_BODY]),
        submit: await step(tx, as(F.AMNA), `select public.submit_appeal('report_case', $1, $2) is not null as filed`, [caseId, F.APPEAL_BODY]),
        again: await step(tx, as(F.AMNA), `select public.submit_appeal('report_case', $1, $2)`, [caseId, F.APPEAL_BODY]),
      };
      const [a] = ok(await step<{ id: string }[]>(tx, OWNER, `select id::text from public.appeals where decision_id = $1`, [caseId]));
      out["mine"] = await one(tx, as(F.AMNA), `select public.my_appeals()`);
      out["queueMona"] = await one(tx, as(F.MONA), `select public.ops_appeals(true)`);
      out["queueReviewer"] = await one(tx, as(F.TARIQ), `select public.ops_appeals(true)`);
      out["caseReviewer"] = await step(tx, as(F.TARIQ), `select public.ops_appeal_case($1)`, [a!.id]);
      out["claimOriginal"] = await step(tx, as(F.MONA), `select public.claim_appeal($1, true)`, [a!.id]);
      out["decideUnclaimed"] = await step(tx, as(F.OMAR), `select public.decide_appeal($1, 'upheld', 'Stands')`, [a!.id]);
      out["claim"] = await step(tx, as(F.OMAR), `select public.claim_appeal($1, true)`, [a!.id]);
      out["badOutcome"] = await step(tx, as(F.OMAR), `select public.decide_appeal($1, 'maybe', 'Unsure')`, [a!.id]);
      out["shortReason"] = await step(tx, as(F.OMAR), `select public.decide_appeal($1, 'overturned', 'ok')`, [a!.id]);
      out["overturn"] = await step(tx, as(F.OMAR), `select public.decide_appeal($1, 'overturned', 'Removed before anyone bought')`, [a!.id]);
      out["decideAgain"] = await step(tx, as(F.OMAR), `select public.decide_appeal($1, 'upheld', 'Stands')`, [a!.id]);
      out["case"] = await one(tx, as(F.OMAR), `select public.ops_appeal_case($1)`, [a!.id]);
      out["mineAfter"] = await one(tx, as(F.AMNA), `select public.my_appeals()`);
      out["postRestored"] = await one(tx, OWNER, `select removed_at is null from public.posts where id = $1`, [F.POST]);
      out["penalties"] = await one(tx, OWNER, `select count(*)::int from public.ranking_adjustments where case_id = $1`, [caseId]);
      out["restriction"] = await one(tx, as(F.AMNA), `select public.my_restriction()`);
      out["notice"] = await step(tx, OWNER, `select type, data from public.notifications where user_id = $1 and type = 'appeal_decided'`, [F.AMNA]);
      return out;
    }));

  it("a sanction appeal filed by staff for the user, upheld", () =>
    run("sanction", "appeals.json", async (tx) => {
      const [s] = ok(await step<{ id: string }[]>(tx, as(F.MONA), `select public.sanction_user($1, 'suspend', now() + interval '2 days', 'Cool off')::text as id`, [F.AMNA]));
      const out: Record<string, unknown> = {
        fileShortReason: await step(tx, as(F.OMAR), `select public.ops_file_appeal('sanction', $1, $2, 'no')`, [s!.id, F.APPEAL_BODY]),
        fileStudent: await step(tx, as(F.BILAL), `select public.ops_file_appeal('sanction', $1, $2, 'By phone')`, [s!.id, F.APPEAL_BODY]),
        file: await step(tx, as(F.OMAR), `select public.ops_file_appeal('sanction', $1, $2, 'By phone') is not null as filed`, [s!.id, F.APPEAL_BODY]),
      };
      const [a] = ok(await step<{ id: string }[]>(tx, OWNER, `select id::text from public.appeals where decision_id = $1`, [s!.id]));
      ok(await step(tx, as(F.OMAR), `select public.claim_appeal($1, true)`, [a!.id]));
      out["releaseOther"] = await step(tx, as(F.SARA), `select public.claim_appeal($1, false)`, [a!.id]);
      out["uphold"] = await step(tx, as(F.OMAR), `select public.decide_appeal($1, 'upheld', 'The suspension stands')`, [a!.id]);
      out["case"] = await one(tx, as(F.OMAR), `select public.ops_appeal_case($1)`, [a!.id]);
      out["closed"] = await one(tx, as(F.OMAR), `select public.ops_appeals(false)`);
      out["restriction"] = await one(tx, as(F.AMNA), `select public.my_restriction() is not null`);
      return out;
    }));
});

describe.skipIf(!DB)("trust goldens on the current stack: feedback", () => {
  it("submit_feedback, my_feedback, the staff queue, claim and respond", () =>
    run("feedback", "feedback.json", async (tx) => {
      const out: Record<string, unknown> = {
        signedOut: await step(tx, ANON, `select public.submit_feedback('bug', $1, null, '/leaderboard', 'desktop', '1.0')`, [F.FEEDBACK_BODY]),
        short: await step(tx, as(F.BILAL), `select public.submit_feedback('bug', 'hi', null, '/leaderboard', 'desktop', '1.0')`),
        badScreenshot: await step(tx, as(F.BILAL), `select public.submit_feedback('bug', $1, $2, '/leaderboard', 'desktop', '1.0')`, [F.FEEDBACK_BODY, `${F.BILAL}/missing.webp`]),
        submit: await step(tx, as(F.BILAL), `select public.submit_feedback('bug', $1, null, '/leaderboard', 'desktop', '1.0') is not null as sent`, [F.FEEDBACK_BODY]),
        idea: await step(tx, as(F.CHEN), `select public.submit_feedback('idea', 'Dark mode for the CV page please', null, '/me/cv', 'phone', '1.0') is not null as sent`),
      };
      await apart(tx, "public.feedback");
      const [f] = ok(await step<{ id: string }[]>(tx, OWNER, `select id::text from public.feedback where user_id = $1`, [F.BILAL]));
      out["mine"] = await step(tx, as(F.BILAL), `select * from public.my_feedback()`);
      out["queueStudent"] = await step(tx, as(F.BILAL), `select * from public.feedback_queue(true)`);
      out["queue"] = await step(tx, as(F.TARIQ), `select * from public.feedback_queue(true)`);
      out["respondUnclaimed"] = await step(tx, as(F.TARIQ), `select public.respond_feedback($1, 'planned', null)`, [f!.id]);
      out["claim"] = await step(tx, as(F.TARIQ), `select public.claim_feedback($1, true)`, [f!.id]);
      out["claimOther"] = await step(tx, as(F.MONA), `select public.claim_feedback($1, true)`, [f!.id]);
      out["claimMissing"] = await step(tx, as(F.MONA), `select public.claim_feedback($1, true)`, [F.MISSING]);
      out["case"] = await step(tx, as(F.TARIQ), `select * from public.feedback_case($1)`, [f!.id]);
      out["nothing"] = await step(tx, as(F.TARIQ), `select public.respond_feedback($1, 'received', null)`, [f!.id]);
      out["respond"] = await step(tx, as(F.TARIQ), `select public.respond_feedback($1, 'shipped', $2)`, [f!.id, F.FEEDBACK_REPLY]);
      out["mineAfter"] = await step(tx, as(F.BILAL), `select * from public.my_feedback()`);
      out["closed"] = await step(tx, as(F.TARIQ), `select * from public.feedback_queue(false)`);
      out["notice"] = await step(tx, OWNER, `select type, data from public.notifications where user_id = $1 and type = 'feedback_update'`, [F.BILAL]);
      return out;
    }));
});

describe.skipIf(!DB)("trust goldens on the current stack: config", () => {
  it("ops_set_config: super admins only, schema, optimistic version, nothing changed; history", () =>
    run("set", "config.json", async (tx) => {
      const [v] = ok(await step<{ version: number }[]>(tx, OWNER, `select max(version) as version from public.platform_config where key = 'societies.limits'`));
      const cur = v!.version;
      const set = (who: string, value: unknown, reason: string, expected: number, key = "societies.limits") =>
        step(tx, as(who), `select public.ops_set_config($1, $2::text::jsonb, $3, $4) as version`, [key, JSON.stringify(value), reason, expected]);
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
      out["history"] = await one(tx, as(F.TARIQ), `select public.ops_config_history('societies.limits') - 'current'`);
      out["historyMissing"] = await step(tx, as(F.TARIQ), `select public.ops_config_history('no.such_key')`);
      out["keysStudent"] = await step(tx, as(F.BILAL), `select public.ops_config_keys()`);
      out["keys"] = await one(tx, as(F.MONA), `select jsonb_agg(k - 'version' - 'versions' - 'effective_at' - 'reason' - 'staff_name' order by k->>'key') from jsonb_array_elements(public.ops_config_keys()) k`);
      out["schemas"] = await one(tx, OWNER, `select jsonb_object_agg(key, schema order by key) from public.config_keys`);
      return out;
    }));
});

describe.skipIf(!DB)("trust goldens on the current stack: audit and inbox", () => {
  it("ops_audit_search, filters and export (super admins, audited) after staff work", () =>
    run("audit", "audit.json", async (tx) => {
      const caseId = await reportAndRemove(tx);
      ok(await step(tx, as(F.OMAR), `select public.sanction_user($1, 'warn', null, 'Mind the rules')`, [F.AMNA]));
      await apart(tx, "public.ops_audit_log");
      const out: Record<string, unknown> = {
        student: await step(tx, as(F.BILAL), `select public.ops_audit_search()`),
        // Only the fixture's rows: the local stack may hold other staff work.
        all: await one(tx, as(F.TARIQ), `select jsonb_agg(x order by o) from jsonb_array_elements(public.ops_audit_search()) with ordinality a(x, o) where x->>'staff_id' = any($1)`, [F.STAFF]),
        byAction: await one(tx, as(F.TARIQ), `select public.ops_audit_search(null, 'report.remove')`),
        byStaff: await one(tx, as(F.TARIQ), `select public.ops_audit_search($1)`, [F.OMAR]),
        byTarget: await one(tx, as(F.TARIQ), `select public.ops_audit_search(null, null, 'report_case', $1)`, [caseId]),
        limited: await one(tx, as(F.TARIQ), `select public.ops_audit_search(null, null, null, null, null, null, null, 1)`),
        filters: await one(tx, as(F.TARIQ), `select jsonb_agg(s order by s->>'name') from jsonb_array_elements(public.ops_audit_filters()->'staff') s where s->>'id' = any($1)`, [F.STAFF]),
        exportModerator: await step(tx, as(F.MONA), `select public.ops_audit_export('Quarterly review')`),
        exportShort: await step(tx, as(F.SARA), `select public.ops_audit_export('no')`),
        export: await one(tx, as(F.SARA), `select jsonb_array_length(public.ops_audit_export('Quarterly review', null, 'report.remove', null, now() - interval '1 minute'))`),
      };
      out["exportAudited"] = await step(tx, OWNER, `select action, target_type, target_id, reason, before, after from public.ops_audit_log where action = 'audit.export'`);
      return out;
    }));

  it("ops_inbox: counts, ages and claims across the queues each role opens", () =>
    run("inbox", "inbox.json", async (tx) => {
      ok(await step(tx, as(F.BILAL), `select public.submit_report('post', $1, 'spam', null)`, [F.POST]));
      ok(await step(tx, as(F.CHEN), `select public.submit_feedback('bug', $1, null, '/feed', 'desktop', '1.0')`, [F.FEEDBACK_BODY]));
      const [c] = ok(await step<{ id: string }[]>(tx, OWNER, `select id::text from public.report_cases where target_id = $1`, [F.POST]));
      ok(await step(tx, as(F.MONA), `select public.claim_case($1, true)`, [c!.id]));
      // Both rows were written at now(); the report waits longer than the feedback.
      await tx.unsafe(`update public.report_cases set opened_at = now() - interval '30 hours' where id = $1`, [c!.id]);
      await tx.unsafe(`update public.feedback set created_at = now() - interval '2 hours' where user_id = $1`, [F.CHEN]);
      return {
        student: await step(tx, as(F.BILAL), `select public.ops_inbox()`),
        noTwoFactor: await step(tx, as(F.MONA, "aal1"), `select public.ops_inbox()`),
        moderator: await one(tx, as(F.MONA), `select public.ops_inbox()`),
        moderatorOther: await one(tx, as(F.OMAR), `select public.ops_inbox()`),
        reviewerReports: await one(tx, as(F.TARIQ), `select public.ops_inbox('reports')`),
        feedbackOnly: await one(tx, as(F.TARIQ), `select public.ops_inbox('feedback')`),
      };
    }));
});

describe.skipIf(!DB)("trust goldens on the current stack: signals", () => {
  it("record_web_vitals and record_service_signal: shapes refused, values stored", () =>
    run("vitals", "signals.json", async (tx) => {
      const out: Record<string, unknown> = {
        badRoute: await step(tx, ANON, `select public.record_web_vitals('feed', '{"LCP": 1200}')`),
        badMetric: await step(tx, ANON, `select public.record_web_vitals('/feed', '{"FID": 12}')`),
        badValue: await step(tx, ANON, `select public.record_web_vitals('/feed', '{"LCP": -1}')`),
        notNumber: await step(tx, ANON, `select public.record_web_vitals('/feed', '{"LCP": "fast"}')`),
        ok: await step(tx, ANON, `select public.record_web_vitals('/feed', '{"LCP": 1200, "INP": 80, "CLS": 0.02}')`),
        signalAnon: await step(tx, ANON, `select public.record_service_signal('github_headroom', 0.5)`),
        signal: await step(tx, { role: "service_role", claims: { role: "service_role" } }, `select public.record_service_signal('github_headroom', 0.5)`),
        emailBad: await step(tx, { role: "service_role", claims: { role: "service_role" } }, `select public.record_brevo_email_signal(repeat('ab', 32), 'email_opened')`),
        email: await step(tx, { role: "service_role", claims: { role: "service_role" } }, `select public.record_brevo_email_signal(repeat('ab', 32), 'email_bounced')`),
        emailAgain: await step(tx, { role: "service_role", claims: { role: "service_role" } }, `select public.record_brevo_email_signal(repeat('ab', 32), 'email_bounced')`),
      };
      out["vitals"] = await step(tx, OWNER, `select route, metric, value::float as value from private.web_vitals where route = '/feed' and created_at = now() order by metric`);
      out["signals"] = await step(tx, OWNER, `select kind, value::float as value from private.service_signals where created_at = now() order by kind`);
      return out;
    }));
});
