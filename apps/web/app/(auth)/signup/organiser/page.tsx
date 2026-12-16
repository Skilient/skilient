import type { Metadata } from "next";
import Link from "next/link";
import { AuthFrame } from "@/components/auth/auth-frame";
import { RecruiterSignupForm } from "@/app/(auth)/signup/recruiter/recruiter-signup-form";
import { getCurrentAgreement, type Agreement } from "@/lib/data/agreement";
import { getInvitePreview } from "@/lib/data/recruit-public";
import { logger } from "@/lib/log";
import { turnstileSiteKey } from "@/lib/security/turnstile";

export const metadata: Metadata = {
  title: "Create an organiser account",
  description: "Sign up with your organisation's work email to host student events on Skilient.",
};

/** /signup/organiser (December 2026 rework, part 3.4; scope section 4.3.1): work-email signup for outside hosts. */
export default async function OrganiserSignupPage({ searchParams }: PageProps<"/signup/organiser">) {
  const sp = await searchParams;
  const token = typeof sp.invite === "string" ? sp.invite : null;
  const invite = token ? await getInvitePreview(token).catch(() => null) : null;
  const agreement: Agreement | null = await getCurrentAgreement().catch((err: unknown) => {
    logger.error("signup.agreement_unavailable", { action: "GET /signup/organiser", outcome: "error", error_code: String(err).slice(0, 80) });
    return null;
  });
  return (
    <AuthFrame
      title={invite ? `Join ${invite.orgName} on Skilient` : "Create an organiser account"}
      description={
        invite
          ? `You're invited to ${invite.orgName}. Sign up with ${invite.email}.`
          : "Use your organisation's work email (personal providers like Gmail aren't accepted). Next you'll set up two-factor sign-in and your organisation details; Skilient verifies new hosts within 3 working days."
      }
      footer={
        <>
          Already have an account?{" "}
          <Link href="/signin" className="font-semibold text-text-primary underline underline-offset-4">
            Sign in
          </Link>
        </>
      }
    >
      <RecruiterSignupForm siteKey={turnstileSiteKey()} agreement={agreement} defaultEmail={invite?.email ?? ""} />
    </AuthFrame>
  );
}
