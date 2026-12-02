import { NextResponse, type NextRequest } from "next/server";
import { callIdentity } from "@/lib/services/server";

export const dynamic = "force-dynamic";

/**
 * The access token for this tab's realtime socket (W13): the session cookies are HttpOnly, so the socket's
 * first frame gets the token here. Same origin only, never cached. proxy.ts has already refreshed the token
 * when it was close to expiry.
 */
export async function GET(request: NextRequest) {
  const site = request.headers.get("sec-fetch-site");
  if (site && site !== "same-origin") return new NextResponse(null, { status: 403 });
  const who = await callIdentity();
  if (!who.claims || !who.userToken) return NextResponse.json({ token: null }, { status: 401, headers: { "cache-control": "no-store" } });
  return NextResponse.json({ token: who.userToken, expiresAt: who.claims.exp }, { headers: { "cache-control": "no-store" } });
}
