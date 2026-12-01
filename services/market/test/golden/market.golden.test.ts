/**
 * Replaying the market goldens (packages/testing/test/market.golden.test.ts) against the port. The rules, as the
 * earlier services' replays:
 *
 * 1. The same world (packages/testing/test/fixtures/market-world.ts). Names come from the fixture as people's
 *    ProfileCards return them, universities as people's ListUniversities; people's profile.updated copy and the
 *    staff role (identity's StaffRolesOf) as the fixture says; staff sign in with two-factor unless the case says
 *    otherwise. An address's domain is a public provider's or a university's as identity and people say.
 * 2. Each case runs in one transaction that is rolled back; each step in a savepoint, so a refusal leaves the case
 *    going. Rows written in one transaction are moved apart with the recorder's own rule (`apart`).
 * 3. Refusals through src/refusals.ts (SQLSTATE and wording, values filled). A signed-out caller refused by the
 *    stack's grants ("permission denied for function …") is the caller gate here: the same SQLSTATE and message.
 * 4. Private helpers the recorder called as the owner are the port's pure rules, called directly.
 * 5. What the recorder read from other services' tables after a market write (a notice) is the event market
 *    published, applied by its owner's rule: notify's own `build` with market's NoticeFacts.
 * 6. The stack's functions returned rows; the replay shapes the port's answers as those rows.
 */
import { readFileSync } from "node:fs";
import { join } from "node:path";
import { normalise } from "@skilient/testing";
import { startPostgres, type TestDatabase } from "@skilient/testing/postgres";
import type postgres from "postgres";
import { afterAll, beforeAll, describe, expect, it } from "vitest";
import * as F from "../../../../packages/testing/test/fixtures/market-world";
import { build } from "../../../notify/src/domain/notices";
import { emptyCommunity, emptyCredentials, emptyWork } from "../../../notify/src/ports";
import { requireStaff, type Role } from "../../src/authorize";
import type { Ports } from "../../src/ports";
import { refusalText, REFUSALS, type RefusalReason } from "../../src/refusals";
import { rubricOk } from "../../src/store/competitions";
import { brandColourError, pageBlocksError, sensitiveTopic } from "../../src/store/ecosphere";
import { suppressGroups } from "../../src/store/fairs";
import { fillDoc } from "../../src/store/fill";
import { validRequirements } from "../../src/store/hiring";
import * as L from "../../src/store/leads";
import * as O from "../../src/store/orgs";
import { checkFilters } from "../../src/store/talent";

const MIGRATIONS = join(import.meta.dirname, "../../migrations");
const DIR = join(import.meta.dirname, "../../../../packages/testing/test/golden/market");
const load = (file: string) => JSON.parse(readFileSync(join(DIR, file), "utf8")) as Record<string, unknown>;
type Tx = postgres.TransactionSql;
type Out = { ok: true; value: unknown } | { ok: false; code: string; message: string };

// ---- The outside world, from the fixture ----
const ports = {
  async cards(ids: readonly string[]) {
    return new Map(ids.filter((i) => F.NAME[i]).map((i) => [i, { name: F.NAME[i]!, username: F.USERNAME[i]!, avatarPath: "", department: "Computer Science", onboardingComplete: true }]));
  },
  async accounts(ids: readonly string[]) {
    return new Map(ids.filter((i) => F.EMAIL[i]).map((i) => [i, { email: F.EMAIL[i]!, confirmed: true, banned: false, twoFactor: Boolean(F.STAFF[i]) }]));
  },
  async universities() {
    return new Map([[F.UNI, { id: F.UNI, name: F.UNIVERSITY.name, slug: F.UNIVERSITY.slug, live: true }]]);
  },
} as unknown as Ports;
const fill = <T>(d: T) => fillDoc(d, ports, null);
const staffOf = (u: string, aal: "aal1" | "aal2" = F.STAFF[u] ? "aal2" : "aal1") => requireStaff({ id: u, aal } as never, (F.STAFF[u] ? [F.STAFF[u]] : []) as Role[], "accounts");

// ---- Steps ----
const ok = (value: unknown): Out => ({ ok: true, value });
const anon = (fn: string): Out => ({ ok: false, code: "42501", message: `permission denied for function ${fn}` });
const row = (fn: string, v: unknown = null) => [{ [fn]: v }];

