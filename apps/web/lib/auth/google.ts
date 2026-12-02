import "server-only";

import { createHash, randomBytes } from "node:crypto";
import { cookies } from "next/headers";
import { secureCookieName } from "@/lib/security/cookie-name";

/**
 * Google sign-in with PKCE (PRD 5.27, W13): web sends the browser to Google with a state and a code challenge,
 * keeps the verifier and `next` in a short-lived HttpOnly cookie, and at /auth/callback hands the code and
 * verifier to identity's SignInWithGoogle, which exchanges them and checks the university domain.
 * Variables: GOOGLE_CLIENT_ID (public client id; the secret is identity's).
 */
export const GOOGLE_COOKIE = secureCookieName("sk_google");
const AUTHORIZE = "https://accounts.google.com/o/oauth2/v2/auth";

export function googleRedirectUri(origin: string): string {
  return `${origin}/auth/callback`;
}

export async function googleAuthorizeUrl(origin: string, next: string | null, hostedDomain: string | null): Promise<string | null> {
  const clientId = process.env.GOOGLE_CLIENT_ID;
  if (!clientId) return null;
  const verifier = randomBytes(48).toString("base64url");
  const state = randomBytes(24).toString("base64url");
  const challenge = createHash("sha256").update(verifier).digest("base64url");
  const jar = await cookies();
  jar.set(GOOGLE_COOKIE, JSON.stringify({ state, verifier, next }), {
    httpOnly: true,
    secure: process.env.NODE_ENV === "production",
    sameSite: "lax",
    path: "/auth/callback",
    maxAge: 600,
  });
  const url = new URL(AUTHORIZE);
  url.searchParams.set("client_id", clientId);
  url.searchParams.set("redirect_uri", googleRedirectUri(origin));
  url.searchParams.set("response_type", "code");
  url.searchParams.set("scope", "openid email profile");
  url.searchParams.set("state", state);
  url.searchParams.set("code_challenge", challenge);
  url.searchParams.set("code_challenge_method", "S256");
  url.searchParams.set("prompt", "select_account");
  url.searchParams.set("hd", hostedDomain ?? "*");
  return url.toString();
}

/** The pending sign-in's verifier and `next`, once, when the state matches. */
export async function takeGooglePending(state: string | null): Promise<{ verifier: string; next: string | null } | null> {
  const jar = await cookies();
  const raw = jar.get(GOOGLE_COOKIE)?.value;
  jar.set(GOOGLE_COOKIE, "", { path: "/auth/callback", maxAge: 0 });
  if (!raw || !state) return null;
  try {
    const v = JSON.parse(raw) as { state?: string; verifier?: string; next?: string | null };
    if (v.state !== state || typeof v.verifier !== "string") return null;
    return { verifier: v.verifier, next: v.next ?? null };
  } catch {
    return null;
  }
}
