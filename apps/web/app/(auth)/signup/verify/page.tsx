import { IdentityService } from "@skilient/contracts/identity/v1/identity_pb";
import type { Metadata, Route } from "next";
import Link from "next/link";
import { redirect } from "next/navigation";
import { AuthFrame } from "@/components/auth/auth-frame";
import { Button } from "@/components/ui";
import { pendingVerification } from "@/lib/auth/cookies";
import { homeFor, type GateState } from "@/lib/auth/gate";
import { callIdentity } from "@/lib/services/server";
import { bind } from "@/lib/services/transport";
import { VerifyForm } from "./verify-form";

export const metadata: Metadata = { title: "Confirm your email", robots: { index: false } };

export default async function VerifyEmailPage({ searchParams }: PageProps<"/signup/verify">) {
  const who = await callIdentity();
  if (who.claims) {
    const gate: GateState | null = who.claims.gate ? { ...who.claims.gate, username: null } : null;
    redirect((gate ? homeFor(gate) : "/feed") as Route);
  }

  const email = await pendingVerification();
  if (!email) {
    return (
      <AuthFrame title="Nothing to confirm here" description="This page only works right after you sign up, in the same browser.">
        <div className="flex flex-col gap-3 sm:flex-row">
          <Button asChild size="lg" className="flex-1">
            <Link href="/signin">Sign in</Link>
          </Button>
          <Button asChild variant="secondary" size="lg" className="flex-1">
            <Link href="/signup">Sign up</Link>
          </Button>
        </div>
      </AuthFrame>
    );
  }

  // UX-090: if the email was already confirmed on another device, move forward instead of restarting the resend timer.
  const alreadyConfirmed = await bind(IdentityService, { requestId: who.requestId })
    .resolveEmails({ emails: [email] })
    .then((r) => Boolean(r.emails[0]?.userId))
    .catch(() => false);
  if (alreadyConfirmed) {
    redirect("/signin?confirmed=1");
  }

  const params = await searchParams;
  const fromSignin = params.from === "signin";
  const resentParam = typeof params.resent === "string" ? params.resent : null;
  const initialNotice = fromSignin
    ? resentParam === "1"
      ? `Confirm your email first. We sent a new code to ${email}.`
      : resentParam === "limited"
        ? "Confirm your email first. You've reached the resend limit for this hour—use the newest code in your inbox or try again later."
        : `Confirm your email first. Enter the code sent to ${email}, or send a new one below.`
    : null;

  return (
    <AuthFrame
      title="Check your inbox"
      description={
        <>
          We sent a 6-digit code to <strong className="font-semibold text-text-primary">{email}</strong>. Enter it
          here, or open the link in the email. The code works for 15 minutes.
        </>
      }
      footer={
        <>
          Wrong address?{" "}
          <Link href="/signup" className="font-semibold text-text-primary underline underline-offset-4">
            Sign up again
          </Link>
        </>
      }
    >
      <VerifyForm email={email} initialNotice={initialNotice} resetCooldownOnMount={fromSignin && resentParam === "1"} />
    </AuthFrame>
  );
}
