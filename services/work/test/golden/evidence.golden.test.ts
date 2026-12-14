/**
 * Golden replays of endorsements.json and credentials.json
 * (packages/testing/test/work.golden.test.ts). Rules as replay.ts; plus: the staff check is the API's
 * (`requireTrustReviewer`, two-factor and the role from identity), replayed here from the recorded session's
 * level; an uploaded file's facts are media's (W9), replayed from what the recording put in storage; refusals
 * with values carry them (`refusedWith`) and are compared with the values filled in.
 */
import { ConnectError } from "@connectrpc/connect";
import { refusalReason } from "@skilient/platform";
import type { TestDatabase } from "@skilient/testing/postgres";
import type postgres from "postgres";
import { afterAll, beforeAll, describe, it } from "vitest";
import { requireTrustReviewer } from "../../src/identity";
import { REFUSALS, refusalText, type RefusalReason } from "../../src/refusals";
import * as CR from "../../src/store/credentials";
import * as E from "../../src/store/endorsements";
import { ASAD, changes, MINA, OMAR, replay, startWorld, ULA, VENTURE, type Tx } from "./replay";

let pg: TestDatabase;
let sql: postgres.Sql;
beforeAll(async () => ({ pg, sql } = await startWorld()));
afterAll(async () => pg?.stop());

type Json = Record<string, unknown>;
type Outcome = { ok: true; value: unknown } | { ok: false; code: string; message: string };

/** Rule 3 with values: a refusal's wording with its `x-refusal-values` filled in. */
async function outcome(run: () => unknown): Promise<Outcome> {
  try {
    return { ok: true, value: (await run()) ?? null };
  } catch (error) {
    if (error instanceof ConnectError) {
      const reason = refusalReason(error) as RefusalReason | null;
      if (!reason || !REFUSALS[reason]) throw error;
      const values = JSON.parse(error.metadata.get("x-refusal-values") ?? "[]") as (string | number)[];
      return { ok: false, code: REFUSALS[reason].sqlstate, message: refusalText(reason, values) };
    }
    const e = error as { code?: unknown; message?: unknown; name?: unknown };
    if (e.name === "PostgresError" && typeof e.code === "string") return { ok: false, code: e.code, message: String(e.message) };
    throw error;
  }
}
const call = (tx: Tx, run: (sp: Tx) => unknown) => outcome(() => tx.savepoint((sp) => Promise.resolve(run(sp))));

const VX = `(select v.title from work.ventures v where v.id = x.venture_id)`;
const USERS = [OMAR, MINA, ASAD, ULA, "9b000000-0000-4000-8000-000000000005", "9b000000-0000-4000-8000-000000000006"];
/** Rule 1 for this group: work's tables under the recorded names. */
const RENAMED_2: Record<string, string> = {
  "public.endorsements": `select x.endorser_id, x.endorsee_id, ${VX} as venture, x.skill_id, x.evidence_id is not null as evidence, x.note, x.hidden
       from work.endorsements x where x.endorsee_id = any($1) order by 1, 2, 4`,
  "public.user_skills": `select x.user_id, x.skill_id, x.level, x.peer_verified from work.user_skills x where x.user_id = any($1) and x.level >= 1 order by 1, 2`,
  "public.credentials": `select x.user_id, x.title, x.issuer, x.issued_on::text, x.expires_on::text, x.file_type, x.status, x.recognised_issuer_id, x.claimed_by, x.reviewer_id, x.review_reason
       from work.credentials x where x.user_id = any($1) order by 1, 2`,
};
async function snapshot2(tx: Tx) {
  const out: Record<string, string[]> = {};
  for (const [table, text] of Object.entries(RENAMED_2)) out[table] = (await tx.unsafe(text, [USERS] as never[])).map((r) => JSON.stringify(r));
  return out;
}
async function step(tx: Tx, run: (sp: Tx) => unknown) {
  const before = await snapshot2(tx);
  const result = await call(tx, run);
  return { result, changes: changes(before, await snapshot2(tx)) };
}
const value = (o: { result: Outcome } | Outcome) => (("result" in o ? o.result : o) as { value: string }).value;
const orNull = (b: boolean) => (b ? true : null);

