import type { Metadata } from "next";
import Link from "next/link";
import { AgreementText } from "@/components/agreement/agreement-text";
import { getCurrentAgreement } from "@/lib/data/agreement";
import { getPortals } from "@/lib/data/portals";
import { safeNext } from "@/lib/auth/gate";
import { agreementPortalNotice } from "@/lib/portals/copy";
import { identity } from "@/lib/services/identity";
import { viewerClaims } from "@/lib/services/server";
import { AcceptAgreementForm } from "./accept-form";

export const metadata: Metadata = { title: "User Agreement" };

/**
 * Blocking agreement screen (PRD 5.27): a newly published version must be accepted at the
 * next sign-in, with a short "What changed"; Google signups accept here the first time.
 */
export default async function AgreementPage({ searchParams }: PageProps<"/agreement">) {
  const params = await searchParams;
  const next = safeNext(typeof params.next === "string" ? params.next : null);
  const [agreement, claims, portals] = await Promise.all([getCurrentAgreement(), viewerClaims(), getPortals()]);
  const portalNotice = agreementPortalNotice(portals);
  // Live check from identity so Google sign-ups and newly published versions get the exact "What changed" state (W13 Q4).
  const isUpdate = claims
    ? await (await identity())
        .getGateState({})
        .then((g) => g.hasAcceptedBefore)
        .catch(() => claims.gate?.has_accepted_before === true)
    : false;

  if (!agreement) {
    return (
      <main className="mx-auto max-w-2xl px-[var(--page-gutter)] py-10">
        <h1 className="font-display text-h1">User Agreement</h1>
        <p className="mt-3 text-body text-text-secondary">There&apos;s no agreement to accept right now.</p>
      </main>
    );
  }

  return (
    <main className="mx-auto flex max-w-2xl flex-col gap-6 px-[var(--page-gutter)] py-10">
      <div>
        <h1 className="font-display text-h1">{isUpdate ? "We've updated our User Agreement" : agreement.title}</h1>
        <p className="mt-2 text-body text-text-secondary">
          {isUpdate
            ? "Read what changed, then accept to keep using Skilient."
            : "Accept the User Agreement and Privacy Notice to finish setting up your account."}
        </p>
      </div>
      {isUpdate && agreement.summary ? (
        <section aria-labelledby="changes" className="rounded-lg border border-border-default bg-bg-surface p-5">
          <h2 id="changes" className="text-h4">
            What changed
          </h2>
          <p className="mt-2 text-body text-text-secondary">{agreement.summary}</p>
        </section>
      ) : null}
      <section
        aria-label={`${agreement.title}, version ${agreement.version}`}
        className="max-h-[50dvh] overflow-y-auto rounded-lg border border-border-default bg-bg-surface p-5"
        tabIndex={0}
      >
        {portalNotice ? (
          <p className="mb-4 rounded-md border border-border-default bg-bg-subtle px-3 py-2 text-body-sm text-text-secondary" data-testid="agreement-portal-notice">
            {portalNotice}
          </p>
        ) : null}
        <AgreementText markdown={agreement.body} />
      </section>
      <AcceptAgreementForm version={agreement.version} next={next} />
      {isUpdate ? (
        <p className="border-t border-border-muted pt-4 text-body-sm text-text-secondary">
          Don&apos;t agree?{" "}
          <Link href="/settings/account/delete" className="font-semibold text-text-primary underline underline-offset-4">
            Delete your account
          </Link>
          . Deleting starts a 14-day cooling-off period during which your account is paused and you can still cancel.
        </p>
      ) : null}
    </main>
  );
}
