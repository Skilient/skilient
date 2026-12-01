/**
 * Market golden recordings (W11). Records what the current stack (local Supabase) returns for the ported market
 * functions, so the market service can be held to the same results. The sheet is docs/azure/market-function-bins.md;
 * the world is test/fixtures/market-world.ts.
 *
 *   GOLDEN_STACK_DB_URL=postgresql://postgres:postgres@127.0.0.1:54322/postgres GOLDEN_RECORD=1 pnpm exec vitest run test/market.golden.test.ts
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
import * as F from "./fixtures/market-world";

const DB = process.env["GOLDEN_STACK_DB_URL"];
if (DB !== undefined) assertLocalStack(DB);
const DIR = join(import.meta.dirname, "golden", "market");

type Tx = postgres.TransactionSql;
const OWNER: StackActor = { role: "postgres" };
const ANON: StackActor = { role: "anon", claims: { role: "anon" } };
const as = (user: string, aal: "aal1" | "aal2" = F.STAFF[user] ? "aal2" : "aal1"): StackActor => ({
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
      [id, F.EMAIL[id]!, JSON.stringify({ full_name: F.NAME[id], ...(F.ROLE[id] === "recruiter" ? { role: "recruiter" } : {}) })],
    );
    await tx.unsafe(`update public.profiles set username = $2, department = 'Computer Science', graduation_year = 2027, onboarding_complete = true where user_id = $1`, [id, F.USERNAME[id]!]);
  }
  for (const [id, role] of Object.entries(F.STAFF)) await tx.unsafe(`insert into public.staff_roles (user_id, role) values ($1, $2::public.staff_role)`, [id, role]);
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

async function run(name: string, file: string, body: (tx: Tx) => Promise<unknown>): Promise<void> {
  const out = await callCurrentStackSql(DB!, async (tx) => {
    await seed(tx);
    return body(tx);
  });
  if (!out.ok) throw new Error(`case ${name} failed on the stack: ${out.code} ${out.message}`);
  const r = golden(join(DIR, file), name, out.value);
  if (r.status === "differs") expect(r.actual).toEqual(r.expected);
}

/** Each input through a private helper, as the owner (its security-definer callers run it so). */
async function each(tx: Tx, inputs: Record<string, unknown>, sql: string): Promise<Record<string, unknown>> {
  const out: Record<string, unknown> = {};
  for (const [k, v] of Object.entries(inputs)) out[k] = await one(tx, OWNER, sql, [JSON.stringify(v)]);
  return out;
}

describe.skipIf(!DB)("market goldens on the current stack: rules", () => {
  it("talent_filters, rubric_ok, valid_skill_requirements", () =>
    run("checks", "rules.json", async (tx) => ({
      filters: await each(tx, F.FILTERS, `select private.talent_filters($1::text::jsonb) is not null`),
      rubric: await each(tx, F.RUBRICS, `select private.rubric_ok($1::text::jsonb)`),
      requirements: await each(tx, F.REQUIREMENTS, `select private.valid_skill_requirements($1::text::jsonb)`),
    })));

  it("brand colours, page blocks, sensitive topics, small groups, slugs", () =>
    run("ecosphere", "rules.json", async (tx) => {
      const topics: Record<string, unknown> = {};
      for (const t of F.TOPICS) topics[t] = await one(tx, OWNER, `select private.sensitive_topic($1)`, [t]);
      const groups: unknown[] = [];
      for (const g of F.GROUPS) groups.push(await one(tx, OWNER, `select private.suppress_groups($1::text::jsonb)`, [JSON.stringify(g)]));
      const slugs: Record<string, unknown> = {};
      for (const n of F.NAMES) slugs[n] = await one(tx, OWNER, `select private.slugify($1)`, [n]);
      const blocks: Record<string, unknown> = {};
      for (const [k, v] of Object.entries(F.BLOCKS)) blocks[k] = await one(tx, OWNER, `select private.page_blocks_error($1::uuid, $2::text::jsonb)`, [F.UNI, JSON.stringify(v)]);
      return {
        colours: await each(tx, F.COLOURS, `select private.brand_colour_error($1::text::jsonb)`),
        blocks,
        topics,
        groups,
        slugs,
      };
    }));
});

