import { IdentityService } from "@skilient/contracts/identity/v1/identity_pb";
import { NextResponse, type NextRequest } from "next/server";
import { clearPendingVerification, pendingVerification } from "@/lib/auth/cookies";
import { homeFor, type GateState } from "@/lib/auth/gate";
import { callIdentity } from "@/lib/services/server";
import { bind } from "@/lib/services/transport";

export const dynamic = "force-dynamic";

const NO_STORE = { "cache-control": "no-store" } as const;

/**
 * Lightweight confirmation check for /signup/verify (UX-090): checks whether this browser already
 * received a session (confirmed in another tab) OR whether the address held in the HttpOnly
 * pending-verification cookie was already confirmed on another device. Never accepts an email
 * parameter from the client.
 */
export async function GET(request: NextRequest) {
  const site = request.headers.get("sec-fetch-site");
  if (site && site !== "same-origin") return new NextResponse(null, { status: 403 });

  const who = await callIdentity();
  if (who.claims) {
    const gate: GateState | null = who.claims.gate ? { ...who.claims.gate, username: null } : null;
    const next = gate ? homeFor(gate) : "/feed";
    return NextResponse.json({ status: "signed_in", next }, { headers: NO_STORE });
  }

  const email = await pendingVerification();
  if (!email) {
    return NextResponse.json({ status: "none" }, { headers: NO_STORE });
  }

  try {
    const res = await bind(IdentityService, { requestId: who.requestId }).resolveEmails({ emails: [email] });
    const confirmed = Boolean(res.emails[0]?.userId);
    if (confirmed) {
      await clearPendingVerification();
      return NextResponse.json({ status: "confirmed_elsewhere" }, { headers: NO_STORE });
    }
  } catch {
    // Degrade quietly to pending if identity is transiently unavailable.
  }

  return NextResponse.json({ status: "pending" }, { headers: NO_STORE });
}
