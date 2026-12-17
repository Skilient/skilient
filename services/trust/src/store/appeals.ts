import { uuidv7 } from "@skilient/platform";
import type { Role } from "../authorize";
import { refused } from "../refusals";
import type { Subject } from "../ports";
import { audit, publish, stamp, type Db, type Doc, type Tx } from "./db";
import { caseSanctions, liftRow, type SanctionRow } from "./sanctions";

/**
 * Appeals (ported from 20261027000000_sanctions_appeals.sql and the Record's record_revocation). One appeal per
 * decision, within 30 days, decided by someone holding the decider role who did not make the decision. Trust's own
 * decisions (sanctions, report cases) are undone here; work's and credentials' through appeal.overturned.
 */

export const DECISION_TYPES = ["sanction", "report_case", "cv_revocation", "credential", "record_revocation"] as const;
export const OWNER_OF: Record<string, "work" | "credentials" | null> = {
  sanction: null,
  report_case: null,
  credential: "work",
  cv_revocation: "credentials",
  record_revocation: "credentials",
};
const MONTH_MS = 30 * 24 * 3600 * 1000;

/** `private.appeal_subject` for trust's own decisions: still appealable ones only. */
export async function ownSubjects(db: Db, q: { userId: string | null; ids: { type: string; id: string }[]; orgs?: Map<string, string> }): Promise<Subject[]> {
  const orgs = q.orgs ?? new Map<string, string>();
  const sanctionIds = q.ids.filter((x) => x.type === "sanction").map((x) => x.id);
  const caseIds = q.ids.filter((x) => x.type === "report_case").map((x) => x.id);
  const all = q.ids.length === 0;
  const sanctions = await db<{ id: string; user_id: string | null; staff_id: string | null; created_at: Date; kind: string; until: Date | null; per_day: number | null; reason: string; org_id: string | null }[]>`
    select s.id::text, s.user_id::text, s.staff_id::text, s.created_at, s.kind, s.until, s.per_day, s.reason, s.org_id::text
      from trust.sanctions s
     where (${all} and (s.user_id = ${q.userId}::uuid or s.org_id = any(${[...orgs.keys()]}::uuid[])) or s.id = any(${sanctionIds}::uuid[]))
       and s.lifted_at is null and (s.until is null or s.until > now()) and not (s.kind = 'warn' and s.case_id is not null)`;
  const cases = await db<{ id: string; owner_id: string; resolved_by: string; resolved_at: Date; status: string; target_type: string; resolution_reason: string | null; excerpt: string }[]>`
    select c.id::text, c.owner_id::text, c.resolved_by::text, c.resolved_at, c.status, c.target_type, c.resolution_reason,
           left(coalesce(c.snapshot->>'body', c.snapshot->>'bio', c.snapshot->>'title', ''), 200) as excerpt
      from trust.report_cases c
     where (${all} and c.owner_id = ${q.userId}::uuid or c.id = any(${caseIds}::uuid[]))
       and c.status in ('removed', 'warned') and c.owner_id is not null and c.resolved_by is not null`;
  return [
    ...sanctions.map((s) => ({
      type: "sanction",
      id: s.id,
      // An organisation's sanction is its admins' to appeal (market's AppealSubjects names them).
      ownerId: s.user_id ?? (s.org_id && orgs.has(s.org_id) ? (q.userId ?? "") : ""),
      staffId: s.staff_id,
      decidedAt: stamp(s.created_at)!,
      deciderRole: (s.org_id ? "accounts" : s.kind === "ban" ? "super_admin" : "moderator") as Role,
      summary: { kind: s.kind, until: stamp(s.until), per_day: s.per_day, reason: s.reason, org_name: s.org_id ? (orgs.get(s.org_id) ?? null) : null },
    })),
    ...cases.map((c) => ({
      type: "report_case",
      id: c.id,
      ownerId: c.owner_id,
      staffId: c.resolved_by,
      decidedAt: stamp(c.resolved_at)!,
      deciderRole: "moderator" as Role,
      summary: { status: c.status, target_type: c.target_type, reason: c.resolution_reason, excerpt: c.excerpt },
    })),
  ];
}

