import { NextResponse, type NextRequest } from "next/server";
import { decideRoute, isPortalPath, isPublicPath, type GateState, type Portals } from "@/lib/auth/gate";
import { CSP_REPORT_PATH } from "@/lib/security/csp-report";
import { buildCsp, newNonce, NONCE_HEADER, reportingEndpoints } from "@/lib/security/headers";
import { MarketService } from "@skilient/contracts/market/v1/market_pb";
import { IdentityService } from "@skilient/contracts/identity/v1/identity_pb";
import { busyWithCookies, clearSessionCookies, loadSession, redirectWithCookies, rewriteWithCookies } from "@/lib/services/proxy-session";
import { sessionCookieNames } from "@/lib/services/session";
import { bind } from "@/lib/services/transport";
import { log } from "@/lib/log";
import { newRequestId, REQUEST_ID_HEADER } from "@/lib/request-id";
import { PATH_HEADER } from "@/lib/services/stale";

export async function proxy(request: NextRequest) {
  // next.config.ts sets skipTrailingSlashRedirect for PostHog's /ingest paths; every other path keeps
  // Next's usual behaviour: "/feed/" redirects to "/feed".
  const { pathname: rawPath } = request.nextUrl;
  if (rawPath.length > 1 && rawPath.endsWith("/")) {
    const url = request.nextUrl.clone();
    url.pathname = rawPath.replace(/\/+$/, "") || "/";
    return NextResponse.redirect(url, 308);
  }

  // Always mint our own id and nonce; never trust ones from the client.
  const requestId = newRequestId();
  const nonce = newNonce();
  const csp = buildCsp({
    nonce,
    realtimeUrl: process.env.NEXT_PUBLIC_REALTIME_URL,
    mediaUrl: process.env.NEXT_PUBLIC_MEDIA_URL,
    sentryDsn: process.env.NEXT_PUBLIC_SENTRY_DSN,
    dev: process.env.NODE_ENV === "development",
    reportPath: CSP_REPORT_PATH,
  });

  // Rebuilt on every call so refreshed auth cookies (set on request.cookies) reach the render.
  const requestHeaders = () => {
    const headers = new Headers(request.headers);
    headers.set(REQUEST_ID_HEADER, requestId);
    headers.set(NONCE_HEADER, nonce);
    // Where a stale-token refresh returns to (lib/services/stale.ts).
    headers.set(PATH_HEADER, request.nextUrl.pathname + request.nextUrl.search);
    // Next.js reads the nonce for its own scripts from the request's CSP header.
    headers.set("content-security-policy", csp);
    return headers;
  };
  const makeResponse = () => {
    const res = NextResponse.next({ request: { headers: requestHeaders() } });
    res.headers.set(REQUEST_ID_HEADER, requestId);
    res.headers.set("content-security-policy", csp);
    res.headers.set("reporting-endpoints", reportingEndpoints(CSP_REPORT_PATH));
    return res;
  };

  // Web checks the access token itself (prd.md "How one page load travels"); identity refreshes it when due.
  const session = await loadSession(request, makeResponse, requestId);
  const busy = (step: string, code: string) => {
    log("warn", "proxy.gate_unavailable", { request_id: requestId, action: step, outcome: "error", error_code: code });
    return busyWithCookies(session.response);
  };
  const { pathname, search } = request.nextUrl;
  // UX-117: signed-in visitors on `/` pass through decideRoute so they redirect to onboarding or /feed.
  if (isPublicPath(pathname) && !(pathname === "/" && session.claims)) return session.response;
  // A failed refresh is not a signed-out account: answer 503 and keep the session.
  if (session.unavailable) return busy("identity.refresh", "unavailable");

  // The gate flags travel in the token (decision 2026-11-25, Q1); identity mints them fresh on every refresh,
  // and actions that change them refresh at once (lib/services/session-actions.ts).
  const claims = session.claims;
  const state: GateState | null = claims?.gate ? { ...claims.gate, username: null } : null;

  // A signed-out visitor on a portal path: the gate still needs to know whether the portal is open.
  let portals: Portals | null = null;
  if (!state && isPortalPath(pathname)) {
    try {
      const reply = await bind(MarketService, { requestId }).portalsState({});
      portals = { recruiter: reply.recruiter, university: reply.university, faculty: reply.faculty };
    } catch {
      portals = null;
    }
  }

  const decision = decideRoute({
    pathname,
    path: `${pathname}${search}`,
    signedIn: !!claims,
    aal: claims?.aal ?? null,
    hasVerifiedFactor: claims?.gate?.has_factor === true,
    state,
    portals,
  });

  if (decision.type === "next") return session.response;
  // A wizard step's server action from a page left in history (Back after Finish): a redirect here
  // reaches the action client as a non-RSC response and breaks the page. Let it through; the
  // onboarding actions send a finished account home themselves (lib/actions/onboarding.ts `begin`).
  if (decision.type === "redirect" && request.method === "POST" && request.headers.has("next-action") && pathname.startsWith("/onboarding/")) {
    return session.response;
  }
  if (decision.type === "not-found") return rewriteWithCookies(request, session.response, "/_closed", requestHeaders());
  if (decision.type === "sign-out") {
    // Ends this device's session only (decision Q11); the cookies go either way.
    try {
      if (claims) await bind(IdentityService, { requestId, userToken: request.cookies.get(sessionCookieNames().access)?.value }).signOut({});
    } catch {
      // the session ends with its cookies
    }
    const res = redirectWithCookies(request, session.response, decision.to);
    clearSessionCookies(res);
    return res;
  }
  return redirectWithCookies(request, session.response, decision.to);
}

export const config = {
  matcher: [
    // Everything except static assets, image optimisation, the PostHog proxy (/ingest) and the PWA files (sw.js, offline.html).
    "/((?!_next/static|_next/image|ingest/|brand/|icon.svg|manifest.webmanifest|sw.js|offline.html|.*\\.(?:svg|png|jpg|jpeg|gif|webp|avif|ico)$).*)",
  ],
};
