import type postgres from "postgres";
import type { TableMapDoc } from "./table-map";

/**
 * Platform plumbing carry-over (docs/azure/prd.md, "Implementation plan" §2):
 *  - `pg_cron` last-run times -> `platform.schedules.last_run_at`
 *  - any remaining `pgmq` messages -> `platform.jobs` under the owning service's role
 */
export interface ScheduleCarryoverReport {
  updated: number;
  missingSourceCatalog: boolean;
  details: { source: string; owner: string; name: string; lastRunAt: string }[];
}

export interface PgmqCarryoverReport {
  requeued: number;
  missingPgmqSchema: boolean;
  perQueue: Record<string, number>;
}

/**
 * Reads the most recent `start_time` for each mapped `pg_cron` job from `cron.job` + `cron.job_run_details`
 * on the source database and carries it into `platform.schedules.last_run_at` on the target database.
 * Uses each service's own DB role (`targetSqls[service]`) so RLS policies on `platform.schedules` pass.
 */
export async function carryOverSchedules(
  sourceSql: postgres.Sql,
  targetSqls: Readonly<Record<string, postgres.Sql>>,
  doc: TableMapDoc,
): Promise<ScheduleCarryoverReport> {
  const report: ScheduleCarryoverReport = { updated: 0, missingSourceCatalog: false, details: [] };
  const [hasCron] = await sourceSql<{ ok: boolean }[]>`
    select exists(
      select 1 from information_schema.tables where table_schema = 'cron' and table_name = 'job'
    ) as ok`;
  if (!hasCron?.ok) {
    report.missingSourceCatalog = true;
    return report;
  }

  const runs = await sourceSql<{ jobname: string; last_run_at: Date | string }[]>`
    select j.jobname, max(d.start_time) as last_run_at
      from cron.job j
      join cron.job_run_details d on d.jobid = j.jobid
     where d.status = 'succeeded'
     group by j.jobname`;
  const byName = new Map(runs.map((r) => [r.jobname, new Date(r.last_run_at).toISOString()]));

  for (const entry of doc.cron_map) {
    if ("dropped" in entry) continue;
    const lastRunAt = byName.get(entry.source);
    if (!lastRunAt) continue;
    const service = entry.owner.replace(/^svc_/, "");
    const svcSql = targetSqls[service];
    if (!svcSql) continue;
    const res = await svcSql`
      update platform.schedules
         set last_run_at = ${lastRunAt}::timestamptz
       where owner = ${entry.owner} and name = ${entry.name}
         and (last_run_at is null or last_run_at < ${lastRunAt}::timestamptz)`;
    if (res.count > 0) {
      report.updated += res.count;
      report.details.push({ source: entry.source, owner: entry.owner, name: entry.name, lastRunAt });
    }
  }
  return report;
}

/**
 * Inspects every `pgmq` queue in `table-map.yaml`'s `queue_map`. Queues are drained before the freeze,
 * so they should be empty; any leftover unread messages are re-queued into `platform.jobs` under the
 * owning service's role with a deterministic `dedupe_key`.
 */
export async function requeuePgmqLeftovers(
  sourceSql: postgres.Sql,
  targetSqls: Readonly<Record<string, postgres.Sql>>,
  doc: TableMapDoc,
): Promise<PgmqCarryoverReport> {
  const report: PgmqCarryoverReport = { requeued: 0, missingPgmqSchema: false, perQueue: {} };
  const [hasPgmq] = await sourceSql<{ ok: boolean }[]>`
    select exists(select 1 from information_schema.schemata where schema_name = 'pgmq') as ok`;
  if (!hasPgmq?.ok) {
    report.missingPgmqSchema = true;
    return report;
  }

  for (const entry of doc.queue_map) {
    const qTable = `q_${entry.queue}`;
    const [exists] = await sourceSql<{ ok: boolean }[]>`
      select exists(
        select 1 from information_schema.tables where table_schema = 'pgmq' and table_name = ${qTable}
      ) as ok`;
    if (!exists?.ok) {
      report.perQueue[entry.queue] = 0;
      continue;
    }

    const msgs = await sourceSql.unsafe<{ msg_id: string | number; message: Record<string, unknown>; enqueued_at: Date | string }[]>(
      `select msg_id, message, enqueued_at from pgmq."${qTable}" order by msg_id`,
    );
    const service = entry.owner.replace(/^svc_/, "");
    const svcSql = targetSqls[service];
    let count = 0;
    if (svcSql && msgs.length > 0) {
      for (const m of msgs) {
        const dedupeKey = `cutover-pgmq:${entry.queue}:${String(m.msg_id)}`;
        const payload = m.message && typeof m.message === "object" && !Array.isArray(m.message) ? m.message : { value: m.message };
        const res = await svcSql`
          insert into platform.jobs (owner, kind, payload, status, run_at, dedupe_key)
          values (${entry.owner}, ${entry.kind}, ${svcSql.json(payload as postgres.JSONValue)}, 'queued', now(), ${dedupeKey})
          on conflict (owner, dedupe_key) do nothing`;
        count += res.count;
      }
    }
    report.perQueue[entry.queue] = count;
    report.requeued += count;
  }
  return report;
}
