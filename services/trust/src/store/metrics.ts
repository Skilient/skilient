import type { Db, Doc, Tx } from "./db";

/**
 * Ops metrics (the stack's ops_metrics_mv and ops_metric_snapshots), kept from events instead of a materialised view
 * over other services' tables: signups per day by role (user.created), posts (post.created) and messages
 * (message.sent) per day, the latest ranking runs (ranking.published), and an hourly backlog of trust's queues.
 * Series that need market's or billing's data (contacts, hires, MRR) wait for W11 and W12.
 */

/** Adds one to a day's count (Asia/Karachi days, as the stack's series). */
export async function bump(tx: Tx, metric: string, label: string, at: string): Promise<void> {
  await tx`
    insert into trust.metric_counts (day, metric, label, value)
    values ((${at}::timestamptz at time zone 'Asia/Karachi')::date, ${metric}, ${label}, 1)
    on conflict (metric, day, label) do update set value = trust.metric_counts.value + 1`;
}

export async function rankingRun(tx: Tx, p: { runOn: string; students: number; held: number }): Promise<void> {
  await tx`
    insert into trust.metric_snapshots (taken_at, metric, label, value) values
      (${p.runOn}::date, 'ranking_runs', 'students', ${p.students}), (${p.runOn}::date, 'ranking_runs', 'held', ${p.held})
    on conflict (metric, taken_at, label) do update set value = excluded.value`;
}

/** The hourly backlog of trust's own queues (refresh_ops_metrics' backlog). */
export async function snapshotBacklog(tx: Tx): Promise<number> {
  const r = await tx`
    insert into trust.metric_snapshots (taken_at, metric, label, value)
    select date_trunc('hour', now()), 'backlog', q.label, q.n from (
      select 'reports' as label, (select count(*) from trust.report_cases where status = 'open')::int as n
      union all select 'appeals', (select count(*) from trust.appeals where status = 'pending')::int
      union all select 'feedback', (select count(*) from trust.feedback where status in ('received', 'reviewing'))::int) q
    on conflict (metric, taken_at, label) do update set value = excluded.value`;
  await tx`delete from trust.metric_snapshots where taken_at < now() - interval '400 days'`;
  await tx`delete from trust.metric_counts where day < current_date - 400`;
  return r.count;
}

/** `ops_metrics()`: the series web's /ops/metrics draws. */
export async function opsMetrics(db: Db): Promise<Doc> {
  const [r] = await db<{ v: Doc }[]>`
    with days as (select ((now() at time zone 'Asia/Karachi')::date - g)::date as day from generate_series(0, 89) g)
    select jsonb_build_object(
      'signups', (select jsonb_agg(jsonb_build_object('day', d.day,
                    'student', coalesce((select value from trust.metric_counts m where m.metric = 'signups' and m.day = d.day and m.label = 'student'), 0),
                    'faculty', coalesce((select value from trust.metric_counts m where m.metric = 'signups' and m.day = d.day and m.label = 'faculty'), 0),
                    'recruiter', coalesce((select value from trust.metric_counts m where m.metric = 'signups' and m.day = d.day and m.label = 'recruiter'), 0),
                    'official', coalesce((select sum(value) from trust.metric_counts m where m.metric = 'signups' and m.day = d.day
                                            and m.label not in ('student', 'faculty', 'recruiter')), 0)) order by d.day) from days d),
      'activity', (select jsonb_agg(jsonb_build_object('day', d.day,
                    'posts', coalesce((select sum(value) from trust.metric_counts m where m.metric = 'posts' and m.day = d.day), 0),
                    'messages', coalesce((select sum(value) from trust.metric_counts m where m.metric = 'messages' and m.day = d.day), 0)) order by d.day) from days d),
      'ranking_runs', coalesce((select jsonb_agg(jsonb_build_object('day', s.taken_at, 'label', s.label, 'value', s.value) order by s.taken_at, s.label)
                                  from trust.metric_snapshots s where s.metric = 'ranking_runs' and s.taken_at > now() - interval '90 days'), '[]'::jsonb),
      'backlog', coalesce((select jsonb_agg(jsonb_build_object('at', s.taken_at, 'label', s.label, 'value', s.value) order by s.taken_at, s.label)
                             from trust.metric_snapshots s where s.metric = 'backlog' and s.taken_at > now() - interval '14 days'), '[]'::jsonb),
      'refreshed', now()) as v`;
  return r!.v;
}
