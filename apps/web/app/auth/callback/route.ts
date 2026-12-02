import { IdentityService } from "@skilient/contracts/identity/v1/identity_pb";
import { NextResponse, type NextRequest } from "next/server";
import { originFrom } from "@/lib/actions/context";
import { takeAgreementIntent } from "@/lib/auth/cookies";
import { homeFor, safeNext } from "@/lib/auth/gate";
import { googleRedirectUri, takeGooglePending } from "@/lib/auth/google";
import { deviceHash } from "@/lib/auth/sign-in-record";
import { logger, requestIdFrom } from "@/lib/log";
import { newRequestId } from "@/lib/request-id";
import { hashIp } from "@/lib/security/hash";
import { clientIp, userAgent } from "@/lib/security/request-meta";
import { reasonOf } from "@/lib/services/refusals";
import { setSessionCookies } from "@/lib/services/proxy-session";
import { verifyAccessToken } from "@/lib/services/session";
import { bind } from "@/lib/services/transport";

export const dynamic = "force-dynamic";

/**
 * Google's redirect back (PRD 5.2, 5.27): identity exchanges the code with the PKCE verifier, checks the
 * university domain on every sign-in and records the device. Honours a validated same-origin `next`.
 */
export async function GET(request: NextRequest) {
  const started = performance.now();
  const requestId = requestIdFrom(request.headers) ?? newRequestId();
  const url = request.nextUrl;
  const origin = originFrom(request.headers);
  const done = (outcome: "ok" | "refused" | "error", to: string, fields: Record<string, string | undefined> = {}) => {
    logger[outcome === "error" ? "error" : outcome === "refused" ? "warn" : "info"]("auth.callback", {
      request_id: requestId,
      action: "GET /auth/callback",
      duration_ms: Math.round(performance.now() - started),
      outcome,
      ...fields,
    });
    return NextResponse.redirect(new URL(to, origin), 303);
  };

  // Provider refusals come back as ?error=…&error_description=…
  if (url.searchParams.get("error")) {
    const domain = url.searchParams.get("error_description")?.includes("Use your university Google account.");
    return done("refused", `/signin?error=${domain ? "google_domain" : "google"}`, { error_code: url.searchParams.get("error") ?? "provider_error" });
  }
  const pending = await takeGooglePending(url.searchParams.get("state"));
  const code = url.searchParams.get("code");
  if (!code || !pending) return done("refused", "/signin?error=google", { error_code: code ? "state_mismatch" : "no_code" });
  const next = safeNext(pending.next);

  const identity = bind(IdentityService, { requestId });
  let reply;
  try {
    reply = await identity.signInWithGoogle({
      code,
      codeVerifier: pending.verifier,
      redirectUri: googleRedirectUri(origin),
      deviceHash: await deviceHash(),
      ipHash: hashIp(clientIp(request.headers)) ?? "",
      userAgent: userAgent(request.headers),
      // "I agree" ticked on /signup before choosing Google.
      agreementVersion: (await takeAgreementIntent()) ?? 0,
    });
  } catch (error) {
    const reason = reasonOf(error, "identity");
    return done(reason ? "refused" : "error", `/signin?error=${reason === "google_domain" ? "google_domain" : "google"}`, { error_code: reason ?? "exchange_failed" });
  }
  const claims = await verifyAccessToken(reply.session?.accessToken);
  if (!reply.session || !claims) return done("error", "/signin?error=google", { error_code: "no_session" });

  let to: string;
  if (claims.gate?.has_factor && claims.aal !== "aal2") to = next ? `/signin/mfa?next=${encodeURIComponent(next)}` : "/signin/mfa";
  else {
    const home = claims.gate ? homeFor({ ...claims.gate, username: null }) : "/feed";
    to = next && home === "/feed" ? next : next && home === "/agreement" ? `/agreement?next=${encodeURIComponent(next)}` : home;
  }
  const res = done("ok", to, { user_id: claims.sub });
  setSessionCookies(res, { accessToken: reply.session.accessToken, refreshToken: reply.session.refreshToken, expiresInSeconds: reply.session.expiresInSeconds || 600 });
  return res;
}
