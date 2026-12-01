import { appendEvents, rateLimit, uuidv7, type NewEvent } from "@skilient/platform";
import type postgres from "postgres";
import { refused, type RefusalReason } from "../refusals";

export type Tx = postgres.TransactionSql;
export type Db = postgres.Sql | Tx;
export type Row = Record<string, unknown>;

export async function publish(tx: Tx, events: NewEvent[]): Promise<void> {
  if (events.length) await appendEvents(tx, events);
}

/** `private.rate_limit(key, n, window)`: refuses with the stack's "rate limited" once the window is full. */
export async function limit(tx: Tx, key: string, n: number, seconds: number, reason: RefusalReason = "rate_limited"): Promise<void> {
  if (!(await rateLimit(tx, key, n, seconds))) throw refused(reason);
}

/** A timestamp as the stack's jsonb showed it (UTC, microseconds, +00:00). */
export function stamp(d: Date | string | null | undefined): string | null {
  if (d === null || d === undefined) return null;
  const x = d instanceof Date ? d : new Date(d);
  return x.toISOString().replace("Z", "+00:00");
}

export async function now(db: Db): Promise<Date> {
  const [r] = await db<{ now: Date }[]>`select now()`;
  return r!.now;
}

// ---------------------------------------------------------------------------
// Staff audit (ops_audit_log on the stack): market's rows, copied to trust's /ops view by audit.recorded.
// ---------------------------------------------------------------------------
export interface AuditRow {
  staffId: string;
  action: string;
  targetType: string;
  targetId: string;
  reason: string | null;
  before: unknown;
  after: unknown;
}

export async function audit(tx: Tx, row: AuditRow): Promise<void> {
  const id = uuidv7();
  await tx`
    insert into market.audit_log (id, staff_id, action, target_type, target_id, reason, before, after)
    values (${id}, ${row.staffId}, ${row.action}, ${row.targetType}, ${row.targetId}, ${row.reason},
            ${row.before == null ? null : JSON.stringify(row.before)}::text::jsonb, ${row.after == null ? null : JSON.stringify(row.after)}::text::jsonb)`;
  await publish(tx, [{ type: "audit.recorded", subjects: [row.staffId], payload: { audit_id: id, action: row.action, target_type: row.targetType, target_id: row.targetId } }]);
}

/** `private.uni_audit(university, action, target type, target id, detail)`: the university's own log. */
export async function uniAudit(tx: Tx, p: { universityId: string; actorId: string | null; action: string; targetType: string; targetId: string | null; detail?: Row }): Promise<void> {
  await tx`
    insert into market.university_audit_log (university_id, actor_id, action, target_type, target_id, detail)
    values (${p.universityId}, ${p.actorId}, ${p.action}, ${p.targetType}, ${p.targetId}, ${JSON.stringify(p.detail ?? {})}::text::jsonb)`;
}

/** `private.org_log(org, student, kind)`: the organisation's activity (analytics, response stats). */
export async function orgLog(tx: Tx, orgId: string, actorId: string | null, studentId: string | null, kind: string): Promise<void> {
  await tx`insert into market.org_events (org_id, actor_id, student_id, kind) values (${orgId}, ${actorId}, ${studentId}, ${kind})`;
}

// ---------------------------------------------------------------------------
// Settings, entitlements and quotas
// ---------------------------------------------------------------------------
export async function config<T>(db: Db, key: string): Promise<T> {
  const [r] = await db<{ value: T }[]>`select value from market.config where key = ${key}`;
  return r!.value;
}

export interface RecruitLimits {
  invite_days: number;
  max_message: number;
  min_message: number;
  daily_contacts: number;
  spam_decline_rate: number;
  spam_min_requests: number;
  contact_expiry_days: number;
  decline_cooloff_days: number;
}
export const recruitLimits = (db: Db) => config<RecruitLimits>(db, "recruit.limits");

/** The portals flag (config.portals_changed): with a portal off, every one of its methods refuses as a 404. */
export interface Portals {
  recruiter: boolean;
  university: boolean;
  faculty: boolean;
}
export async function portals(db: Db): Promise<Portals> {
  const v = await config<Partial<Portals>>(db, "portals.enabled");
  return { recruiter: v.recruiter === true, university: v.university === true, faculty: v.faculty === true };
}
export async function requirePortal(db: Db, portal: "recruiter" | "university"): Promise<void> {
  if (!(await portals(db))[portal]) throw refused("portal_closed");
}

/** A grant's value (entitlement.changed copy); null when none (fail-closed until billing, W12, publishes). */
export async function grant(db: Db, subjectId: string | null, key: string): Promise<unknown> {
  if (!subjectId) return null;
  const [r] = await db<{ value: unknown }[]>`select value from market.entitlements where subject_id = ${subjectId} and key = ${key}`;
  const v = r?.value;
  return v === undefined || v === null || v === false || v === 0 ? null : v;
}
export async function entitled(db: Db, subjectId: string | null, key: string): Promise<boolean> {
  return (await grant(db, subjectId, key)) !== null;
}
/** `org_limit(key)` / `uni_limit(key)`: a numeric grant, or null (no grant). */
export async function limitOf(db: Db, subjectId: string | null, key: string): Promise<number | null> {
  const v = await grant(db, subjectId, key);
  if (v === true) return 2147483647;
  return typeof v === "number" ? v : null;
}

const periodStart = (d: Date) => new Date(Date.UTC(d.getUTCFullYear(), d.getUTCMonth(), 1)).toISOString().slice(0, 10);

/**
 * `consume_quota(subject, key, n)`: takes n from this month's allowance under a row lock, or refuses with the
 * stack's PT402 wording. Billing (W12) owns prices and plans; market counts usage against the copied grant.
 */
export async function consumeQuota(tx: Tx, subjectId: string, key: string, n = 1): Promise<void> {
  const cap = await limitOf(tx, subjectId, key);
  if (cap === null) throw refused("upgrade_required");
  const at = periodStart(await now(tx));
  await tx`insert into market.quota_usage (subject_id, key, period_start) values (${subjectId}, ${key}, ${at}) on conflict do nothing`;
  const [u] = await tx<{ used: number }[]>`
    select used from market.quota_usage where subject_id = ${subjectId} and key = ${key} and period_start = ${at} for update`;
  if (u!.used + n > cap) throw refused("quota_used_up");
  await tx`update market.quota_usage set used = used + ${n} where subject_id = ${subjectId} and key = ${key} and period_start = ${at}`;
}
/** `release_quota`: gives n back (a declined or expired contact request). */
export async function releaseQuota(tx: Tx, subjectId: string, key: string, n = 1): Promise<void> {
  const at = periodStart(await now(tx));
  await tx`update market.quota_usage set used = greatest(used - ${n}, 0) where subject_id = ${subjectId} and key = ${key} and period_start = ${at}`;
}

// ---------------------------------------------------------------------------
// People's facts (profile.updated copy)
// ---------------------------------------------------------------------------
export interface Member {
  user_id: string;
  role: string;
  university_id: string | null;
  department_id: string | null;
  graduation_year: number | null;
  status: string;
  onboarding_complete: boolean;
  recruiter_visible: boolean;
}
export async function member(db: Db, userId: string | null): Promise<Member | undefined> {
  if (!userId) return undefined;
  const [m] = await db<Member[]>`
    select user_id::text, role, university_id::text, department_id::text, graduation_year, status, onboarding_complete, recruiter_visible
      from market.members where user_id = ${userId}`;
  return m;
}

/** Whether `err` is a unique violation (a racing insert). */
export const isUnique = (err: unknown) => (err as { code?: string }).code === "23505";
