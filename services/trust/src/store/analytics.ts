import type { Logger } from "@skilient/platform";
import { randomUUID } from "node:crypto";
import type { Capture } from "../domain/analytics";
import { deletePerson, MAX_TRIES, toPostHogEvent, type CaptureMessage, type PostHogConfig } from "../domain/posthog";
import { configValue } from "./config";
import type { Tx } from "./db";

/** The analytics outbox (pgmq `analytics` on the stack), drained to PostHog EU by the `analytics-drain` job. */

/** `private.track` / `track_once`: one capture into the outbox. */
export async function track(tx: Tx, c: Capture, at: string): Promise<void> {
  if (c.once) {
    const r = await tx`insert into trust.analytics_once (user_id, name) values (${c.user}, ${c.once}) on conflict do nothing`;
    if (r.count === 0) return;
  }
  const message: CaptureMessage = { uuid: randomUUID(), event: c.event, distinct_id: c.user, at, props: c.props, ...(c.set ? { set: c.set } : {}) };
  await tx`insert into trust.analytics_outbox (kind, message) values ('capture', ${JSON.stringify(message)}::text::jsonb)`;
}

/** A deleted account's person, events and recordings go from PostHog (retried hourly, never dropped). */
export async function forget(tx: Tx, userId: string): Promise<void> {
  await tx`delete from trust.analytics_once where user_id = ${userId}`;
  await tx`delete from trust.analytics_outbox where kind = 'capture' and message->>'distinct_id' = ${userId}`;
  await tx`insert into trust.analytics_outbox (kind, message, visible_at) values ('delete_person', ${JSON.stringify({ distinct_id: userId })}::text::jsonb, now() + interval '1 hour')`;
}

export interface DrainResult {
  sent: number;
  muted: number;
  deleted: number;
  failed: number;
  dropped: number;
}

const DELETE_RETRY = "1 hour";

/** `runAnalyticsWorker`: one batch POST of up to `batch` captures; muted and bad ones dropped; deletions one by one. */
export async function drainAnalytics(p: { tx: Tx; cfg: PostHogConfig | null; fetch: typeof fetch; logger: Logger; batch?: number }): Promise<DrainResult> {
  const { tx, cfg, logger } = p;
  const out: DrainResult = { sent: 0, muted: 0, deleted: 0, failed: 0, dropped: 0 };
  if (!cfg) {
    logger.warn("analytics.not_configured", { action: "analytics.drain", outcome: "refused" });
    return out;
  }
  const rows = await tx<{ id: string; kind: string; message: Record<string, unknown>; tries: number }[]>`
    select id::text, kind, message, tries from trust.analytics_outbox where visible_at <= now() order by id limit ${p.batch ?? 200} for update skip locked`;
  if (rows.length === 0) return out;
  const muted = new Set(await configValue<string[]>(tx, "analytics.muted_events", []));
  const remove = async (ids: string[]) => {
    if (ids.length) await tx`delete from trust.analytics_outbox where id = any(${ids}::bigint[])`;
  };
  const captures: { id: string; tries: number; event: ReturnType<typeof toPostHogEvent> & object }[] = [];
  const mutedIds: string[] = [];
  const bad: string[] = [];
  for (const r of rows) {
    if (r.kind !== "capture") continue;
    const e = toPostHogEvent(r.message as CaptureMessage);
    if (!e) bad.push(r.id);
    else if (muted.has(e.event.event)) mutedIds.push(r.id);
    else {
      if (e.dropped.length) logger.warn("analytics.dropped_props", { action: "analytics.drain", outcome: "dropped", error_code: e.dropped.slice(0, 5).join(",") });
      captures.push({ id: r.id, tries: r.tries, event: e });
    }
  }
  await remove(bad);
  out.dropped += bad.length;
  await remove(mutedIds);
  out.muted += mutedIds.length;
  if (captures.length) {
    let ok = false;
    try {
      const res = await p.fetch(`${cfg.host}/batch/`, {
        method: "POST",
        headers: { "content-type": "application/json" },
        body: JSON.stringify({ api_key: cfg.projectKey, batch: captures.map((c) => c.event.event) }),
      });
      ok = res.ok;
      await res.body?.cancel();
    } catch {
      ok = false;
    }
    if (ok) {
      await remove(captures.map((c) => c.id));
      out.sent += captures.length;
    } else {
      const giveUp = captures.filter((c) => c.tries + 1 >= MAX_TRIES).map((c) => c.id);
      await remove(giveUp);
      const retry = captures.filter((c) => c.tries + 1 < MAX_TRIES).map((c) => c.id);
      if (retry.length) await tx`update trust.analytics_outbox set tries = tries + 1, visible_at = now() + interval '2 minutes' where id = any(${retry}::bigint[])`;
      out.dropped += giveUp.length;
      out.failed += retry.length;
      logger.error("analytics.send_failed", { action: "analytics.drain", outcome: "error", count: captures.length });
    }
  }
  for (const r of rows.filter((x) => x.kind === "delete_person")) {
    const user = String(r.message["distinct_id"] ?? "");
    const result = cfg.projectId && cfg.personalKey ? await deletePerson(p.fetch, cfg, user) : "not_configured";
    if (result === "deleted" || result === "no_person") {
      await remove([r.id]);
      out.deleted++;
    } else {
      await tx`update trust.analytics_outbox set tries = tries + 1, visible_at = now() + ${DELETE_RETRY}::interval where id = ${r.id}::bigint`;
      out.failed++;
      logger.error("analytics.delete_failed", { action: "analytics.delete", outcome: "error", error_code: String(result) });
    }
  }
  return out;
}

/** `purge_analytics_queue()`: captures waiting more than a week go (deletions are kept until they succeed). */
export async function purgeAnalytics(tx: Tx): Promise<number> {
  const r = await tx`delete from trust.analytics_outbox where kind = 'capture' and created_at < now() - interval '7 days'`;
  return r.count;
}
