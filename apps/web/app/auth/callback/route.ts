import { IdentityService } from "@skilient/contracts/identity/v1/identity_pb";
import { NextResponse, type NextRequest } from "next/server";
import { originFrom } from "@/lib/actions/context";
import { takeAgreementIntent } from "@/lib/auth/cookies";
import { homeFor, safeNext } from "@/lib/auth/gate";
import { googleRedirectUri, takeGooglePending } from "@/lib/auth/google";
import { deviceHash } from "@/lib/auth/sign-in-record";
import { logger, requestIdFrom } from "@/lib/log";
import { newRequestId, REQUEST_ID_HEADER } from "@/lib/request-id";
import { hashIp } from "@/lib/security/hash";
import { NONCE_HEADER } from "@/lib/security/headers";
import { clientIp, userAgent } from "@/lib/security/request-meta";
import { reasonOf } from "@/lib/services/refusals";
import { setSessionCookies } from "@/lib/services/proxy-session";
import { verifyAccessToken } from "@/lib/services/session";
import { bind } from "@/lib/services/transport";

export const dynamic = "force-dynamic";

const MOBILE_OAUTH_STATE_RE = /^mob_[A-Za-z0-9_-]{16,128}$/;
const NONCE_RE = /^[A-Za-z0-9+/=]{1,64}$/;

function safeJsonForScript(value: unknown): string {
  return JSON.stringify(value).replace(/</g, "\\u003c").replace(/>/g, "\\u003e").replace(/&/g, "\\u0026");
}

function escapeHtmlAttr(value: string): string {
  return value.replace(/&/g, "&amp;").replace(/"/g, "&quot;").replace(/</g, "&lt;").replace(/>/g, "&gt;");
}

function mobileGoogleBounce(request: NextRequest, requestId: string, started: number, state: string): Response {
  const sp = request.nextUrl.searchParams;
  const params = new URLSearchParams();
  params.set("state", state);
  const error = sp.get("error");
  const code = sp.get("code");
  if (error) {
    params.set("error", error.slice(0, 128));
    const desc = sp.get("error_description");
    if (desc) params.set("error_description", desc.slice(0, 256));
  } else if (code) {
    params.set("code", code.slice(0, 1024));
  } else {
    params.set("error", "no_code");
  }
  const deepLink = `skilient://auth/google?${params.toString()}`;
  const rawNonce = request.headers.get(NONCE_HEADER)?.trim() ?? "";
  const nonce = NONCE_RE.test(rawNonce) ? rawNonce : "";
  const nonceAttr = nonce ? ` nonce="${nonce}"` : "";

  logger.info("auth.callback.mobile_bounce", {
    request_id: requestId,
    action: "GET /auth/callback",
    duration_ms: Math.round(performance.now() - started),
    outcome: error || !code ? "refused" : "ok",
    error_code: error ? error.slice(0, 64) : code ? undefined : "no_code",
  });

  const html = `<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>Returning to Skilient</title>
<style>
html,body{margin:0;padding:0;min-height:100vh;background:#09090D;color:#F3F5FA;font-family:-apple-system,BlinkMacSystemFont,"Segoe UI",Roboto,sans-serif;display:flex;align-items:center;justify-content:center;}
.card{max-width:340px;padding:28px 24px;border-radius:24px;background:#13151F;border:1px solid #1E2333;text-align:center;}
h1{font-size:18px;font-weight:600;margin:0 0 8px;}
p{font-size:14px;color:#9EA6BD;margin:0 0 20px;line-height:1.45;}
a.btn{display:inline-block;padding:12px 22px;border-radius:999px;background:#2563EB;color:#FFFFFF;text-decoration:none;font-weight:600;font-size:14px;}
</style>
</head>
<body>
<div class="card">
  <h1>Returning to Skilient</h1>
  <p>If the app doesn't open automatically, tap below to finish signing in.</p>
  <a class="btn" href="${escapeHtmlAttr(deepLink)}">Return to Skilient</a>
</div>
<script${nonceAttr}>window.location.replace(${safeJsonForScript(deepLink)});</script>
</body>
</html>`;

  return new Response(html, {
    status: 200,
    headers: {
      "Content-Type": "text/html; charset=utf-8",
      "Cache-Control": "no-store",
      [REQUEST_ID_HEADER]: requestId,
    },
  });
}

/**
 * Google's redirect back (PRD 5.2, 5.27): identity exchanges the code with the PKCE verifier, checks the
 * university domain on every sign-in and records the device. Honours a validated same-origin `next`.
 */
export async function GET(request: NextRequest) {
  const started = performance.now();
  const requestId = requestIdFrom(request.headers) ?? newRequestId();
  const url = request.nextUrl;
  const rawState = url.searchParams.get("state");
  if (rawState && MOBILE_OAUTH_STATE_RE.test(rawState)) {
    return mobileGoogleBounce(request, requestId, started, rawState);
  }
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
