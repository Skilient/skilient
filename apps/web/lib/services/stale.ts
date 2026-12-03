/** The page a stale-token refresh returns to: a same-site path only. */
export function safeNext(next: string | null): string {
  return next && next.startsWith("/") && !next.startsWith("//") && !next.startsWith("/\\") && !next.startsWith("/api/session/refresh") ? next : "/feed";
}

/** Set for ten seconds to the rejected token's tail after a stale-token refresh, so the same token can't loop while a newer revoked token still refreshes. */
export const STALE_COOKIE = "skl-stale";

export const tokenTag = (token: string | null | undefined): string => (token ? token.slice(-16) : "");

/** The request's own path, set by proxy.ts for the stale-token redirect. */
export const PATH_HEADER = "x-skl-path";
