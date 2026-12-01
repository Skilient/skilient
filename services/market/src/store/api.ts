import { createHash } from "node:crypto";
import { uuidv7 } from "@skilient/platform";
import { DELAYS_SECONDS, newSecret, OFF_AFTER, openSecret, sealSecret, signWebhook } from "../domain/webhooks";
import { checkHost, checkUrl, PreviewRefused, type Resolve } from "../domain/ssrf";
import { refused } from "../refusals";
import { entitled, limit, type Db, type Row, type Tx } from "./db";

/**
 * The recruiter API: tokens (hash only), webhooks (application.created, contact.accepted; the secret sealed and
 * shown once), the delivery job (webhook-worker on the stack), the bearer-token reads and the organisation's
 * analytics. Ported from 20261016000000_recruiter_api.sql and supabase/functions/_shared/webhooks/worker.ts.
 */

export const sha256 = (s: string) => createHash("sha256").update(s, "utf8").digest("hex");

/** `private.require_api_admin()`'s plan half (the handler has required an admin seat). */
export async function needApi(db: Db, orgId: string): Promise<void> {
  if (!(await entitled(db, orgId, "api.access"))) throw refused("the_api_isn_t_part_of_your_plan_yet");
}

/** `emit_org_event(org, event, data)`: one delivery per active webhook that listens, when the plan has the API. */
export async function emitOrgEvent(tx: Tx, orgId: string, event: string, data: Row): Promise<void> {
  if (!(await entitled(tx, orgId, "api.access"))) return;
  await tx`
    insert into market.api_webhook_deliveries (webhook_id, event, payload)
    select w.id, ${event}, jsonb_build_object('event', ${event}::text, 'org_id', ${orgId}::uuid, 'created_at', now(), 'data', ${JSON.stringify(data)}::text::jsonb)
      from market.api_webhooks w where w.org_id = ${orgId} and w.active and ${event} = any(w.events)`;
}

export async function createToken(tx: Tx, p: { me: string; orgId: string; name: string; tokenHash: string }): Promise<string> {
  await needApi(tx, p.orgId);
  const name = p.name.trim();
  if (Array.from(name).length < 1 || Array.from(name).length > 60 || !/^[0-9a-f]{64}$/.test(p.tokenHash)) throw refused("name_the_token");
  const [n] = await tx<{ n: number }[]>`select count(*)::int as n from market.api_tokens where org_id = ${p.orgId} and revoked_at is null`;
  if (n!.n >= 10) throw refused("up_to_10_active_tokens_revoke_one_first");
  const [t] = await tx<{ id: string }[]>`insert into market.api_tokens (org_id, name, token_hash, created_by) values (${p.orgId}, ${name}, ${p.tokenHash}, ${p.me}) returning id::text`;
  return t!.id;
}

export async function revokeToken(tx: Tx, orgId: string, id: string): Promise<void> {
  const r = await tx`update market.api_tokens set revoked_at = now() where id = ${id} and org_id = ${orgId} and revoked_at is null`;
  if (r.count === 0) throw refused("token_not_found");
}

