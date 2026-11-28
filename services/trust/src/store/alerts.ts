import { refused } from "../refusals";
import { configValue } from "./config";
import type { Db, Tx } from "./db";

/**
 * Service signals, web vitals, email delivery receipts and the watchdog (ported from 20261105000000_alerts.sql).
 * The conditions are the stack's, read from what trust can see: platform job health instead of pg_cron and pgmq,
 * trust's own signals and vitals, and the database's connections and size. Storage against its quota and the
 * billing tables are watched by Azure Monitor and billing (W12).
 */

export interface Limits {
  inp_ms: number;
  lcp_ms: number;
  bounce_rate: number;
  storage_ratio: number;
  cooldown_hours: number;
  database_bytes: number;
  github_headroom: number;
  connections_ratio: number;
  vitals_min_sample: number;
  vitals_daily_cap: number;
  bounce_min_sample: number;
  queue_stuck_minutes: number;
  job_slow_minutes: number;
}
const DEFAULTS: Limits = {
  inp_ms: 200,
  lcp_ms: 2500,
  bounce_rate: 0.05,
  storage_ratio: 0.8,
  cooldown_hours: 6,
  database_bytes: 524288000,
  github_headroom: 0.2,
  connections_ratio: 0.8,
  vitals_min_sample: 50,
  vitals_daily_cap: 20000,
  bounce_min_sample: 20,
  queue_stuck_minutes: 15,
  job_slow_minutes: 30,
};
export const limits = async (db: Db): Promise<Limits> => ({ ...DEFAULTS, ...(await configValue<Partial<Limits>>(db, "alerts.limits", {})) });

const SIGNAL = /^[a-z][a-z0-9_]{1,40}$/;
export async function recordSignal(tx: Tx, kind: string, value: number): Promise<void> {
  if (!SIGNAL.test(kind) || !Number.isFinite(value)) throw refused("invalid_input");
  await tx`insert into trust.service_signals (kind, value) values (${kind}, ${value})`;
}

const ROUTE = /^\/[A-Za-z0-9/:_.-]{0,120}$/;
/** `record_web_vitals`: a known route shape and metrics; silently capped per day. */
export async function recordVitals(tx: Tx, route: string, metrics: unknown): Promise<void> {
  if (!ROUTE.test(route) || !metrics || typeof metrics !== "object" || Array.isArray(metrics)) throw refused("bad_vitals");
  const entries = Object.entries(metrics as Record<string, unknown>);
  for (const [k, v] of entries) if (!["LCP", "INP", "CLS"].includes(k) || typeof v !== "number" || v < 0 || v >= 600000) throw refused("bad_vitals");
  const cap = (await limits(tx)).vitals_daily_cap;
  const [c] = await tx<{ n: number }[]>`select count(*)::int as n from trust.web_vitals where created_at > now() - interval '1 day'`;
  if (c!.n >= cap) return;
  for (const [k, v] of entries) await tx`insert into trust.web_vitals (route, metric, value) values (${route}, ${k}, ${v as number})`;
}

/** `record_brevo_email_signal`, now Azure's delivery reports: counted once per report. */
export async function recordEmail(tx: Tx, key: string, kind: string): Promise<void> {
  if (kind !== "email_delivered" && kind !== "email_bounced") throw refused("bad_email_signal");
  if (!/^[0-9a-f]{64}$/.test(key)) throw refused("invalid_input");
  const r = await tx`insert into trust.email_receipts (event_key) values (${key}) on conflict do nothing`;
  if (r.count === 1) await recordSignal(tx, kind, 1);
}

export interface Condition {
  key: string;
  title: string;
  detail: string;
}
const pkt = (d: Date) => new Date(d.getTime() + 5 * 3600 * 1000).toISOString().slice(0, 16).replace("T", " ");

