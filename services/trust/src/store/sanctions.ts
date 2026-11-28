import { uuidv7 } from "@skilient/platform";
import type { Role } from "../authorize";
import { checkUserSanction } from "../domain/sanctions";
import { refused, refusedWith } from "../refusals";
import { audit, publish, type Db, type Doc, type Tx } from "./db";

/**
 * Sanctions (ported from 20261027000000_sanctions_appeals.sql). Trust records the sanction; identity applies its half
 * (sessions, token version, the ban) through its own command, called by the handler with the staff token; market
 * applies an organisation's (W11, from sanction.changed). A sanction is never edited, only lifted.
 */

export interface SanctionRow {
  id: string;
  user_id: string | null;
  org_id: string | null;
  kind: string;
  until: Date | null;
  per_day: number | null;
  reason: string;
  staff_id: string | null;
  case_id: string | null;
  created_at: Date;
  lifted_at: Date | null;
  lift_reason: string | null;
}

const COLUMNS = "id::text, user_id::text, org_id::text, kind, until, per_day, reason, staff_id::text, case_id::text, created_at, lifted_at, lift_reason";

/** `private.sanction_json`. */
export function sanctionJson(s: SanctionRow | null | undefined): Doc | null {
  if (!s) return null;
  const t = (d: Date | null) => (d ? new Date(d).toISOString().replace("Z", "+00:00") : null);
  return { id: s.id, kind: s.kind, until: t(s.until), per_day: s.per_day, reason: s.reason, staff_id: s.staff_id, case_id: s.case_id, lifted_at: t(s.lifted_at), lift_reason: s.lift_reason };
}

/** `private.active_restriction(user)`: the suspension or ban in force (a ban first, then the latest end). */
export async function activeRestriction(db: Db, userId: string): Promise<SanctionRow | null> {
  const [s] = await db.unsafe<SanctionRow[]>(
    `select ${COLUMNS} from trust.sanctions
      where user_id = $1 and kind in ('suspend', 'ban') and lifted_at is null and (until is null or until > now())
      order by kind = 'ban' desc, until desc nulls first limit 1`,
    [userId],
  );
  return s ?? null;
}

export async function sanctionById(db: Db, id: string, lock = false): Promise<SanctionRow | null> {
  const [s] = await db.unsafe<SanctionRow[]>(`select ${COLUMNS} from trust.sanctions where id = $1${lock ? " for update" : ""}`, [id]);
  return s ?? null;
}

const changed = (s: SanctionRow, lifted: boolean) => ({
  type: "sanction.changed",
  subjects: [s.id, ...(s.user_id ? [s.user_id] : [])],
  payload: {
    sanction_id: s.id,
    user_id: s.user_id,
    org_id: s.org_id,
    kind: s.kind,
    until: s.until ? new Date(s.until).toISOString() : null,
    per_day: s.per_day,
    lifted,
    case_id: s.case_id,
  },
});

/**
 * `sanction_user` after the checks that need no data: the case, one restriction at a time, the row, its audit and
 * its event. `exists` says whether the account is known (identity's and people's answer, read by the handler).
 */
export async function sanctionUser(
  tx: Tx,
  p: { me: string; roles: readonly Role[]; userId: string; kind: string; until: Date | null; reason: string; caseId: string | null; exists: boolean; now: Date },
): Promise<SanctionRow> {
  const reason = p.reason.trim();
  checkUserSanction({ me: p.me, roles: p.roles, userId: p.userId, kind: p.kind, until: p.until, reason, now: p.now, exists: p.exists });
  if (p.caseId) {
    const [c] = await tx`select 1 from trust.report_cases where id = ${p.caseId} and owner_id = ${p.userId}`;
    if (!c) throw refused("case_not_owner");
  }
  await tx`select pg_advisory_xact_lock(hashtext('trust.sanction:' || ${p.userId}))`;
  const current = await activeRestriction(tx, p.userId);
  if (p.kind !== "warn" && current) throw refusedWith("already_restricted", current.kind);
  const id = uuidv7();
  const [s] = await tx.unsafe<SanctionRow[]>(
    `insert into trust.sanctions (id, user_id, kind, until, reason, staff_id, case_id) values ($1, $2, $3, $4, $5, $6, $7) returning ${COLUMNS}`,
    [id, p.userId, p.kind, p.until, reason, p.me, p.caseId],
  );
  const after = (await activeRestriction(tx, p.userId)) ?? current;
  await audit(tx, {
    staffId: p.me,
    action: `sanction.${p.kind}`,
    targetType: "user",
    targetId: p.userId,
    reason,
    before: { active: sanctionJson(current) },
    after: { active: sanctionJson(after), sanction: sanctionJson(s) },
  });
  await publish(tx, [changed(s!, false)]);
  return s!;
}

