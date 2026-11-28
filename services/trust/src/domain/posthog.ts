/**
 * PostHog EU (ported from supabase/functions/_shared/analytics/worker.ts): the hosts must be the EU region; only flat,
 * safe properties leave (short ids, enums, numbers and booleans); person deletion through the private API.
 */
export interface PostHogConfig {
  /** Capture host, https://eu.i.posthog.com */
  host: string;
  /** Project API key (`phc_…`), public by design. */
  projectKey: string;
  /** Private API host for deletions, https://eu.posthog.com */
  apiHost: string;
  projectId: string | null;
  personalKey: string | null;
}

const EU_CAPTURE = /^https:\/\/eu\.i\.posthog\.com$/;
const EU_API = /^https:\/\/eu\.posthog\.com$/;

/**
 * From the Key Vault secret `trust-posthog` (JSON {project_key, project_id, personal_key}) and the optional host
 * variables. Null when not set up: captures wait in the outbox. A non-EU host is a configuration error.
 */
export function posthogConfig(secret: string | null, env: (name: string) => string | undefined): PostHogConfig | null {
  if (!secret) return null;
  let parsed: Record<string, unknown>;
  try {
    parsed = JSON.parse(secret) as Record<string, unknown>;
  } catch {
    throw new Error("trust-posthog is not JSON");
  }
  const projectKey = typeof parsed["project_key"] === "string" ? parsed["project_key"] : "";
  if (!/^phc_[A-Za-z0-9]+$/.test(projectKey)) throw new Error("trust-posthog has no project key");
  const host = (env("POSTHOG_HOST") ?? "https://eu.i.posthog.com").replace(/\/$/, "");
  if (!EU_CAPTURE.test(host)) throw new Error("POSTHOG_HOST must be PostHog EU");
  const apiHost = (env("POSTHOG_API_HOST") ?? "https://eu.posthog.com").replace(/\/$/, "");
  if (!EU_API.test(apiHost)) throw new Error("POSTHOG_API_HOST must be PostHog EU");
  const projectId = typeof parsed["project_id"] === "string" || typeof parsed["project_id"] === "number" ? String(parsed["project_id"]) : null;
  const personalKey = typeof parsed["personal_key"] === "string" && parsed["personal_key"] ? parsed["personal_key"] : null;
  return { host, projectKey, apiHost, projectId: projectId && /^\d+$/.test(projectId) ? projectId : null, personalKey };
}

export const MAX_TRIES = 5;
const UUID = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;
export const EVENT = /^(\$set|[a-z][a-z0-9_]{2,40})$/;
const KEY = /^[a-z][a-z0-9_]{0,39}$/;
/** Enum values, plan ids, uuids, ISO weeks: no spaces, no "@", short. */
const SAFE_STRING = /^[A-Za-z0-9_.:-]{0,64}$/;

type Json = string | number | boolean | null;

export interface CaptureMessage {
  uuid?: string;
  event?: string;
  distinct_id?: string;
  at?: string;
  props?: Record<string, unknown>;
  set?: Record<string, unknown>;
  set_once?: Record<string, unknown>;
}

export interface PostHogEvent {
  event: string;
  uuid: string;
  timestamp: string;
  properties: Record<string, unknown>;
}

/** Keeps only flat, safe properties; returns what was dropped so it can be logged (keys only). */
export function safeProps(input: Record<string, unknown> | undefined): { props: Record<string, Json>; dropped: string[] } {
  const props: Record<string, Json> = {};
  const dropped: string[] = [];
  for (const [key, value] of Object.entries(input ?? {})) {
    const ok =
      KEY.test(key) &&
      (value === null ||
        typeof value === "boolean" ||
        (typeof value === "number" && Number.isFinite(value)) ||
        (typeof value === "string" && SAFE_STRING.test(value)));
    if (ok) props[key] = value as Json;
    else dropped.push(key);
  }
  return { props, dropped };
}

/** One outbox message as a PostHog batch event, or null if it isn't a valid capture. */
export function toPostHogEvent(message: CaptureMessage): { event: PostHogEvent; dropped: string[] } | null {
  if (!message.event || !EVENT.test(message.event)) return null;
  if (!message.distinct_id || !UUID.test(message.distinct_id)) return null;
  if (!message.uuid || !UUID.test(message.uuid)) return null;
  const at = message.at ? new Date(message.at) : null;
  if (!at || Number.isNaN(at.getTime())) return null;
  const props = safeProps(message.props);
  const set = safeProps(message.set);
  const setOnce = safeProps(message.set_once);
  const properties: Record<string, unknown> = {
    ...props.props,
    distinct_id: message.distinct_id,
    $lib: "skilient-outbox",
    // The server knows nothing about the visitor's browser or location; don't let PostHog guess from our IP.
    $geoip_disable: true,
  };
  if (message.set && Object.keys(set.props).length) properties["$set"] = set.props;
  if (message.set_once && Object.keys(setOnce.props).length) properties["$set_once"] = setOnce.props;
  return {
    event: { event: message.event, uuid: message.uuid, timestamp: at.toISOString(), properties },
    dropped: [...props.dropped, ...set.dropped.map((k) => `$set.${k}`), ...setOnce.dropped.map((k) => `$set_once.${k}`)],
  };
}

export const isUuid = (s: unknown): s is string => typeof s === "string" && UUID.test(s);

/**
 * PostHog persons bulk delete by distinct id (scope `person:write`), with the person's events and recordings. A
 * distinct id PostHog never saw is a no-op; PostHog refuses `delete_events` for it, so that answer counts as done.
 */
export async function deletePerson(fetchImpl: typeof fetch, cfg: PostHogConfig, distinctId: string): Promise<"deleted" | "no_person" | number> {
  try {
    const res = await fetchImpl(`${cfg.apiHost}/api/projects/${cfg.projectId}/persons/bulk_delete/`, {
      method: "POST",
      headers: { "content-type": "application/json", authorization: `Bearer ${cfg.personalKey}` },
      body: JSON.stringify({ distinct_ids: [distinctId], delete_events: true, delete_recordings: true }),
    });
    const text = await res.text();
    if (res.ok) {
      let body: Record<string, unknown> | null = null;
      try {
        body = JSON.parse(text) as Record<string, unknown>;
      } catch {
        body = null;
      }
      const notFound = Array.isArray(body?.["distinct_ids_not_found"]) && (body["distinct_ids_not_found"] as unknown[]).includes(distinctId);
      return notFound ? "no_person" : "deleted";
    }
    if (res.status === 400 && /not.?found|no person|matched no/i.test(text)) return "no_person";
    return res.status;
  } catch {
    return 0;
  }
}
