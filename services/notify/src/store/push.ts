import { startCall, type Logger } from "@skilient/platform";
import { describeNotification } from "../domain/describe";
import { isPushEndpoint, pushRequest, type VapidKeys } from "../domain/webpush";
import type { Ports } from "../ports";
import { BLOCKED, PUSHED, type Tx } from "./db";

/**
 * The push drain (the notify-worker's runPushWorker, ported): one Web Push per device for each queued notice that
 * is still unread, still pushed and not stale. Endpoints are limited to the browsers' push services, so a
 * subscription can't aim notify anywhere else. VAPID keys come from Key Vault (notify-vapid-keys); without them
 * pushes are dropped and logged (the bell still has everything).
 */
const MAX_FAILURES = 5;
const MAX_ATTEMPTS = 3;
/** A push older than this isn't worth showing. */
const STALE_MS = 6 * 60 * 60 * 1000;

export interface PushRunResult {
  sent: number;
  skipped: number;
  deferred: number;
  failed: number;
  removed: number;
}

/** Chat pushes replace each other per thread; others per notice type and target. */
export function topicFor(type: string, entityId: string): string {
  const short = entityId.replace(/-/g, "").slice(0, 24);
  return type === "chat_message" ? `c${short}` : `${type.split("_")[0]!.slice(0, 7)}${short}`;
}

export interface DirectPushPayload {
  user_id: string;
  actor_id?: string | null;
  category?: string;
  type?: string;
  thread_id?: string;
  title: string;
  body: string;
  url: string;
  tag: string;
}