/** `sanction_org` (accounts staff): a suspension or a throttle; market applies it (W11). */
export async function sanctionOrg(tx: Tx, p: { me: string; orgId: string; kind: string; until: Date | null; perDay: number | null; reason: string }): Promise<SanctionRow> {
  const reason = p.reason.trim();
  if (Array.from(reason).length < 3) throw refused("give_reason");
  if (p.kind !== "suspend" && p.kind !== "throttle") throw refused("choose_org_kind");
  if (p.kind === "throttle" && (!p.perDay || p.perDay < 1)) throw refused("invalid_input");
  const id = uuidv7();
  const [s] = await tx.unsafe<SanctionRow[]>(
    `insert into trust.sanctions (id, org_id, kind, until, per_day, reason, staff_id) values ($1, $2, $3, $4, $5, $6, $7) returning ${COLUMNS}`,
    [id, p.orgId, p.kind, p.until, p.kind === "throttle" ? p.perDay : null, reason, p.me],
  );
  await audit(tx, { staffId: p.me, action: `sanction.org_${p.kind}`, targetType: "org", targetId: p.orgId, reason, before: null, after: { sanction: sanctionJson(s) } });
  await publish(tx, [changed(s!, false)]);
  return s!;
}

/** `private.lift_sanction_row`: lifted once; sanction.changed (identity's half is lifted by the caller). */
export async function liftRow(tx: Tx, id: string, staffId: string, reason: string): Promise<SanctionRow> {
  const [s] = await tx.unsafe<SanctionRow[]>(
    `update trust.sanctions set lifted_at = now(), lifted_by = $2, lift_reason = $3 where id = $1 and lifted_at is null returning ${COLUMNS}`,
    [id, staffId, reason],
  );
  if (!s) throw refused("already_lifted");
  await publish(tx, [changed(s, true)]);
  return s;
}

/** `lift_sanction(id, reason)`: role per kind; audited before and after. */
export async function liftSanction(tx: Tx, p: { me: string; roles: readonly Role[]; id: string; reason: string }): Promise<SanctionRow> {
  const reason = p.reason.trim();
  if (Array.from(reason).length < 3) throw refused("give_reason");
  const s = await sanctionById(tx, p.id, true);
  if (!s) throw refused("sanction_not_found");
  const has = (r: Role) => p.roles.includes(r) || p.roles.includes("super_admin");
  if ((s.org_id && !has("accounts")) || (s.kind === "ban" && !has("super_admin")) || (s.user_id && s.kind !== "ban" && !has("moderator"))) throw refused("lift_role");
  if (s.lifted_at === null && s.until !== null && new Date(s.until) <= new Date()) throw refused("sanction_ended");
  const after = await liftRow(tx, p.id, p.me, reason);
  await audit(tx, { staffId: p.me, action: "sanction.lift", targetType: "sanction", targetId: p.id, reason, before: sanctionJson(s), after: sanctionJson(after) });
  return after;
}

/** `ops_sanctions(active)`: user sanctions for moderators, organisation ones for accounts staff. */
export async function opsSanctions(db: Db, me: string, active: boolean, users: boolean, orgs: boolean): Promise<Doc[]> {
  const [r] = await db<{ v: Doc[] }[]>`
    select coalesce(jsonb_agg(jsonb_build_object(
             'id', s.id, 'kind', s.kind, 'until', s.until, 'per_day', s.per_day, 'reason', s.reason, 'created_at', s.created_at,
             'lifted_at', s.lifted_at, 'lift_reason', s.lift_reason, 'case_id', s.case_id,
             'user_id', s.user_id, 'user_name', case when s.user_id is not null then '$name:' || s.user_id end,
             'org_id', s.org_id, 'org_name', null,
             'staff_name', case when s.staff_id is not null then '$name:' || s.staff_id end, 'staff_is_me', s.staff_id = ${me}::uuid)
             order by s.created_at desc), '[]'::jsonb) as v
      from (select * from trust.sanctions s
             where case when ${active} then s.lifted_at is null and (s.until is null or s.until > now()) and s.kind <> 'warn'
                        else s.created_at > now() - interval '90 days' end
               and ((s.org_id is not null and ${orgs}) or (s.user_id is not null and ${users}))
             order by s.created_at desc limit 500) s`;
  return r!.v;
}

/** `my_restriction()`. */
export async function myRestriction(db: Db, me: string): Promise<Doc | null> {
  const s = await activeRestriction(db, me);
  if (!s) return null;
  return { id: s.id, kind: s.kind, until: s.until ? new Date(s.until).toISOString().replace("Z", "+00:00") : null, reason: s.reason };
}

/** Lifts what a case's warnings and suspensions put in place (an overturned case). */
export async function caseSanctions(tx: Tx, caseId: string): Promise<SanctionRow[]> {
  return tx.unsafe<SanctionRow[]>(`select ${COLUMNS} from trust.sanctions where case_id = $1 and lifted_at is null order by created_at for update`, [caseId]).then((r) => [...r]);
}
