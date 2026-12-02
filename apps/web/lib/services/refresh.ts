import { createHash } from "node:crypto";
import { IdentityService } from "@skilient/contracts/identity/v1/identity_pb";
import type { SessionTokens } from "./session";
import { bind, ServiceError } from "./transport";

/**
 * Refreshes a session with identity, once per refresh token in this replica. Identity rotates refresh tokens
 * and ends the whole session when an old one comes back (prd.md "Sign-in and sessions"), and a browser sends
 * several requests at once when its access token runs out (prefetches, RSC calls). So concurrent and
 * near-concurrent refreshes of the same token share one call and its answer for 30 seconds
 * (decisions 2026-12-02, W13).
 */
const SHARE_MS = 30_000;
const flights = new Map<string, { at: number; result: Promise<RefreshOutcome> }>();

export type RefreshOutcome =
  | { kind: "ok"; tokens: SessionTokens }
  /** Identity refused: the session is over (revoked, reused, banned, unknown). */
  | { kind: "ended" }
  /** Identity could not be reached: keep the cookies and try again on the next request. */
  | { kind: "unavailable" };

const keyOf = (token: string) => createHash("sha256").update(token).digest("hex");

export function refreshSession(refreshToken: string, requestId: string): Promise<RefreshOutcome> {
  const key = keyOf(refreshToken);
  const now = Date.now();
  for (const [k, v] of flights) if (now - v.at > SHARE_MS) flights.delete(k);
  const hit = flights.get(key);
  if (hit) return hit.result;
  const result = (async (): Promise<RefreshOutcome> => {
    try {
      const reply = await bind(IdentityService, { requestId }).refresh({ refreshToken });
      const s = reply.session;
      if (!s?.accessToken || !s.refreshToken) return { kind: "ended" };
      return { kind: "ok", tokens: { accessToken: s.accessToken, refreshToken: s.refreshToken, expiresInSeconds: s.expiresInSeconds || 600 } };
    } catch (error) {
      if (error instanceof ServiceError && error.refused) return { kind: "ended" };
      flights.delete(key);
      return { kind: "unavailable" };
    }
  })();
  flights.set(key, { at: now, result });
  return result;
}