/** `my_appealable()`: decided in the last 30 days, not yet appealed, newest first. */
export async function appealable(db: Db, subjects: Subject[], now: Date): Promise<Doc[]> {
  const ids = subjects.map((s) => s.id);
  const taken = new Set(
    ids.length ? (await db<{ k: string }[]>`select decision_type || ':' || decision_id as k from trust.appeals where decision_id = any(${ids}::uuid[])`).map((r) => r.k) : [],
  );
  return subjects
    .filter((s) => new Date(s.decidedAt).getTime() > now.getTime() - MONTH_MS && !taken.has(`${s.type}:${s.id}`))
    .sort((a, b) => new Date(b.decidedAt).getTime() - new Date(a.decidedAt).getTime())
    .map((s) => ({ type: s.type, id: s.id, decided_at: s.decidedAt, summary: s.summary, deadline: stamp(new Date(new Date(s.decidedAt).getTime() + MONTH_MS)) }));
}

/** `private.file_appeal`. */
export async function fileAppeal(tx: Tx, p: { subject: Subject | null; body: string; appellant: string; filedBy: string | null; now: Date }): Promise<string> {
  const body = p.body.trim();
  const n = Array.from(body).length;
  if (n < 10 || n > 2000) throw refused("appeal_body");
  const s = p.subject;
  if (!s || s.ownerId !== p.appellant) throw refused("not_appealable");
  if (new Date(s.decidedAt).getTime() <= p.now.getTime() - MONTH_MS) throw refused("appeal_closed");
  const [dup] = await tx`select 1 from trust.appeals where decision_type = ${s.type} and decision_id = ${s.id}`;
  if (dup) throw refused("already_appealed");
  const id = uuidv7();
  await tx`
    insert into trust.appeals (id, decision_type, decision_id, appellant_id, body, original_staff_id, decider_role, summary, filed_by)
    values (${id}, ${s.type}, ${s.id}, ${p.appellant}, ${body}, ${s.staffId}, ${s.deciderRole}, ${JSON.stringify(s.summary)}::text::jsonb, ${p.filedBy})`;
  return id;
}

export async function myAppeals(db: Db, me: string): Promise<Doc[]> {
  const [r] = await db<{ v: Doc[] }[]>`
    select coalesce(jsonb_agg(jsonb_build_object('id', a.id, 'type', a.decision_type, 'summary', a.summary, 'body', a.body,
                                                 'status', a.status, 'created_at', a.created_at, 'decided_at', a.decided_at,
                                                 'decision_reason', a.decision_reason)
                              order by a.created_at desc), '[]'::jsonb) as v
      from trust.appeals a where a.appellant_id = ${me}`;
  return r!.v;
}

/** `ops_appeals(open)`: the appeals the caller's roles decide. `others` holds who else has each role. */
export async function opsAppeals(db: Db, me: string, roles: readonly Role[], open: boolean, staff: { userId: string; roles: Role[] }[] | null): Promise<Doc[]> {
  const mine = roles.includes("super_admin") ? ["moderator", "trust_reviewer", "accounts", "super_admin"] : [...roles];
  const rows = await db<(Doc & { original_staff_id: string | null; decider_role: string; status: string })[]>`
    select a.id, a.decision_type as type, a.summary, a.status, a.created_at, a.decided_at,
           '$name:' || a.appellant_id as appellant_name, a.decider_role,
           case when a.claimed_by is not null then '$name:' || a.claimed_by end as claimed_by_name, a.claimed_by = ${me}::uuid as claimed_by_me,
           a.original_staff_id = ${me}::uuid as mine_originally, a.original_staff_id::text
      from trust.appeals a
     where a.decider_role = any(${mine}::text[])
       and case when ${open} then a.status = 'pending' else a.status <> 'pending' and a.decided_at > now() - interval '90 days' end
     order by a.created_at limit 500`;
  return rows.map(({ original_staff_id, ...a }) => ({
    ...a,
    // Only the original decider holds the deciding role: nobody can decide it yet.
    stuck: staff !== null && a.status === "pending" && !staff.some((s) => s.userId !== original_staff_id && s.roles.some((r) => r === a.decider_role || r === "super_admin")),
  }));
}