describe.skipIf(!DB)("market goldens on the current stack: sales leads", () => {
  it("submit_sales_lead (anyone), the accounts queue, the first touch claims, audited", () =>
    run("leads", "leads.json", async (tx) => {
      const L = F.LEAD;
      const submit = (o: Partial<typeof L> & { kind?: string }) =>
        step(tx, ANON, `select (public.submit_sales_lead($1, $2, $3, $4, $5, $6) is not null) as ok`, [o.name ?? L.name, o.role ?? L.role, o.organisation ?? L.organisation, o.email ?? L.email, o.message ?? L.message, o.kind ?? "university"]);
      const out: Record<string, unknown> = {
        badKind: await submit({ kind: "student" }),
        badEmail: await submit({ email: "nope" }),
        shortName: await submit({ name: "N" }),
        shortRole: await submit({ role: "R" }),
        shortOrganisation: await submit({ organisation: "M", kind: "recruiter" }),
        shortMessage: await submit({ message: "Hi" }),
        ok: await submit({}),
        again: await submit({ message: "Asking again about the portal." }),
      };
      await apart(tx, "public.sales_leads");
      out["queueStudent"] = await one(tx, as(F.AMNA), `select public.ops_sales_leads()`);
      out["queueNoTwoFactor"] = await one(tx, as(F.SARA, "aal1"), `select public.ops_sales_leads()`);
      out["queue"] = await one(tx, as(F.SARA), `select public.ops_sales_leads()`);
      const [lead] = ok(await step<{ id: string }[]>(tx, OWNER, `select id::text from public.sales_leads where email = $1`, [L.email]));
      out["update"] = await step(tx, as(F.SARA), `select public.ops_update_sales_lead($1, 'contacted', 'Called them')`, [lead!.id]);
      out["longNote"] = await step(tx, as(F.SARA), `select public.ops_update_sales_lead($1, 'won', $2)`, [lead!.id, "x".repeat(2001)]);
      out["after"] = await one(tx, as(F.SARA), `select public.ops_sales_leads()`);
      out["audit"] = await step(tx, OWNER, `select action, target_type, reason, before, after from public.ops_audit_log where target_id = $1`, [lead!.id]);
      return out;
    }));
});

describe.skipIf(!DB)("market goldens on the current stack: organisations", () => {
  it("create_organization's refusals and setup, my_org, the accounts queue, decide_org", () =>
    run("orgs", "orgs.json", async (tx) => {
      const p = JSON.stringify(F.ORG_INPUT);
      const out: Record<string, unknown> = {
        signedOut: await step(tx, ANON, `select public.create_organization($1::text::jsonb)`, [p]),
        noTwoFactor: await step(tx, as(F.RIYA, "aal1"), `select public.create_organization($1::text::jsonb)`, [p]),
        student: await step(tx, as(F.AMNA, "aal2"), `select public.create_organization($1::text::jsonb)`, [p]),
        badWebsite: await step(tx, as(F.RIYA, "aal2"), `select public.create_organization($1::text::jsonb)`, [JSON.stringify({ ...F.ORG_INPUT, website: "https://elsewhere.test" })]),
        badSize: await step(tx, as(F.RIYA, "aal2"), `select public.create_organization($1::text::jsonb)`, [JSON.stringify({ ...F.ORG_INPUT, size: "huge" })]),
        created: await step(tx, as(F.RIYA, "aal2"), `select public.create_organization($1::text::jsonb) is not null as ok`, [p]),
        again: await step(tx, as(F.RIYA, "aal2"), `select public.create_organization($1::text::jsonb)`, [p]),
        mine: await one(tx, as(F.RIYA, "aal2"), `select public.my_org()`),
        queue: await one(tx, as(F.SARA), `select public.ops_orgs('pending')`),
        queueBadStatus: await one(tx, as(F.SARA), `select public.ops_orgs('lost')`),
      };
      const [o] = ok(await step<{ id: string }[]>(tx, OWNER, `select id::text from public.organizations where domain = $1`, [F.COMPANY_DOMAIN]));
      out["rejectNoReason"] = await step(tx, as(F.SARA), `select public.decide_org($1, 'reject', '')`, [o!.id]);
      out["suspendPending"] = await step(tx, as(F.SARA), `select public.decide_org($1, 'suspend', 'Spam')`, [o!.id]);
      out["unknown"] = await step(tx, as(F.SARA), `select public.decide_org($1, 'promote', 'x')`, [o!.id]);
      out["verify"] = await step(tx, as(F.SARA), `select public.decide_org($1, 'verify', '')`, [o!.id]);
      out["case"] = await one(tx, as(F.SARA), `select public.ops_org_case($1)`, [o!.id]);
      out["mineAfter"] = await one(tx, as(F.RIYA, "aal2"), `select public.my_org()`);
      out["notices"] = await step(tx, OWNER, `select type, data from public.notifications where user_id = $1 and entity_type = 'organization'`, [F.RIYA]);
      return out;
    }));
});