async function step(tx: Tx, body: (sp: Tx) => Promise<unknown>): Promise<Out> {
  try {
    const v = await tx.savepoint((sp) => body(sp));
    return ok(v === undefined ? null : JSON.parse(JSON.stringify(v)));
  } catch (e) {
    const err = e as { metadata?: Headers };
    const reason = err.metadata?.get?.("x-refusal") as RefusalReason | null | undefined;
    if (reason && reason in REFUSALS) {
      const values = JSON.parse(err.metadata!.get("x-refusal-values") ?? "[]") as (string | number)[];
      return { ok: false, code: REFUSALS[reason].sqlstate, message: refusalText(reason, values) };
    }
    throw e;
  }
}
const sync = (body: () => unknown): Out => {
  try {
    return ok(body());
  } catch (e) {
    const err = e as { metadata?: Headers };
    const reason = err.metadata?.get?.("x-refusal") as RefusalReason;
    return { ok: false, code: REFUSALS[reason].sqlstate, message: refusalText(reason, JSON.parse(err.metadata!.get("x-refusal-values") ?? "[]") as (string | number)[]) };
  }
};
async function apart(tx: Tx, table: string, column = "created_at"): Promise<void> {
  await tx.unsafe(
    `with r as (select ctid, row_number() over (order by ctid desc) - 1 as n from ${table} where ${column} = now())
     update ${table} t set ${column} = now() - r.n * interval '1 second' from r where t.ctid = r.ctid`,
  );
}

let pg: TestDatabase;
let sql: postgres.Sql;
beforeAll(async () => {
  pg = await startPostgres();
  sql = await pg.service("market", MIGRATIONS);
});
afterAll(async () => {
  await pg?.stop();
});

/** One case in a transaction that is rolled back, with people's copy of the fixture's accounts. */
async function inCase(body: (tx: Tx) => Promise<unknown>): Promise<unknown> {
  let out: unknown;
  await pg.admin
    .begin(async (tx) => {
      for (const u of F.USERS)
        await tx`insert into market.members (user_id, role, university_id, graduation_year, status, onboarding_complete)
                 values (${u}, ${F.ROLE[u]!}, ${F.ROLE[u] === "recruiter" ? null : F.UNI}, 2027, 'active', true)`;
      out = await body(tx as Tx);
      throw new Error("rollback");
    })
    .catch((e: Error) => {
      if (e.message !== "rollback") throw e;
    });
  void sql;
  return out;
}
const expectCase = (file: string, name: string, actual: unknown) => expect(normalise(JSON.parse(JSON.stringify(actual)))).toEqual(load(file)[name]);

describe("market's port matches the stack: rules", () => {
  it("talent_filters, rubric_ok, valid_skill_requirements", () => {
    const filters = Object.fromEntries(Object.entries(F.FILTERS).map(([k, v]) => [k, sync(() => (checkFilters(v), true))]));
    const rubric = Object.fromEntries(Object.entries(F.RUBRICS).map(([k, v]) => [k, ok(rubricOk(v))]));
    const requirements = Object.fromEntries(Object.entries(F.REQUIREMENTS).map(([k, v]) => [k, ok(validRequirements(v))]));
    expectCase("rules.json", "checks", { filters, rubric, requirements });
  });

  it("brand colours, page blocks, sensitive topics, small groups, slugs", () => {
    expectCase("rules.json", "ecosphere", {
      colours: Object.fromEntries(Object.entries(F.COLOURS).map(([k, v]) => [k, ok(brandColourError(v as never))])),
      blocks: Object.fromEntries(Object.entries(F.BLOCKS).map(([k, v]) => [k, ok(pageBlocksError(F.UNI, v))])),
      topics: Object.fromEntries(F.TOPICS.map((t) => [t, ok(sensitiveTopic(t))])),
      groups: F.GROUPS.map((g) => ok(suppressGroups(g))),
      slugs: Object.fromEntries(F.NAMES.map((n) => [n, ok(O.slugify(n))])),
    });
  });
});

