import { ArrowRight, CalendarCheck, SealCheck, UsersThree } from "@phosphor-icons/react/dist/ssr";
import type { Metadata } from "next";
import Link from "next/link";
import { buttonClass } from "@/components/ui";

export const metadata: Metadata = {
  title: "Host events on Skilient",
  description: "Run workshops, talks and hackathons for university students across Pakistan, with verified attendance certificates.",
  alternates: { canonical: "/host" },
};

/** /host (December 2026 rework, part 3.4; scope section 4.3 & 4.3.1): organiser onboarding entry point. */
export default function HostPage() {
  return (
    <main className="mx-auto flex w-full max-w-4xl flex-col gap-10 px-[var(--page-gutter)] py-12 sm:py-16">
      <section className="flex flex-col gap-4">
        <p className="text-caption font-semibold tracking-wide text-text-secondary uppercase">Skilient · Host</p>
        <h1 className="font-serif text-h1 sm:text-[2.5rem] sm:leading-tight">
          Run events for university students in Pakistan
        </h1>
        <p className="max-w-prose text-body text-text-secondary">
          Companies, NGOs, startups and incubators host workshops, tech talks and hackathons directly on Skilient.
          Reach students at chosen universities or nationwide, check guests in with QR codes, and issue verified
          certificates that appear on students&apos; Skilient profiles.
        </p>
        <div className="flex flex-wrap items-center gap-3 pt-2">
          <Link href="/signup/organiser" className={buttonClass("primary", "lg")} data-testid="host-cta">
            Create an organiser account
            <ArrowRight aria-hidden weight="bold" className="size-4" />
          </Link>
          <Link href="/signin" className={buttonClass("secondary", "lg")}>
            Sign in
          </Link>
        </div>
      </section>

      <section aria-labelledby="how-h" className="grid gap-4 sm:grid-cols-3">
        <h2 id="how-h" className="sr-only">
          How hosting works
        </h2>
        <div className="neu-card flex flex-col gap-2 p-5">
          <UsersThree aria-hidden weight="bold" className="size-6 text-[var(--signal-ink)]" />
          <h3 className="text-h4">1. Work email &amp; proof</h3>
          <p className="text-body-sm text-text-secondary">
            Sign up with your organisation&apos;s work email, add your details and proof, and draft events while we review within 3 working days.
          </p>
        </div>
        <div className="neu-card flex flex-col gap-2 p-5">
          <CalendarCheck aria-hidden weight="bold" className="size-6 text-[var(--signal-ink)]" />
          <h3 className="text-h4">2. Publish &amp; check in</h3>
          <p className="text-body-sm text-text-secondary">
            Choose specific universities, all students on Skilient, or anyone with the link. Scan signed QR tickets at the door.
          </p>
        </div>
        <div className="neu-card flex flex-col gap-2 p-5">
          <SealCheck aria-hidden weight="bold" className="size-6 text-[var(--signal-ink)]" />
          <h3 className="text-h4">3. Verified certificates</h3>
          <p className="text-body-sm text-text-secondary">
            Once verified, your organisation issues cryptographically signed attendance and placement certificates checkable at /verify.
          </p>
        </div>
      </section>
    </main>
  );
}