/** `alert_conditions()`. */
export async function conditions(db: Db): Promise<Condition[]> {
  const L = await limits(db);
  const out: Condition[] = [];
  for (const j of await db<{ owner: string; kind: string; problem: string; since: Date; detail: string }[]>`
    select owner, kind, problem, since, detail from platform.job_health(${L.queue_stuck_minutes}, ${L.job_slow_minutes})`) {
    const name = `${j.owner.replace(/^svc_/, "")}:${j.kind}`;
    if (j.problem === "failed") out.push({ key: `job_failed:${name}`, title: `Scheduled job failed: ${name}`, detail: `job: ${j.detail}` });
    else if (j.problem === "stuck") out.push({ key: `queue_stuck:${name}`, title: `Queue not draining: ${name}`, detail: `A job has waited since ${pkt(j.since)} PKT (${j.detail}). Is its service running?` });
    else if (j.problem === "slow") out.push({ key: `job_slow:${name}`, title: `Scheduled job running long: ${name}`, detail: `Lease ended ${pkt(j.since)} PKT (${j.detail}).` });
    else out.push({ key: `job_missed:${name}`, title: `Scheduled job missed its schedule: ${name}`, detail: `Due ${pkt(j.since)} PKT; ${j.detail}.` });
  }
  const [s] = await db<{ billing: number; bounced: number; total: number; headroom: number | null; lcp: number | null; lcp_n: number; inp: number | null; inp_n: number; conns: number; size: number }[]>`
    select (select count(*)::int from trust.service_signals where kind in ('billing_webhook_rejected', 'billing_webhook_error') and created_at > now() - interval '15 minutes') as billing,
           (select count(*)::int from trust.service_signals where kind = 'email_bounced' and created_at > now() - interval '1 day') as bounced,
           (select count(*)::int from trust.service_signals where kind in ('email_delivered', 'email_bounced') and created_at > now() - interval '1 day') as total,
           (select min(value)::float from trust.service_signals where kind = 'github_headroom' and created_at > now() - interval '15 minutes') as headroom,
           (select percentile_cont(0.75) within group (order by value) from trust.web_vitals where metric = 'LCP' and created_at > now() - interval '1 day') as lcp,
           (select count(*)::int from trust.web_vitals where metric = 'LCP' and created_at > now() - interval '1 day') as lcp_n,
           (select percentile_cont(0.75) within group (order by value) from trust.web_vitals where metric = 'INP' and created_at > now() - interval '1 day') as inp,
           (select count(*)::int from trust.web_vitals where metric = 'INP' and created_at > now() - interval '1 day') as inp_n,
           (select count(*)::float / current_setting('max_connections')::float from pg_catalog.pg_stat_activity) as conns,
           pg_catalog.pg_database_size(current_database())::float as size`;
  const x = s!;
  if (x.billing > 0) out.push({ key: "payments_webhook", title: "Payment webhooks failing", detail: `${x.billing} gateway webhook(s) refused or failed in the last 15 minutes (bad signature, old timestamp or storage error).` });
  if (x.conns > L.connections_ratio) out.push({ key: "db_connections", title: "Database connections high", detail: `${Math.round(x.conns * 100)}% of max_connections in use.` });
  if (x.size / L.database_bytes > L.storage_ratio)
    out.push({ key: "db_size", title: "Database near its size limit", detail: `${Math.round((x.size / L.database_bytes) * 100)}% of the plan's database size (alerts.limits.database_bytes).` });
  if (x.total >= L.bounce_min_sample && x.bounced / x.total > L.bounce_rate)
    out.push({ key: "email_bounce", title: "Email bounce rate high", detail: `${Math.round((x.bounced / x.total) * 1000) / 10}% of ${x.total} emails bounced in the last day.` });
  if (x.headroom !== null && x.headroom < L.github_headroom)
    out.push({ key: "github_headroom", title: "GitHub rate limit nearly used", detail: `${Math.round(x.headroom * 100)}% of a GitHub token's hourly budget left. Imports slow down until it resets.` });
  if (x.lcp_n >= L.vitals_min_sample && x.lcp !== null && x.lcp > L.lcp_ms)
    out.push({ key: "perf_lcp", title: "Pages loading slowly (LCP)", detail: `p75 Largest Contentful Paint ${Math.round(x.lcp)} ms over the last day (${x.lcp_n} samples); target ${L.lcp_ms} ms.` });
  if (x.inp_n >= L.vitals_min_sample && x.inp !== null && x.inp > L.inp_ms)
    out.push({ key: "perf_inp", title: "Pages responding slowly (INP)", detail: `p75 Interaction to Next Paint ${Math.round(x.inp)} ms over the last day (${x.inp_n} samples); target ${L.inp_ms} ms.` });
  return out;
}

export interface AlertEmail {
  key: string;
  state: "firing" | "resolved";
  title: string;
  detail: string;
  since: string;
}

/**
 * `job_watchdog()`'s state machine: a condition fires once, again after the cooldown while it lasts, and sends a
 * resolved notice when it clears (only if it was ever sent). Returns the emails to queue with notify.
 */
export async function watchdog(tx: Tx, found: Condition[]): Promise<AlertEmail[]> {
  const L = await limits(tx);
  const now = (await tx<{ now: Date }[]>`select now()`)[0]!.now;
  const out: AlertEmail[] = [];
  const seen = new Map(found.map((c) => [c.key, c]));
  for (const c of seen.values()) {
    const [st] = await tx<{ first_seen_at: Date; last_sent_at: Date | null }[]>`
      insert into trust.alert_state as s (key, title, detail) values (${c.key}, ${c.title}, ${c.detail})
      on conflict (key) do update set title = excluded.title, detail = excluded.detail, last_seen_at = now(),
        first_seen_at = case when s.resolved_at is not null then now() else s.first_seen_at end,
        last_sent_at = case when s.resolved_at is not null then null else s.last_sent_at end,
        resolved_at = null
      returning first_seen_at, last_sent_at`;
    if (!st!.last_sent_at || st!.last_sent_at.getTime() < now.getTime() - L.cooldown_hours * 3600 * 1000) {
      out.push({ key: c.key, state: "firing", title: c.title, detail: c.detail, since: st!.first_seen_at.toISOString() });
      await tx`update trust.alert_state set last_sent_at = now() where key = ${c.key}`;
    }
  }
  const cleared = await tx<{ key: string; title: string; detail: string; first_seen_at: Date; last_sent_at: Date | null }[]>`
    update trust.alert_state set resolved_at = now() where resolved_at is null and last_seen_at < ${now}
    returning key, title, detail, first_seen_at, last_sent_at`;
  for (const c of cleared) if (c.last_sent_at) out.push({ key: c.key, state: "resolved", title: c.title, detail: c.detail, since: c.first_seen_at.toISOString() });
  return out;
}

/** `purge_monitoring()`: signals and vitals older than 30 days, receipts older than 90, resolved alerts older than 90. */
export async function purgeMonitoring(tx: Tx): Promise<number> {
  const a = await tx`delete from trust.service_signals where created_at < now() - interval '30 days'`;
  const b = await tx`delete from trust.web_vitals where created_at < now() - interval '30 days'`;
  const c = await tx`delete from trust.email_receipts where created_at < now() - interval '90 days'`;
  const d = await tx`delete from trust.alert_state where resolved_at < now() - interval '90 days'`;
  await tx`delete from trust.view_sessions where expires_at < now() - interval '400 days'`;
  return a.count + b.count + c.count + d.count;
}