describe("market's port matches the stack: sales leads", () => {
  it("submit, the queue, the first touch claims, audited", async () => {
    const out = await inCase(async (tx) => {
      const Ld = F.LEAD;
      const submit = (o: Partial<typeof Ld> & { kind?: string }) =>
        step(tx, async (sp) => {
          await L.submitLead(sp, { kind: o.kind ?? "university", name: o.name ?? Ld.name, role: o.role ?? Ld.role, organisation: o.organisation ?? Ld.organisation, email: o.email ?? Ld.email, message: o.message ?? Ld.message, universityId: F.UNI });
          return [{ ok: true }];
        });
      const r: Record<string, unknown> = {
        badKind: await submit({ kind: "student" }),
        badEmail: await submit({ email: "nope" }),
        shortName: await submit({ name: "N" }),
        shortRole: await submit({ role: "R" }),
        shortOrganisation: await submit({ organisation: "M", kind: "recruiter" }),
        shortMessage: await submit({ message: "Hi" }),
        ok: await submit({}),
        again: await submit({ message: "Asking again about the portal." }),
      };
      await apart(tx, "market.sales_leads");
      const queue = (u: string, aal?: "aal1" | "aal2") => step(tx, async (sp) => fill(await L.opsLeads(sp, staffOf(u, aal))));
      r["queueStudent"] = await queue(F.AMNA);
      r["queueNoTwoFactor"] = await queue(F.SARA, "aal1");
      r["queue"] = await queue(F.SARA);
      const [lead] = await tx<{ id: string }[]>`select id::text from market.sales_leads where email = ${Ld.email}`;
      r["update"] = await step(tx, async (sp) => (await L.updateLead(sp, { me: F.SARA, id: lead!.id, status: "contacted", note: "Called them" }), row("ops_update_sales_lead")));
      r["longNote"] = await step(tx, async (sp) => (await L.updateLead(sp, { me: F.SARA, id: lead!.id, status: "won", note: "x".repeat(2001) }), row("ops_update_sales_lead")));
      r["after"] = await queue(F.SARA);
      r["audit"] = ok(await tx`select action, target_type, reason, before, after from market.audit_log where target_id = ${lead!.id}`);
      return r;
    });
    expectCase("leads.json", "leads", out);
  });
});

describe("market's port matches the stack: organisations", () => {
  it("create_organization's refusals and setup, my_org, the accounts queue, decide_org", async () => {
    const out = await inCase(async (tx) => {
      const create = (u: string, aal: "aal1" | "aal2", input: O.OrgInput = F.ORG_INPUT, wrap = false) =>
        step(tx, async (sp) => {
          const id = await O.createOrganization(sp, { me: u, aal, email: F.EMAIL[u]!, personal: false, universityDomain: F.EMAIL[u]!.endsWith(F.UNIVERSITY.domain), input });
          return wrap ? [{ ok: Boolean(id) }] : row("create_organization", id);
        });
      const r: Record<string, unknown> = {
        signedOut: anon("create_organization"),
        noTwoFactor: await create(F.RIYA, "aal1"),
        student: await create(F.AMNA, "aal2"),
        badWebsite: await create(F.RIYA, "aal2", { ...F.ORG_INPUT, website: "https://elsewhere.test" }),
        badSize: await create(F.RIYA, "aal2", { ...F.ORG_INPUT, size: "huge" }),
        created: await create(F.RIYA, "aal2", F.ORG_INPUT, true),
        again: await create(F.RIYA, "aal2"),
        mine: ok(await O.myOrg(tx, F.RIYA)),
        queue: await step(tx, async (sp) => fill(await O.opsOrgs(sp, "pending"))),
        queueBadStatus: await step(tx, async (sp) => fill(await O.opsOrgs(sp, "lost"))),
      };
      const [o] = await tx<{ id: string }[]>`select id::text from market.organizations where domain = ${F.COMPANY_DOMAIN}`;
      const decide = (action: string, reason: string) => step(tx, async (sp) => (await O.decideOrg(sp, { me: staffOf(F.SARA), orgId: o!.id, action, reason }), row("decide_org")));
      r["rejectNoReason"] = await decide("reject", "");
      r["suspendPending"] = await decide("suspend", "Spam");
      r["unknown"] = await decide("promote", "x");
      r["verify"] = await decide("verify", "");
      r["case"] = await step(tx, async (sp) => fill(await O.opsOrgCase(sp, o!.id)));
      r["mineAfter"] = ok(await O.myOrg(tx, F.RIYA));
      // Rule 5: the notice notify writes from market.notice, with market's NoticeFacts.
      const events = await tx<{ payload: Record<string, unknown> }[]>`select payload from platform.events where type = 'market.notice' and txid = pg_current_xact_id() order by seq`;
      const facts = { comments: new Map(), messages: new Map(), work: emptyWork(), community: emptyCommunity(), credentials: emptyCredentials(), names: new Map(), market: { organizations: { [o!.id]: { org_name: "Kestrel Fin", reason: null } } } };
      r["notices"] = ok(events.flatMap((e) => build({ type: "market.notice", payload: e.payload }, facts)).map((n) => (n.op === "notify" ? { type: n.type, data: n.data } : n)));
      return r;
    });
    expectCase("orgs.json", "orgs", out);
  });
});
