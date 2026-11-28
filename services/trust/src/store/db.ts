import { appendEvents, uuidv7, type NewEvent } from "@skilient/platform";
import type postgres from "postgres";

export type Tx = postgres.TransactionSql;
export type Db = postgres.Sql | postgres.TransactionSql;
export type Doc = Record<string, unknown>;

export async function publish(tx: Tx, events: NewEvent[]): Promise<void> {
  if (events.length) await appendEvents(tx, events);
}

export interface AuditRow {
  staffId: string;
  action: string;
  targetType: string;
  targetId: string;
  reason: string | null;
  before: unknown;
  after: unknown;
}

/**
 * One audit row for a staff write, in the write's transaction, with the state before and after (the stack's
 * ops_audit_log). Trust's own rows are the /ops audit view's full rows; other services' come as copies.
 */
export async function audit(tx: Tx, row: AuditRow): Promise<string> {
  const id = uuidv7();
  await tx`
    insert into trust.audit_log (id, service, staff_id, action, target_type, target_id, reason, before, after)
    values (${id}, 'trust', ${row.staffId}, ${row.action}, ${row.targetType}, ${row.targetId}, ${row.reason},
            ${row.before === null || row.before === undefined ? null : JSON.stringify(row.before)}::text::jsonb,
            ${row.after === null || row.after === undefined ? null : JSON.stringify(row.after)}::text::jsonb)`;
  return id;
}

/** The first `n` characters of what a snapshot quotes (body, bio or title), as the stack's excerpts. */
export function excerptOf(snapshot: Doc, n: number): string {
  const v = snapshot["body"] ?? snapshot["bio"] ?? snapshot["title"] ?? "";
  return Array.from(typeof v === "string" ? v : "").slice(0, n).join("");
}

/** A timestamp as the stack's jsonb showed it (UTC, microseconds, +00:00). */
export function stamp(d: Date | string | null | undefined): string | null {
  if (d === null || d === undefined) return null;
  const x = d instanceof Date ? d : new Date(d);
  return x.toISOString().replace("Z", "+00:00");
}
