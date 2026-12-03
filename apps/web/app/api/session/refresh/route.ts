import { NextResponse, type NextRequest } from "next/server";
import { requestIdFrom } from "@/lib/log";
import { newRequestId } from "@/lib/request-id";
import { clearSessionCookies, setSessionCookies } from "@/lib/services/proxy-session";
import { refreshSession } from "@/lib/services/refresh";
import { STALE_COOKIE, safeNext, tokenTag } from "@/lib/services/stale";
import { sessionCookieNames } from "@/lib/services/session";

export const dynamic = "force-dynamic";

/**
 * A service refused this browser's access token although it hadn't expired: identity bumped the token version
 * (a sanction lifted, roles changed, signed out everywhere). Web checks tokens itself and can't see the bump, so
 * `svc` sends the page here (W13): identity rotates the session once and the browser goes back where it was, or
 * to sign-in when the session is over. A short cookie stops a second round trip for the same page.
 */
export async function GET(request: NextRequest) {
  const next = safeNext(request.nextUrl.searchParams.get("next"));
  const names = sessionCookieNames();
  const prevAccess = request.cookies.get(names.access)?.value;
  const refresh = request.cookies.get(names.refresh)?.value;
  const outcome = refresh ? await refreshSession(refresh, requestIdFrom(request.headers) ?? newRequestId()) : ({ kind: "ended" } as const);
  if (outcome.kind === "ended") {
    const res = new NextResponse(null, { status: 303, headers: { location: `/signin?next=${encodeURIComponent(next)}`, "cache-control": "no-store" } });
    clearSessionCookies(res);
    return res;
  }
  const res = new NextResponse(null, { status: 303, headers: { location: next, "cache-control": "no-store" } });
  if (outcome.kind === "ok") setSessionCookies(res, outcome.tokens);
  res.cookies.set(STALE_COOKIE, tokenTag(prevAccess) || "1", { httpOnly: true, sameSite: "lax", secure: process.env.NODE_ENV === "production", path: "/", maxAge: 10 });
  return res;
}