export async function runPushDrain(opts: { tx: Tx; keys: VapidKeys | null; ports: Ports; fetch: typeof fetch; logger: Logger; now?: () => Date; batch?: number }): Promise<PushRunResult> {
  const { tx, logger } = opts;
  const now = opts.now ?? (() => new Date());
  const result: PushRunResult = { sent: 0, skipped: 0, deferred: 0, failed: 0, removed: 0 };
  const rows = await tx<{ id: string; notification_id: string | null; payload: DirectPushPayload | null; enqueued_at: Date; attempts: number }[]>`
    update notify.push_queue q set attempts = q.attempts + 1
     where q.id in (select id from notify.push_queue where not_before <= now() order by id limit ${opts.batch ?? 50} for update skip locked)
    returning q.id::text, q.notification_id::text, q.payload, q.enqueued_at, q.attempts`;
  if (rows.length === 0) return result;
  const done = (id: string) => tx`delete from notify.push_queue where id = ${id}`;
  if (!opts.keys) {
    await tx`delete from notify.push_queue where id = any(${rows.map((r) => r.id)}::bigint[])`;
    result.skipped += rows.length;
    logger.warn("notify.push_not_configured", { action: "push.drain", outcome: "refused", count: rows.length });
    return result;
  }

  const notificationIds = rows.map((r) => r.notification_id).filter((x): x is string => Boolean(x));
  const notices = notificationIds.length
    ? await tx<
        { id: string; user_id: string; type: string; entity_type: string; entity_id: string; data: Record<string, unknown>; read_at: Date | null; created_at: Date; actor_id: string | null; push_on: boolean; blocked: boolean }[]
      >`
        select n.id::text, n.user_id::text, n.type, n.entity_type, n.entity_id::text, n.data, n.read_at, n.created_at, n.actor_id::text,
               ${tx.unsafe(PUSHED)} and exists (select 1 from notify.push_subscriptions s where s.user_id = n.user_id) as push_on,
               (n.actor_id is not null and ${tx.unsafe(BLOCKED("n.user_id", "n.actor_id"))}) as blocked
          from notify.notifications n join notify.types t on t.type = n.type join notify.categories c on c.category = t.category
          left join notify.push_prefs pp on pp.user_id = n.user_id and pp.category = t.category
         where n.id = any(${notificationIds}::uuid[])`
    : [];
  const byId = new Map(notices.map((n) => [n.id, n]));
  const actors = [...new Set(notices.map((n) => n.actor_id).filter((x): x is string => Boolean(x)))];
  const names = actors.length ? await opts.ports.cards(actors, startCall()) : new Map();

  const directRows = rows.filter((r) => !r.notification_id && r.payload);
  const directUserIds = [...new Set(directRows.map((r) => r.payload!.user_id))];
  const directTypes = [...new Set(directRows.map((r) => r.payload!.type || "chat_message"))];
  const directPrefs = directUserIds.length
    ? await tx<{ user_id: string; type: string; push_on: boolean }[]>`
        select u.id::text as user_id, t.type, ${tx.unsafe(PUSHED)} as push_on
          from unnest(${directUserIds}::uuid[]) as u(id)
          cross join notify.types t
          join notify.categories c on c.category = t.category
          left join notify.push_prefs pp on pp.user_id = u.id and pp.category = t.category
         where t.type = any(${directTypes}::text[])`
    : [];
  const directPrefMap = new Map(directPrefs.map((p) => [`${p.user_id}|${p.type}`, p.push_on]));
  const directBlocks = directUserIds.length
    ? await tx<{ blocker_id: string; blocked_id: string }[]>`
        select blocker_id::text, blocked_id::text from notify.blocks
         where blocker_id = any(${directUserIds}::uuid[]) or blocked_id = any(${directUserIds}::uuid[])`
    : [];
  const blockSet = new Set(directBlocks.flatMap((b) => [`${b.blocker_id}|${b.blocked_id}`, `${b.blocked_id}|${b.blocker_id}`]));

  const allUserIds = [...new Set([...notices.map((n) => n.user_id), ...directUserIds])];
  const subs = allUserIds.length
    ? await tx<{ id: string; user_id: string; endpoint: string; p256dh: string; auth: string; failures: number }[]>`
        select id::text, user_id::text, endpoint, p256dh, auth, failures from notify.push_subscriptions where user_id = any(${allUserIds}::uuid[])`
    : [];

  async function deliver(
    row: { id: string; attempts: number },
    userId: string,
    type: string,
    message: { title: string; body: string; url: string; tag: string },
    pushOpts: { urgency: "normal" | "high"; ttl: number; topic?: string },
  ) {
    let delivered = 0;
    let transient = 0;
    for (const sub of subs.filter((s) => s.user_id === userId)) {
      if (!isPushEndpoint(sub.endpoint)) {
        await tx`delete from notify.push_subscriptions where id = ${sub.id}`;
        result.removed++;
        continue;
      }
      let status = 0;
      try {
        const req = await pushRequest(sub, opts.keys!, message, { ...pushOpts, now: now() });
        const res = await opts.fetch(req.url, { ...req.init, redirect: "error", signal: AbortSignal.timeout(10_000) });
        status = res.status;
      } catch {
        status = 0;
      }
      if (status >= 200 && status < 300) {
        delivered++;
        await tx`update notify.push_subscriptions set last_used_at = now(), failures = 0 where id = ${sub.id}`;
      } else if (status === 404 || status === 410) {
        await tx`delete from notify.push_subscriptions where id = ${sub.id}`;
        result.removed++;
      } else {
        transient++;
        const failures = sub.failures + 1;
        if (failures >= MAX_FAILURES || (status >= 400 && status < 500 && status !== 429)) {
          await tx`delete from notify.push_subscriptions where id = ${sub.id}`;
          result.removed++;
        } else {
          await tx`update notify.push_subscriptions set failures = ${failures} where id = ${sub.id}`;
          sub.failures = failures;
        }
        logger.warn("notify.push_failed", { action: "push.drain", outcome: "error", status });
      }
    }
    if (delivered === 0 && transient > 0 && row.attempts < MAX_ATTEMPTS) {
      await tx`update notify.push_queue set not_before = now() + make_interval(secs => ${60 * row.attempts}) where id = ${row.id}`;
      result.deferred++;
      return;
    }
    await done(row.id);
    if (delivered) {
      result.sent++;
      logger.info("notify.push_sent", { action: "push.drain", outcome: "ok", type, devices: delivered });
    } else if (transient) result.failed++;
    else result.skipped++;
  }

  for (const row of rows) {
    if (row.notification_id) {
      const n = byId.get(row.notification_id);
      const skip = !n ? "gone" : n.read_at ? "already_read" : !n.push_on ? "off" : n.blocked ? "blocked" : now().getTime() - new Date(n.created_at).getTime() > STALE_MS ? "stale" : null;
      if (skip || !n) {
        await done(row.id);
        result.skipped++;
        logger.info("notify.push_skipped", { action: "push.drain", outcome: "ok", reason: skip });
        continue;
      }
      const d = describeNotification({ type: n.type, actorName: n.actor_id ? (names.get(n.actor_id)?.name ?? null) : null, entityType: n.entity_type, entityId: n.entity_id, data: n.data ?? {} });
      const message = { title: d.subject, body: d.text, url: d.href, tag: topicFor(n.type, n.entity_id) };
      await deliver(row, n.user_id, n.type, message, { urgency: n.type === "event_reminder" ? "high" : "normal", ttl: n.type === "event_reminder" ? 3600 : 86_400 });
      continue;
    }
    const p = row.payload;
    if (!p) {
      await done(row.id);
      result.skipped++;
      logger.info("notify.push_skipped", { action: "push.drain", outcome: "ok", reason: "gone" });
      continue;
    }
    const type = p.type || "chat_message";
    const pushOn = directPrefMap.get(`${p.user_id}|${type}`) ?? false;
    const blocked = Boolean(p.actor_id && blockSet.has(`${p.user_id}|${p.actor_id}`));
    const skip = !pushOn ? "off" : blocked ? "blocked" : now().getTime() - new Date(row.enqueued_at).getTime() > STALE_MS ? "stale" : null;
    if (skip) {
      await done(row.id);
      result.skipped++;
      logger.info("notify.push_skipped", { action: "push.drain", outcome: "ok", reason: skip });
      continue;
    }
    const topic = p.thread_id ? topicFor(type, p.thread_id) : undefined;
    await deliver(
      row,
      p.user_id,
      type,
      { title: p.title, body: p.body, url: p.url, tag: p.tag },
      { urgency: "normal", ttl: 86_400, ...(topic ? { topic } : {}) },
    );
  }
  return result;
}

/** notify-vapid-keys (Key Vault): JSON {public_key, private_key, subject}; a placeholder or bad value means none. */
export function parseVapidSecret(value: string | null): VapidKeys | null {
  if (!value) return null;
  try {
    const v = JSON.parse(value) as { public_key?: unknown; private_key?: unknown; subject?: unknown };
    if (typeof v.public_key !== "string" || typeof v.private_key !== "string" || typeof v.subject !== "string") return null;
    if (!/^[A-Za-z0-9_-]{87}$/.test(v.public_key) || !/^[A-Za-z0-9_-]{43}$/.test(v.private_key) || !/^(mailto:|https:)/.test(v.subject)) return null;
    return { publicKey: v.public_key, privateKey: v.private_key, subject: v.subject };
  } catch {
    return null;
  }
}
