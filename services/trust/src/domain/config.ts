import { z } from "zod";

/**
 * Config values are checked against each key's JSON schema (trust.config_keys; pg_jsonschema on the stack), ported
 * to Zod with z.fromJSONSchema. A schema is compiled once per process.
 */
const cache = new Map<string, z.ZodType>();

export function schemaFor(key: string, schema: Record<string, unknown>): z.ZodType {
  const k = `${key}:${JSON.stringify(schema)}`;
  let s = cache.get(k);
  if (!s) {
    s = z.fromJSONSchema(schema as never) as z.ZodType;
    cache.set(k, s);
  }
  return s;
}

export function matches(key: string, schema: Record<string, unknown>, value: unknown): boolean {
  return schemaFor(key, schema).safeParse(value).success;
}

/** Deep equality of two JSON values (jsonb's `=`: key order never matters). */
export function sameJson(a: unknown, b: unknown): boolean {
  const norm = (v: unknown): unknown =>
    Array.isArray(v) ? v.map(norm) : v && typeof v === "object" ? Object.fromEntries(Object.entries(v as Record<string, unknown>).sort(([x], [y]) => x.localeCompare(y)).map(([k, x]) => [k, norm(x)])) : v;
  return JSON.stringify(norm(a)) === JSON.stringify(norm(b));
}

/**
 * The keys other services keep a copy of, published as config.changed: content's feed.* and survey.*, ranking's
 * ranking.formula, feed.score and teacher.limits, community's societies.limits, events.ticket_limits, events.limits and events.guests, billing's events.ticket_fee, people's
 * graduation rule, market's recruit.limits, openings.limits and marketing.stats_min (W11). Others (alerts.recipients holds addresses) stay in trust and are read through ConfigValues.
 */
export function isCopiedKey(key: string): boolean {
  return key.startsWith("feed.") || key.startsWith("survey.") || key.startsWith("billing.") || ["ranking.formula", "teacher.limits", "societies.limits", "events.ticket_limits", "events.limits", "events.guests", "events.ticket_fee", "graduates.rule", "recruit.limits", "openings.limits", "marketing.stats_min"].includes(key);
}

/** The portals flag's event for identity's gate (config.portals_changed), from portals.enabled's value. */
export function portalsPayload(value: unknown): { recruiter: boolean; university: boolean } | null {
  const v = value as Record<string, unknown> | null;
  if (!v || typeof v !== "object") return null;
  const b = (k: string) => v[k] === true;
  return { recruiter: b("recruiter"), university: b("university") };
}