/** `create_webhook(url, events)`: the secret is returned once (the reply is never stored). */
export async function createWebhook(tx: Tx, p: { me: string; orgId: string; url: string; events: string[]; key: Buffer }): Promise<{ id: string; secret: string }> {
  await needApi(tx, p.orgId);
  const url = p.url.trim();
  if (!/^https:\/\/\S+$/.test(url) || Array.from(url).length > 300) throw refused("the_webhook_address_must_start_with");
  const host = /^https:\/\/([^/:?#]+)/.exec(url)?.[1]?.toLowerCase() ?? null;
  if (!host || host === "localhost" || !host.includes(".") || /^[0-9.]+$/.test(host) || /\.(local|internal|localhost)$/.test(host)) throw refused("use_a_public_host_name_not_an_address_or");
  if (p.events.length === 0 || p.events.some((e) => !["application.created", "contact.accepted"].includes(e))) throw refused("pick_application_created_contact");
  const [n] = await tx<{ n: number }[]>`select count(*)::int as n from market.api_webhooks where org_id = ${p.orgId}`;
  if (n!.n >= 5) throw refused("up_to_5_webhooks");
  const id = uuidv7();
  const secret = newSecret();
  await tx`
    insert into market.api_webhooks (id, org_id, url, secret_sealed, events, created_by)
    values (${id}, ${p.orgId}, ${url}, ${sealSecret(p.key, secret, id)}, ${[...new Set(p.events)].sort()}::text[], ${p.me})`;
  return { id, secret };
}

export async function deleteWebhook(tx: Tx, orgId: string, id: string): Promise<void> {
  const r = await tx`delete from market.api_webhooks where id = ${id} and org_id = ${orgId}`;
  if (r.count === 0) throw refused("webhook_not_found");
}

export async function apiSettings(db: Db, orgId: string): Promise<Row> {
  const [r] = await db<{ v: Row }[]>`
    select jsonb_build_object(
      'tokens', coalesce((select jsonb_agg(jsonb_build_object('id', t.id, 'name', t.name, 'created_at', t.created_at, 'last_used_at', t.last_used_at, 'revoked_at', t.revoked_at)
                                           order by t.created_at desc) from market.api_tokens t where t.org_id = ${orgId}), '[]'::jsonb),
      'webhooks', coalesce((select jsonb_agg(jsonb_build_object(
                    'id', w.id, 'url', w.url, 'events', to_jsonb(w.events), 'active', w.active, 'failures', w.consecutive_failures,
                    'recent', (select coalesce(jsonb_agg(jsonb_build_object('event', d.event, 'status', d.status, 'attempt', d.attempt, 'http', d.last_status, 'at', d.created_at)
                                                         order by d.created_at desc), '[]'::jsonb)
                                 from (select * from market.api_webhook_deliveries x where x.webhook_id = w.id order by x.created_at desc limit 5) d)) order by w.created_at)
                             from market.api_webhooks w where w.org_id = ${orgId}), '[]'::jsonb)) as v`;
  return { entitled: await entitled(db, orgId, "api.access"), ...r!.v };
}

// ---------------------------------------------------------------------------
// Bearer-token reads (/api/v1)
// ---------------------------------------------------------------------------

/** `api_auth(token)`: the token's organisation (sha256 of the token, live, the plan has the API, 60 a minute). */
export async function apiAuth(tx: Tx, token: string): Promise<string> {
  if (Array.from(token).length < 20 || Array.from(token).length > 200) throw refused("invalid_token");
  const [t] = await tx<{ id: string; org_id: string; stale: boolean }[]>`
    select id::text, org_id::text, (last_used_at is null or last_used_at < now() - interval '1 minute') as stale
      from market.api_tokens where token_hash = ${sha256(token)} and revoked_at is null`;
  if (!t) throw refused("invalid_token");
  if (!(await entitled(tx, t.org_id, "api.access"))) throw refused("the_api_isn_t_part_of_this_plan");
  await limit(tx, `api:${t.id}`, 60, 60);
  if (t.stale) await tx`update market.api_tokens set last_used_at = now() where id = ${t.id}`;
  return t.org_id;
}

/** `api_linked(org, student)` as SQL over a student column. */
const linked = (db: Db, orgId: string, s: ReturnType<Db>) => db`(
  not exists (select 1 from market.company_blocks b where b.student_id = ${s} and b.org_id = ${orgId})
  and (exists (select 1 from market.job_applications a join market.job_posts j on j.id = a.job_id where j.org_id = ${orgId} and a.student_id = ${s} and a.stage <> 'withdrawn')
       or (exists (select 1 from market.talent_index t where t.student_id = ${s})
           and (exists (select 1 from market.contact_requests c where c.org_id = ${orgId} and c.student_id = ${s} and c.status = 'accepted' and c.closed_at is null)
                or exists (select 1 from market.shortlist_items i join market.recruiter_shortlists l on l.id = i.shortlist_id
                            where l.org_id = ${orgId} and i.student_id = ${s} and not i.hidden)))))`;

export async function apiLinked(db: Db, orgId: string, studentId: string): Promise<boolean> {
  const [r] = await db<{ ok: boolean }[]>`select ${linked(db, orgId, db`${studentId}::uuid`)} as ok`;
  return r!.ok;
}

export async function apiJobApplications(db: Db, orgId: string, jobId: string): Promise<Row[]> {
  const [j] = await db`select 1 from market.job_posts where id = ${jobId} and org_id = ${orgId}`;
  if (!j) throw refused("job_not_found");
  const [r] = await db<{ v: Row[] }[]>`
    select coalesce(jsonb_agg(jsonb_build_object('id', a.id, 'candidate_id', a.student_id, 'stage', a.stage, 'applied_at', a.applied_at, 'note', a.note, 'cv_code', a.cv_code)
                              order by a.applied_at), '[]'::jsonb) as v
      from market.job_applications a where a.job_id = ${jobId} and a.stage <> 'withdrawn' and ${linked(db, orgId, db`a.student_id`)}`;
  return r!.v;
}

export async function apiShortlists(db: Db, orgId: string): Promise<Row[]> {
  const [r] = await db<{ v: Row[] }[]>`
    select coalesce(jsonb_agg(jsonb_build_object('id', l.id, 'name', l.name, 'created_at', l.created_at) order by l.created_at), '[]'::jsonb) as v
      from market.recruiter_shortlists l where l.org_id = ${orgId}`;
  return r!.v;
}

export async function apiShortlistCandidates(db: Db, orgId: string, list: string): Promise<Row[]> {
  const [l] = await db`select 1 from market.recruiter_shortlists where id = ${list} and org_id = ${orgId}`;
  if (!l) throw refused("list_not_found");
  const [r] = await db<{ v: Row[] }[]>`
    select coalesce(jsonb_agg(jsonb_build_object('candidate_id', i.student_id, 'name', '$name:' || i.student_id, 'added_at', i.created_at) order by i.position, i.created_at), '[]'::jsonb) as v
      from market.shortlist_items i where i.shortlist_id = ${list} and not i.hidden and ${linked(db, orgId, db`i.student_id`)}`;
  return r!.v;
}

// ---------------------------------------------------------------------------
// Analytics (`org_analytics(days)`, behind the analytics entitlement)
// ---------------------------------------------------------------------------
export async function orgAnalytics(db: Db, orgId: string, days: number): Promise<Row> {
  if (!(await entitled(db, orgId, "analytics"))) return { locked: true, plan: null };
  const d = [30, 90, 180].includes(days) ? days : 90;
  const [r] = await db<{ v: Row }[]>`
    with since as (select now() - make_interval(days => ${d}) as at)
    select jsonb_build_object(
      'locked', false, 'days', ${d}::int, 'plan', null,
      'funnel', jsonb_build_object(
        'views', (select count(*) from market.profile_views v, since where v.org_id = ${orgId} and v.at >= since.at),
        'contacts', (select count(*) from market.contact_requests c, since where c.org_id = ${orgId} and c.created_at >= since.at),
        'accepted', (select count(*) from market.contact_requests c, since where c.org_id = ${orgId} and c.created_at >= since.at and c.status = 'accepted'),
        'applied', (select count(*) from market.job_applications a join market.job_posts j on j.id = a.job_id, since where j.org_id = ${orgId} and a.applied_at >= since.at),
        'hired', (select count(*) from market.hires h, since where h.org_id = ${orgId} and h.hired_at >= since.at)),
      'median_first_response_hours', (
        select round((percentile_cont(0.5) within group (order by extract(epoch from (e.at - a.applied_at)) / 3600))::numeric, 1)
          from market.job_applications a join market.job_posts j on j.id = a.job_id and j.org_id = ${orgId}
          join lateral (select min(x.at) as at from market.application_events x where x.application_id = a.id and x.stage <> 'applied') e on e.at is not null, since
         where a.applied_at >= since.at),
      'median_days_to_hire', (
        select round((percentile_cont(0.5) within group (order by extract(epoch from (h.hired_at - a.applied_at)) / 86400))::numeric, 1)
          from market.hires h join market.job_applications a on a.id = h.application_id, since where h.org_id = ${orgId} and h.hired_at >= since.at),
      'skills_demand', coalesce((
        select jsonb_agg(jsonb_build_object('skill', x.name, 'searches', x.n) order by x.n desc, x.name)
          from (select coalesce(s.name, e ->> 'skill') as name, count(*) as n
                  from market.search_audit a cross join lateral jsonb_array_elements(coalesce(a.filters -> 'skills', '[]'::jsonb)) e
                  left join market.skills s on s.id = e ->> 'skill', since
                 where a.org_id = ${orgId} and a.at >= since.at group by 1 order by n desc limit 10) x), '[]'::jsonb)) as v`;
  return r!.v;
}

// ---------------------------------------------------------------------------
// The delivery job (webhook-deliver; webhook-worker on the stack)
// ---------------------------------------------------------------------------
export interface Outside {
  fetch: typeof fetch;
  resolve: Resolve;
  now?: () => number;
  budgetMs?: number;
}

/** `webhook_due(n)` claims; each delivery is checked and sent outside any transaction; `webhook_result` records it. */
export async function deliverWebhooks(sql: Db & { begin: (f: (tx: Tx) => Promise<unknown>) => Promise<unknown> }, key: Buffer, out: Outside, batch = 20): Promise<{ delivered: number; failed: number }> {
  const due = await sql<{ id: string; webhook_id: string; url: string; secret_sealed: Uint8Array; event: string; payload: Row; attempt: number }[]>`
    with due as (
      select d.id from market.api_webhook_deliveries d where d.status = 'pending' and d.next_attempt_at <= now()
       order by d.next_attempt_at limit ${Math.min(Math.max(batch, 1), 50)} for update skip locked),
    claimed as (
      update market.api_webhook_deliveries d set next_attempt_at = now() + interval '2 minutes' from due where d.id = due.id
      returning d.id, d.webhook_id, d.event, d.payload, d.attempt)
    select c.id::text, c.webhook_id::text, w.url, w.secret_sealed, c.event, c.payload, c.attempt
      from claimed c join market.api_webhooks w on w.id = c.webhook_id and w.active`;
  const result = { delivered: 0, failed: 0 };
  for (const row of due) {
    let ok = false;
    let status: number | null = null;
    let error: string | null = null;
    try {
      const url = checkUrl(row.url);
      if (url.protocol !== "https:") throw new PreviewRefused("scheme");
      await checkHost(url, out.resolve);
      const body = JSON.stringify({ ...row.payload, delivery_id: row.id, attempt: row.attempt + 1 });
      const t = Math.floor((out.now?.() ?? Date.now()) / 1000);
      const res = await out.fetch(url.toString(), {
        method: "POST",
        redirect: "manual",
        signal: AbortSignal.timeout(out.budgetMs ?? 10_000),
        headers: {
          "content-type": "application/json",
          "user-agent": "SkilientWebhooks/1.0",
          "x-skilient-event": row.event,
          "x-skilient-signature": signWebhook(openSecret(key, row.secret_sealed, row.webhook_id), body, t),
        },
        body,
      });
      status = res.status;
      ok = res.status >= 200 && res.status < 300;
      if (!ok) error = res.status >= 300 && res.status < 400 ? "redirect_not_followed" : `http_${res.status}`;
    } catch (e) {
      error = e instanceof PreviewRefused ? e.reason : "network";
    }
    await sql.begin((tx) => webhookResult(tx, row.id, ok, status, error));
    if (ok) result.delivered++;
    else result.failed++;
  }
  return result;
}

/** `webhook_result(id, ok, status, error)`. */
export async function webhookResult(tx: Tx, id: string, ok: boolean, status: number | null, error: string | null): Promise<void> {
  const [d] = await tx<{ webhook_id: string; attempt: number; status: string }[]>`
    select webhook_id::text, attempt, status from market.api_webhook_deliveries where id = ${id} for update`;
  if (!d || d.status !== "pending") return;
  if (ok) {
    await tx`update market.api_webhook_deliveries set status = 'delivered', delivered_at = now(), attempt = ${d.attempt + 1}, last_status = ${status}, last_error = null where id = ${id}`;
    await tx`update market.api_webhooks set consecutive_failures = 0 where id = ${d.webhook_id}`;
    return;
  }
  const err = error ? error.slice(0, 300) : null;
  if (d.attempt + 1 > DELAYS_SECONDS.length)
    await tx`update market.api_webhook_deliveries set status = 'failed', attempt = ${d.attempt + 1}, last_status = ${status}, last_error = ${err} where id = ${id}`;
  else
    await tx`
      update market.api_webhook_deliveries set attempt = ${d.attempt + 1}, last_status = ${status}, last_error = ${err},
             next_attempt_at = now() + make_interval(secs => ${DELAYS_SECONDS[d.attempt]!}) where id = ${id}`;
  await tx`update market.api_webhooks set consecutive_failures = consecutive_failures + 1, active = (consecutive_failures + 1) < ${OFF_AFTER} where id = ${d.webhook_id}`;
}

/** webhook-purge (daily): deliveries older than 30 days go. */
export async function purgeDeliveries(tx: Tx): Promise<number> {
  return (await tx`delete from market.api_webhook_deliveries where created_at < now() - interval '30 days'`).count;
}
