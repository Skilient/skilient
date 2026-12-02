import { NextResponse, type NextRequest } from "next/server";
import { refreshSession } from "./refresh";
import { expiresSoon, REFRESH_COOKIE_SECONDS, sessionCookieNames, sessionCookieOptions, verifyAccessToken, type AccessClaims, type SessionTokens } from "./session";

export interface ProxySession {
  response: NextResponse;
  /** Verified claims of the (possibly refreshed) access token, or null when signed out. */
  claims: AccessClaims | null;
  /** True when identity could not be reached and no valid access token was left: answer 503, keep cookies. */
  unavailable: boolean;
}

/**
 * proxy.ts's session step (prd.md "How one page load travels", step 2): web checks the access token itself.
 * When it has expired or expires within 30 s, identity rotates the refresh token once (lib/services/refresh.ts)
 * and the new cookies go both on the request (so this render's calls carry the fresh token) and on the
 * response. A refused refresh signs the browser out; an unreachable identity keeps the cookies.
 */
export async function loadSession(request: NextRequest, makeResponse: () => NextResponse, requestId: string): Promise<ProxySession> {
  const names = sessionCookieNames();
  let response = makeResponse();
  const access = request.cookies.get(names.access)?.value;
  const refresh = request.cookies.get(names.refresh)?.value;
  let claims = await verifyAccessToken(access);
  if (claims && !expiresSoon(claims)) return { response, claims, unavailable: false };
  if (!refresh) {
    if (access) {
      request.cookies.delete(names.access);
      response = makeResponse();
      response.cookies.set(names.access, "", sessionCookieOptions(0));
    }
    return { response, claims: null, unavailable: false };
  }
  const outcome = await refreshSession(refresh, requestId);
  if (outcome.kind === "ok") {
    claims = await verifyAccessToken(outcome.tokens.accessToken);
    request.cookies.set(names.access, outcome.tokens.accessToken);
    request.cookies.set(names.refresh, outcome.tokens.refreshToken);
    response = makeResponse();
    setSessionCookies(response, outcome.tokens);
    return { response, claims, unavailable: false };
  }
  if (outcome.kind === "ended") {
    request.cookies.delete(names.access);
    request.cookies.delete(names.refresh);
    response = makeResponse();
    clearSessionCookies(response);
    return { response, claims: null, unavailable: false };
  }
  // Identity is unreachable: a still-valid token carries on; an expired one cannot.
  return { response, claims: claims && claims.exp * 1000 > Date.now() ? claims : null, unavailable: !claims };
}

export function setSessionCookies(res: NextResponse, tokens: SessionTokens): void {
  const names = sessionCookieNames();
  res.cookies.set(names.access, tokens.accessToken, sessionCookieOptions(tokens.expiresInSeconds));
  res.cookies.set(names.refresh, tokens.refreshToken, sessionCookieOptions(REFRESH_COOKIE_SECONDS));
}

export function clearSessionCookies(res: NextResponse): void {
  const names = sessionCookieNames();
  res.cookies.set(names.access, "", sessionCookieOptions(0));
  res.cookies.set(names.refresh, "", sessionCookieOptions(0));
}

/** A redirect that keeps the refreshed session cookies (and headers) from `from`. */
export function redirectWithCookies(request: NextRequest, from: NextResponse, to: string): NextResponse {
  const res = NextResponse.redirect(new URL(to, request.url), 303);
  for (const cookie of from.cookies.getAll()) res.cookies.set(cookie);
  for (const key of ["cache-control", "expires", "pragma", "x-request-id", "content-security-policy"]) {
    const value = from.headers.get(key);
    if (value) res.headers.set(key, value);
  }
  return res;
}

/**
 * Renders a path that has no page (an underscore folder is never a route), so the visitor gets the
 * app's not-found page with a 404 while the URL stays as typed. Used for closed portals (phase 14).
 */
export function rewriteWithCookies(request: NextRequest, from: NextResponse, to: string, requestHeaders: Headers): NextResponse {
  const res = NextResponse.rewrite(new URL(to, request.url), { request: { headers: requestHeaders }, status: 404 });
  for (const cookie of from.cookies.getAll()) res.cookies.set(cookie);
  for (const key of ["cache-control", "expires", "pragma", "x-request-id", "content-security-policy", "reporting-endpoints"]) {
    const value = from.headers.get(key);
    if (value) res.headers.set(key, value);
  }
  return res;
}

/** A 503 that keeps the session cookies: the page is busy, the session is untouched. */
export function busyWithCookies(from: NextResponse): NextResponse {
  const body =
    '<!doctype html><html lang="en"><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1">' +
    "<title>Skilient is busy</title><h1>Skilient is busy</h1><p>We could not load this page just now. You are still signed in.</p>" +
    '<p><a href="">Try again</a></p></html>';
  const res = new NextResponse(body, { status: 503, headers: { "content-type": "text/html; charset=utf-8", "retry-after": "5", "cache-control": "no-store" } });
  for (const cookie of from.cookies.getAll()) res.cookies.set(cookie);
  for (const key of ["x-request-id", "content-security-policy", "reporting-endpoints"]) {
    const value = from.headers.get(key);
    if (value) res.headers.set(key, value);
  }
  return res;
}
