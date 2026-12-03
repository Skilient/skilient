/** The page a stale-token refresh returns to: a same-site path only. */
export function safeNext(next: string | null): string {
  return next && next.startsWith("/") && !next.startsWith("//") && !next.startsWith("/\\") && !next.startsWith("/api/session/refresh") ? next : "/feed";
}

/** Set for ten seconds after a stale-token refresh, so a token that is still refused can't loop. */
export const STALE_COOKIE = "skl-stale";

/** The request's own path, set by proxy.ts for the stale-token redirect. */
export const PATH_HEADER = "x-skl-path";