describe("endorsements.json", () => {
  it("endorse", () =>
    replay(sql, "endorsements", "endorse", async (tx) => {
      const out: Json = {};
      const endorse = (me: string, who: string, items: { skill: string; evidence?: string }[], note: string | null) => (sp: Tx) =>
        E.endorse(sp, me, who, VENTURE, items.map((i) => ({ skill: i.skill, evidence: i.evidence ?? null })), note);
      out["not_in_progress"] = await call(tx, endorse(OMAR, MINA, [{ skill: "react" }], null));
      await tx`update work.ventures set status = 'in_progress' where id = ${VENTURE}`;
      const [e] = await tx<{ id: string }[]>`insert into work.contributions (id, venture_id, user_id, kind, description, skill_ids) values (gen_random_uuid(), ${VENTURE}, ${MINA}, 'code', 'Built the arm UI', '{react}') returning id::text`;
      const entry = e!.id;
      out["endorse"] = await step(tx, endorse(OMAR, MINA, [{ skill: "react", evidence: entry }, { skill: "typescript" }], " Great work "));
      out["again"] = await call(tx, endorse(OMAR, MINA, [{ skill: "react" }], null));
      out["self"] = await call(tx, endorse(OMAR, OMAR, [{ skill: "react" }], null));
      out["outsider"] = await call(tx, endorse(ASAD, MINA, [{ skill: "react" }], null));
      out["not_teammate"] = await call(tx, endorse(OMAR, ASAD, [{ skill: "react" }], null));
      out["empty"] = await call(tx, endorse(MINA, OMAR, [], null));
      out["twice_in_one"] = await call(tx, endorse(MINA, OMAR, [{ skill: "react" }, { skill: "react" }], null));
      out["foreign_skill"] = await call(tx, endorse(MINA, OMAR, [{ skill: "python" }], null));
      out["evidence_not_theirs"] = await call(tx, endorse(MINA, OMAR, [{ skill: "react", evidence: entry }], null));
      out["long_note"] = await call(tx, endorse(MINA, OMAR, [{ skill: "react" }], "x".repeat(281)));
      out["too_many"] = await call(tx, endorse(MINA, OMAR, ["react", "typescript", "python", "docker", "nextjs", "postgresql"].map((s) => ({ skill: s })), null));
      out["for_endorsee"] = await call(tx, async (sp) =>
        (await E.endorsementsFor(sp, MINA, MINA))
          .sort((a, b) => a.skill_id.localeCompare(b.skill_id))
          .map((r) => ({ skill_id: r.skill_id, skill_name: r.skill_name, endorser_id: r.endorser_id, venture_title: r.venture_title, note: r.note, has_evidence: r.has_evidence, hidden: r.hidden })),
      );
      out["for_classmate"] = await call(tx, async (sp) => (await E.endorsementsFor(sp, ASAD, MINA)).map((r) => ({ skill_id: r.skill_id, endorser_id: r.endorser_id, hidden: r.hidden })));
      const [h] = await tx<{ id: string }[]>`select id::text from work.endorsements where endorsee_id = ${MINA} and skill_id = 'react'`;
      out["hide"] = await step(tx, (sp) => E.hideEndorsement(sp, MINA, h!.id, true));
      out["hide_not_mine"] = await call(tx, (sp) => E.hideEndorsement(sp, OMAR, h!.id, true));
      out["for_classmate_hidden"] = await call(tx, async (sp) => (await E.endorsementsFor(sp, ASAD, MINA)).map((r) => ({ skill_id: r.skill_id })));
      return out;
    }));
});

describe("credentials.json", () => {
  it("submit_review", () =>
    replay(sql, "credentials", "submit_review", async (tx) => {
      const out: Json = {};
      // Media's record of uploads (W9): what the recording put in storage.
      const uploads = new Map<string, CR.FileFacts>();
      const files: CR.FileLookup = async (path) => uploads.get(path) ?? null;
      const pdf = `${ASAD}/9e100000-0000-4000-8000-000000000001.pdf`;
      const submit = (o: Partial<CR.NewCredential> = {}) => (sp: Tx) =>
        CR.submitCredential(sp, ASAD, { path: pdf, title: " Cloud Practitioner ", issuer: " Amazon Web Services ", issued_on: "2026-01-10", expires_on: null, verify_url: null, ...o }, files);
      out["no_upload"] = await call(tx, submit());
      out["others_folder"] = await call(tx, submit({ path: `${MINA}/9e100000-0000-4000-8000-000000000001.pdf` }));
      uploads.set(pdf, { owner: ASAD, mimetype: "application/pdf", bytes: 1000 });
      out["future_date"] = await call(tx, submit({ issued_on: "2099-01-01" }));
      out["bad_date"] = await call(tx, submit({ issued_on: "soon" }));
      out["expiry_before"] = await call(tx, submit({ expires_on: "2025-01-01" }));
      const s = await step(tx, submit());
      out["submit"] = s;
      out["same_file"] = await call(tx, submit());
      const id = value(s);
      const big = `${ASAD}/9e100000-0000-4000-8000-000000000002.pdf`;
      uploads.set(big, { owner: ASAD, mimetype: "application/pdf", bytes: 6_000_000 });
      out["too_big"] = await call(tx, submit({ path: big }));
      out["for_before_review"] = await call(tx, async (sp) => (await CR.credentialsFor(sp, MINA, ASAD)).map((c) => ({ title: c.title })));
      // The staff check is the API's: two-factor and the trust reviewer role (from identity).
      const staff = (aal: "aal1" | "aal2") => requireTrustReviewer({ id: OMAR, aal }, ["trust_reviewer"]);
      out["claim_aal1"] = await call(tx, (sp) => CR.claimCredential(sp, staff("aal1"), id, true));
      out["review_unclaimed"] = await call(tx, (sp) => CR.reviewCredential(sp, staff("aal2"), id, true, "Checked", null));
      out["claim"] = await step(tx, (sp) => CR.claimCredential(sp, staff("aal2"), id, true));
      out["review_no_reason"] = await call(tx, (sp) => CR.reviewCredential(sp, staff("aal2"), id, true, "x", null));
      out["review_unknown_issuer"] = await call(tx, (sp) => CR.reviewCredential(sp, staff("aal2"), id, true, "Checked", "no-such-issuer"));
      out["approve"] = await step(tx, (sp) => CR.reviewCredential(sp, staff("aal2"), id, true, " Verified on the site ", null));
      out["audit"] = await call(tx, async (sp) => [...(await sp`select action, reason, before, after from work.audit_log where target_id = ${id} order by created_at, action`)]);
      out["for_after_review"] = await call(tx, async (sp) =>
        (await CR.credentialsFor(sp, MINA, ASAD)).map((c) => ({ title: c.title, issuer: c.issuer, issued_on: c.issued_on, recognised: c.recognised })),
      );
      out["delete_not_mine"] = await call(tx, (sp) => CR.deleteCredential(sp, MINA, id));
      out["delete"] = await step(tx, (sp) => CR.deleteCredential(sp, ASAD, id));
      return out;
    }));
});

void orNull;
