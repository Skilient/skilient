import { createLocalJWKSet, createRemoteJWKSet, jwtVerify, type JSONWebKeySet, type JWTVerifyGetKey } from "jose";
import type { GateState } from "@/lib/auth/gate";

/**
 * The session web keeps for a signed-in browser (docs/azure/prd.md, "Sign-in and sessions"): identity's
 * rotating refresh token and its 10-minute access token, each in an HttpOnly cookie, `__Secure-` and Secure
 * in production builds (ASVS V3.3.1). No page reads the session in the browser: the realtime socket asks
 * `/api/session/token` for the access token (same origin, no-store).
 *
 * Web checks the access token itself against identity's public keys (no call per page, "How one page load
 * travels" step 2). The token's `gate` claim is identity's gate state at minting, plus `has_factor`.
 * Safe for proxy.ts: no `server-only`, no next/headers.
 */
export function sessionCookieNames(production = process.env.NODE_ENV === "production") {
  return production ? { access: "__Secure-skl-at", refresh: "__Secure-skl-rt" } : { access: "skl-at", refresh: "skl-rt" };
}

/** Refresh lifetime of the cookie; identity ends idle sessions on its own clock. */
export const REFRESH_COOKIE_SECONDS = 60 * 60 * 24 * 30;

export function sessionCookieOptions(maxAge: number, production = process.env.NODE_ENV === "production") {
  return { httpOnly: true, secure: production, sameSite: "lax" as const, path: "/", maxAge };
}

export interface SessionTokens {
  accessToken: string;
  refreshToken: string;
  expiresInSeconds: number;
}

/** The gate flags identity carries in the access token: its gate state, plus whether a verified factor or earlier acceptance exists. */
export type TokenGate = Omit<GateState, "username"> & { has_factor?: boolean; has_accepted_before?: boolean };

export interface AccessClaims {
  sub: string;
  aal: "aal1" | "aal2";
  sid: string | null;
  /** Seconds since the epoch. */
  exp: number;
  gate: TokenGate | null;
  /** A suspension or ban in force at minting. */
  rst: { kind: "suspend" | "ban"; until: string | null } | null;
}

let keySet: JWTVerifyGetKey | null = null;
let keySetFor = "";

/** Identity's public keys: `USER_TOKEN_JWKS_URL` (cached 10 minutes), or `USER_TOKEN_JWKS` (a JSON key set, tests). */
function keys(): JWTVerifyGetKey | null {
  const inline = process.env.USER_TOKEN_JWKS;
  const url = process.env.USER_TOKEN_JWKS_URL;
  const id = inline ? `inline:${inline.length}` : url ?? "";
  if (!id) return null;
  if (keySet && keySetFor === id) return keySet;
  keySet = inline ? createLocalJWKSet(JSON.parse(inline) as JSONWebKeySet) : createRemoteJWKSet(new URL(url!), { cacheMaxAge: 10 * 60_000 });
  keySetFor = id;
  return keySet;
}

/** The verified claims, or null when the token is missing, forged, expired or for someone else. */
export async function verifyAccessToken(token: string | undefined | null): Promise<AccessClaims | null> {
  if (!token) return null;
  const set = keys();
  if (!set) return null;
  try {
    const { payload } = await jwtVerify(token, set, { issuer: "skilient-identity", audience: "skilient", algorithms: ["EdDSA", "ES256"], clockTolerance: 5 });
    if (typeof payload.sub !== "string" || !payload.sub) return null;
    const gate = payload["gate"] && typeof payload["gate"] === "object" ? (payload["gate"] as TokenGate) : null;
    const rst = payload["rst"] && typeof payload["rst"] === "object" ? (payload["rst"] as AccessClaims["rst"]) : null;
    return {
      sub: payload.sub,
      aal: payload["aal"] === "aal2" ? "aal2" : "aal1",
      sid: typeof payload["sid"] === "string" ? payload["sid"] : null,
      exp: typeof payload.exp === "number" ? payload.exp : 0,
      gate,
      rst,
    };
  } catch {
    return null;
  }
}

/** True when the token expires within `seconds`: refresh it before it is sent on. */
export function expiresSoon(claims: AccessClaims, seconds = 30, now = Date.now()): boolean {
  return claims.exp * 1000 - now < seconds * 1000;
}
