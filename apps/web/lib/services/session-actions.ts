import "server-only";

import { IdentityService } from "@skilient/contracts/identity/v1/identity_pb";
import { cookies } from "next/headers";
import { refreshSession } from "./refresh";
import { callIdentity } from "./server";
import { REFRESH_COOKIE_SECONDS, sessionCookieNames, sessionCookieOptions, verifyAccessToken, type AccessClaims, type SessionTokens, type TokenGate } from "./session";
import { bind } from "./transport";

/**
 * Session cookies from server actions: set after a sign-in, cleared after a sign-out, and refreshed at once
 * after an action that changes the gate (agreement, onboarding, deletion), so the next page sees the new flags
 * instead of the token's old ones (identity-status "Left for later": up to 10 minutes old otherwise).
 */
export async function startSession(session: { accessToken?: string; refreshToken?: string; expiresInSeconds?: number } | undefined): Promise<AccessClaims | null> {
  if (!session?.accessToken || !session.refreshToken) return null;
  const jar = await cookies();
  const names = sessionCookieNames();
  jar.set(names.access, session.accessToken, sessionCookieOptions(session.expiresInSeconds || 600));
  jar.set(names.refresh, session.refreshToken, sessionCookieOptions(REFRESH_COOKIE_SECONDS));
  return verifyAccessToken(session.accessToken);
}

export async function endSession(): Promise<void> {
  const jar = await cookies();
  const names = sessionCookieNames();
  jar.set(names.access, "", sessionCookieOptions(0));
  jar.set(names.refresh, "", sessionCookieOptions(0));
}

/** The access token this action holds now (after startSession or refreshGate in the same action). */
export async function currentAccessToken(): Promise<string | null> {
  const jar = await cookies();
  return jar.get(sessionCookieNames().access)?.value ?? null;
}

/**
 * Rotates the session now, waiting (up to ~3 s) until identity's gate copy shows what the action changed:
 * people's facts reach identity by event within a moment. Returns the new claims, or null when signed out.
 */
export async function refreshGate(until?: (gate: TokenGate) => boolean): Promise<AccessClaims | null> {
  const jar = await cookies();
  const names = sessionCookieNames();
  const who = await callIdentity();
  if (until && who.userToken) {
    const identity = bind(IdentityService, { requestId: who.requestId, userToken: who.userToken });
    for (let i = 0; i < 15; i++) {
      try {
        const g = await identity.getGateState({});
        const gate = { ...(who.claims?.gate ?? {}), has_profile: g.hasProfile, onboarding_complete: g.onboardingComplete, onboarding_step: g.onboardingStep, agreement_accepted: g.agreementAccepted, status: g.status } as TokenGate;
        if (until(gate)) break;
      } catch {
        break;
      }
      await new Promise((r) => setTimeout(r, 200));
    }
  }
  const refresh = jar.get(names.refresh)?.value;
  if (!refresh) return null;
  const outcome = await refreshSession(refresh, who.requestId ?? "");
  if (outcome.kind !== "ok") return outcome.kind === "ended" ? (await endSession(), null) : who.claims;
  await startSession(outcome.tokens);
  return verifyAccessToken(outcome.tokens.accessToken);
}

export type { SessionTokens };
