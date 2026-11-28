import { refused } from "../refusals";
import { audit, type Db, type Doc, type Tx } from "./db";

/**
 * The /ops audit view (ported from 20261026000000_ops_shell.sql): trust's own rows with before and after, and the
 * copy of every other service's audit.recorded (ids, action and target; the full row stays with its service, whose
 * name the row carries).
 */

export interface AuditFilter {
  staff: string | null;
  action: string | null;
  targetType: string | null;
  targetId: string | null;
  from: string | null;
  to: string | null;
  before: string | null;
}

const ROW = (db: Db) => db`jsonb_build_object(
  'id', a.id, 'staff_id', a.staff_id, 'staff_name', case when a.staff_id is not null then '$name:' || a.staff_id end, 'action', a.action,
  'target_type', a.target_type, 'target_id', a.target_id, 'reason', a.reason, 'before', a.before, 'after', a.after, 'created_at', a.created_at)
  || case when a.service <> 'trust' then jsonb_build_object('service', a.service) else '{}'::jsonb end`;

function where(db: Db, f: AuditFilter) {
  return db`(${f.staff}::uuid is null or l.staff_id = ${f.staff}::uuid)
    and (${f.action}::text is null or l.action = ${f.action})
    and (${f.targetType}::text is null or l.target_type = ${f.targetType})
    and (${f.targetId}::text is null or l.target_id = ${f.targetId})
    and (${f.from}::timestamptz is null or l.created_at >= ${f.from}::timestamptz)
    and (${f.to}::timestamptz is null or l.created_at < ${f.to}::timestamptz)
    and (${f.before}::timestamptz is null or l.created_at < ${f.before}::timestamptz)`;
}

export async function auditSearch(db: Db, f: AuditFilter, limit: number): Promise<Doc[]> {
  const n = Math.min(Math.max(limit || 50, 1), 200);
  const [r] = await db<{ v: Doc[] }[]>`
    select coalesce(jsonb_agg(${ROW(db)} order by a.created_at desc, a.id), '[]'::jsonb) as v
      from (select * from trust.audit_log l where ${where(db, f)} order by l.created_at desc, l.id limit ${n}) a`;
  return r!.v;
}

export async function auditFilters(db: Db): Promise<Doc> {
  const [r] = await db<{ v: Doc }[]>`
    select jsonb_build_object(
      'actions', coalesce((select jsonb_agg(x.action order by x.action) from (select distinct action from trust.audit_log) x), '[]'::jsonb),
      'target_types', coalesce((select jsonb_agg(x.target_type order by x.target_type) from (select distinct target_type from trust.audit_log) x), '[]'::jsonb),
      'staff', coalesce((select jsonb_agg(jsonb_build_object('id', x.staff_id, 'name', '$name:' || x.staff_id))
                           from (select distinct staff_id from trust.audit_log where staff_id is not null) x), '[]'::jsonb)) as v`;
  return r!.v;
}

/** `ops_audit_export`: super admins, up to 10,000 rows, the export itself audited. */
export async function auditExport(tx: Tx, me: string, reasonIn: string, f: AuditFilter): Promise<Doc[]> {
  const reason = reasonIn.trim();
  if (Array.from(reason).length < 3) throw refused("give_reason");
  const [r] = await tx<{ v: Doc[] }[]>`
    select coalesce(jsonb_agg(${ROW(tx)} order by a.created_at desc, a.id), '[]'::jsonb) as v
      from (select * from trust.audit_log l where ${where(tx, { ...f, targetId: null, before: null })} order by l.created_at desc, l.id limit 10000) a`;
  const filters = Object.fromEntries(
    Object.entries({ staff: f.staff, action: f.action, target_type: f.targetType, from: f.from, to: f.to }).filter(([, v]) => v !== null),
  );
  await audit(tx, { staffId: me, action: "audit.export", targetType: "audit_log", targetId: "export", reason, before: filters, after: { rows: r!.v.length } });
  return r!.v;
}

/** A copy of another service's audit row (audit.recorded; ids only). */
export async function copyAudit(tx: Tx, p: { id: string; service: string; staffId: string | null; action: string; targetType: string; targetId: string; at: string }): Promise<void> {
  await tx`
    insert into trust.audit_log (id, service, staff_id, action, target_type, target_id, created_at)
    values (${p.id}, ${p.service}, ${p.staffId}, ${p.action}, ${p.targetType}, ${p.targetId}, ${p.at})
    on conflict (id) do nothing`;
}