interface AppealRow {
  id: string;
  decision_type: string;
  decision_id: string;
  appellant_id: string;
  status: string;
  original_staff_id: string | null;
  decider_role: Role;
  claimed_by: string | null;
}
export async function appealRow(db: Db, id: string, lock = false): Promise<AppealRow | null> {
  const [a] = await db.unsafe<AppealRow[]>(
    `select id::text, decision_type, decision_id::text, appellant_id::text, status, original_staff_id::text, decider_role, claimed_by::text
       from trust.appeals where id = $1${lock ? " for update" : ""}`,
    [id],
  );
  return a ?? null;
}

const decides = (roles: readonly Role[], role: Role) => roles.includes(role) || roles.includes("super_admin");

/** `require_appeal_decider`. */
export function requireDecider(a: AppealRow, me: string, roles: readonly Role[]): void {
  if (!decides(roles, a.decider_role)) throw refused("decider_role");
  if (a.original_staff_id === me) throw refused("original_decider");
}

export async function opsAppealCase(db: Db, me: string, roles: readonly Role[], id: string): Promise<Doc> {
  const a = await appealRow(db, id);
  if (!a || !decides(roles, a.decider_role)) throw refused("appeal_not_found");
  const [r] = await db<{ v: Doc }[]>`
    select jsonb_build_object(
      'id', a.id, 'type', a.decision_type, 'decision_id', a.decision_id, 'summary', a.summary, 'body', a.body,
      'status', a.status, 'created_at', a.created_at, 'decided_at', a.decided_at, 'decision_reason', a.decision_reason,
      'outcome', a.outcome, 'decider_role', a.decider_role,
      'appellant_id', a.appellant_id, 'appellant_name', '$name:' || a.appellant_id, 'org_name', null,
      'original_staff_name', case when a.original_staff_id is not null then '$name:' || a.original_staff_id end,
      'mine_originally', a.original_staff_id = ${me}::uuid,
      'claimed_by_name', case when a.claimed_by is not null then '$name:' || a.claimed_by end,
      'claimed_by_me', a.claimed_by = ${me}::uuid,
      'decided_by_name', case when a.decided_by is not null then '$name:' || a.decided_by end,
      'filed_by_staff', a.filed_by is not null) as v
      from trust.appeals a where a.id = ${id}`;
  return r!.v;
}

export async function claimAppeal(tx: Tx, me: string, roles: readonly Role[], id: string, claim: boolean): Promise<void> {
  const a = await appealRow(tx, id, true);
  if (!a) throw refused("appeal_not_found");
  requireDecider(a, me, roles);
  if (a.status !== "pending") throw refused("appeal_final");
  if (claim) {
    if (a.claimed_by !== null && a.claimed_by !== me) throw refused("appeal_taken");
    await tx`update trust.appeals set claimed_by = ${me}, claimed_at = now() where id = ${id}`;
  } else {
    if (a.claimed_by !== me) throw refused("appeal_not_claimed");
    await tx`update trust.appeals set claimed_by = null, claimed_at = null where id = ${id}`;
  }
  await audit(tx, {
    staffId: me,
    action: claim ? "appeal.claim" : "appeal.release",
    targetType: "appeal",
    targetId: id,
    reason: claim ? "claimed to decide" : "released",
    before: { claimed_by: a.claimed_by },
    after: { claimed_by: claim ? me : null },
  });
}

/**
 * `private.overturn_decision`: what trust undoes itself (a sanction lifted; a case's content restored, its
 * sanctions lifted and its penalty removed), and appeal.overturned for the owners of the other decisions. Returns the
 * outcome and the user sanctions lifted (identity lifts its half after the transaction's checks).
 */
