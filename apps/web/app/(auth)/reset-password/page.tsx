import type { Metadata } from "next";
import Link from "next/link";
import { AuthFrame } from "@/components/auth/auth-frame";
import { Button } from "@/components/ui";
import { ResetForm } from "./reset-form";

export const metadata: Metadata = { title: "Choose a new password", robots: { index: false } };

/** Identity's reset email links here with a one-time token (`?token=`); identity checks it when the form is sent. */
export default async function ResetPasswordPage({ searchParams }: PageProps<"/reset-password">) {
  const params = await searchParams;
  const token = typeof params.token === "string" && /^[A-Za-z0-9_-]{16,200}$/.test(params.token) ? params.token : null;

  if (!token) {
    return (
      <AuthFrame title="This link has expired" description="Reset links work once, for one hour. Ask for a new one.">
        <Button asChild size="lg" className="w-full">
          <Link href="/forgot-password">Send a new link</Link>
        </Button>
      </AuthFrame>
    );
  }
  return (
    <AuthFrame
      title="Choose a new password"
      description="At least 10 characters. Saving it signs you out on every other device."
    >
      <ResetForm token={token} />
    </AuthFrame>
  );
}
