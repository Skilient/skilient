import "server-only";

import { keyedHash } from "./hash";

/**
 * A per-replica sliding-window limit for public lookups web answers itself (the verify pages, the PDF routes)
 * now that `rate_limit_events` went with Supabase. The key is an HMAC of the subject, so no address is kept.
 * It protects one replica only; Cloudflare's rules are the shared limit (W13 questions).
 */
const hits = new Map<string, number[]>();

export function localLimit(scope: string, subject: string, limit: number, windowSeconds: number, now = Date.now()): boolean {
  const key = `${scope}:${keyedHash(`${scope}:${subject}`)}`;
  const since = now - windowSeconds * 1000;
  const recent = (hits.get(key) ?? []).filter((t) => t > since);
  if (recent.length >= limit) {
    hits.set(key, recent);
    return false;
  }
  recent.push(now);
  hits.set(key, recent);
  if (hits.size > 5000) {
    for (const [k, v] of hits) if (!v.some((t) => t > since)) hits.delete(k);
  }
  return true;
}
