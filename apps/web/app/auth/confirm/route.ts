import { IdentityService } from "@skilient/contracts/identity/v1/identity_pb";
import { NextResponse, type NextRequest } from "next/server";
import { originFrom } from "@/lib/actions/context";
import { logger, requestIdFrom } from "@/lib/log";
import { newRequestId } from "@/lib/request-id";
import { setSessionCookies } from "@/lib/services/proxy-session";
import { verifyAccessToken } from "@/lib/services/session";
import { bind } from "@/lib/services/transport";

export const dynamic = "force-dynamic";

const EMAIL = /^[^\s@]{1,64}@[^\s@]{1,190}$/;
const CODE = /^\d{6}$/;

/**
 * The sign-up email's link, `/auth/confirm?email=&code=` (identity's email, W13): it works in any browser or
 * device. Opening it (GET) spends nothing: it shows /auth/link, whose button POSTs back here. Mail scanners
 * open every link in a message before the person does (decisions 2026-10-04).
 */
export async function GET(request: NextRequest) {
  const email = request.nextUrl.searchParams.get("email") ?? "";
  const code = request.nextUrl.searchParams.get("code") ?? "";
  const origin = originFrom(request.headers);
  if (!EMAIL.test(email) || !CODE.test(code)) return NextResponse.redirect(new URL("/signin?error=link_expired", origin), 303);
  const to = new URL("/auth/link", origin);
  to.searchParams.set("type", "signup");
  to.searchParams.set("email", email);
  to.searchParams.set("code", code);
  return NextResponse.redirect(to, 303);
}

/** The Continue button on /auth/link: identity confirms the address and opens a session. */
export async function POST(request: NextRequest) {
  const started = performance.now();
  const requestId = requestIdFrom(request.headers) ?? newRequestId();
  const origin = originFrom(request.headers);
  const form = await request.formData().catch(() => null);
  const email = typeof form?.get("email") === "string" ? (form.get("email") as string) : "";
  const code = typeof form?.get("code") === "string" ? (form.get("code") as string) : "";

  const finish = (outcome: "ok" | "refused", to: string, errorCode?: string, userId?: string) => {
    logger[outcome === "ok" ? "info" : "warn"]("auth.confirm", {
      request_id: requestId,
      action: "POST /auth/confirm",
      duration_ms: Math.round(performance.now() - started),
      outcome,
      error_code: errorCode,
      user_id: userId,
      link_type: "signup",
    });
    return NextResponse.redirect(new URL(to, origin), 303);
  };

  // Only our own page may submit a code (no signing someone into another account from elsewhere).
  if (!sameOrigin(request.headers, origin)) return finish("refused", "/signin?error=link_expired", "cross_origin");
  if (!EMAIL.test(email) || !CODE.test(code)) return finish("refused", "/signin?error=link_expired", "bad_link");
  try {
    const reply = await bind(IdentityService, { requestId }).verifyEmail({ email, code });
    const claims = await verifyAccessToken(reply.session?.accessToken);
    const res = finish("ok", "/auth/confirmed", undefined, claims?.sub);
    if (reply.session) setSessionCookies(res, { accessToken: reply.session.accessToken, refreshToken: reply.session.refreshToken, expiresInSeconds: reply.session.expiresInSeconds || 600 });
    return res;
  } catch {
    return finish("refused", "/auth/confirmed?error=expired", "verify_failed");
  }
}

function sameOrigin(headers: Headers, origin: string): boolean {
  const sent = headers.get("origin");
  if (sent) return sent === origin;
  return headers.get("sec-fetch-site") === "same-origin";
}