async function overturn(tx: Tx, a: AppealRow, me: string, reason: string): Promise<{ outcome: Doc; lifted: SanctionRow[] }> {
  const note = `Appeal overturned: ${reason}`;
  if (a.decision_type === "sanction") {
    const s = await liftRow(tx, a.decision_id, me, note);
    return { outcome: { sanction_lifted: a.decision_id }, lifted: [s] };
  }
  if (a.decision_type === "report_case") {
    const [c] = await tx<{ id: string; status: string; target_type: string; target_id: string }[]>`
      select id::text, status, target_type, target_id::text from trust.report_cases where id = ${a.decision_id}`;
    let outcome: Doc = {};
    const events = [];
    if (c && c.status === "removed" && (c.target_type === "post" || c.target_type === "venture" || c.target_type === "idea")) {
      events.push({ type: "moderation.restored", subjects: [c.target_id], payload: { target_type: c.target_type, target_id: c.target_id, case_id: c.id } });
      outcome = c.target_type === "post" ? { post_restored: true } : c.target_type === "venture" ? { venture_restored: true } : { idea_restored: true };
    } else if (c && c.status === "removed") {
      // Removed comments and messages are blanked and cleared profile photos deleted: nothing to restore.
      outcome = { content_restored: false };
    }
    const lifted: SanctionRow[] = [];
    for (const s of await caseSanctions(tx, a.decision_id)) lifted.push(await liftRow(tx, s.id, me, note));
    const [p] = await tx<{ n: number }[]>`
      select count(*)::int as n from trust.audit_log l
       where l.service = 'trust' and l.target_type = 'report_case' and l.target_id = ${a.decision_id} and l.after ? 'severity'
         and l.action not in ('report.claim', 'report.release')`;
    events.push({ type: "case.overturned", subjects: [a.decision_id], payload: { case_id: a.decision_id } });
    await publish(tx, events as never);
    return { outcome: { ...outcome, penalties_removed: p!.n }, lifted };
  }
  await publish(tx, [{ type: "appeal.overturned", subjects: [a.decision_id], payload: { appeal_id: a.id, decision_type: a.decision_type, decision_id: a.decision_id, staff_id: me } }]);
  const outcome: Record<string, Doc> = {
    credential: { credential_approved: true },
    cv_revocation: { reissue_allowed: true },
    record_revocation: { reissued: true },
  };
  return { outcome: outcome[a.decision_type] ?? {}, lifted: [] };
}

/** `decide_appeal(id, outcome, reason)`: audited; appeal.decided for the appellant's notice. */
export async function decideAppeal(tx: Tx, me: string, roles: readonly Role[], id: string, outcome: string, reasonIn: string): Promise<SanctionRow[]> {
  const reason = reasonIn.trim();
  const a = await appealRow(tx, id, true);
  if (!a) throw refused("appeal_not_found");
  requireDecider(a, me, roles);
  if (a.status !== "pending") throw refused("appeal_final");
  if (a.claimed_by !== me) throw refused("claim_appeal_first");
  if (outcome !== "upheld" && outcome !== "overturned") throw refused("choose_outcome");
  if (Array.from(reason).length < 3) throw refused("give_reason");
  const done = outcome === "overturned" ? await overturn(tx, a, me, reason) : { outcome: {}, lifted: [] };
  await tx`
    update trust.appeals set status = ${outcome}, decided_by = ${me}, decided_at = now(), decision_reason = ${reason},
           outcome = ${JSON.stringify(done.outcome)}::text::jsonb where id = ${id}`;
  await audit(tx, {
    staffId: me,
    action: `appeal.${outcome}`,
    targetType: "appeal",
    targetId: id,
    reason,
    before: { status: a.status, decision_type: a.decision_type, decision_id: a.decision_id },
    after: { status: outcome, outcome: done.outcome },
  });
  await publish(tx, [
    { type: "appeal.decided", subjects: [id, a.appellant_id], payload: { appeal_id: id, appellant_id: a.appellant_id, decision_type: a.decision_type, outcome } },
  ]);
  return done.lifted;
}
