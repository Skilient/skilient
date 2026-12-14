import type { Metadata } from "next";
import { AgreementText } from "@/components/agreement/agreement-text";
import { legalPages } from "@/content/marketing";
import { getCurrentAgreement } from "@/lib/data/agreement";
import { getPortals } from "@/lib/data/portals";
import { logger } from "@/lib/log";
import { splitAgreement } from "@/lib/legal/parts";
import { agreementPortalNotice } from "@/lib/portals/copy";

const copy = legalPages.privacy;

// The agreement comes from identity at request time (cached five minutes), never from the build.
export const dynamic = "force-dynamic";

export const metadata: Metadata = { title: copy.title, description: copy.description };

/** /privacy (PRD 5.1): the privacy notice from the current agreement, on its own URL for Google's policy requirements. */
export default async function PrivacyPage() {
  const [agreement, portals] = await Promise.all([
    getCurrentAgreement().catch((err: unknown) => {
      logger.error("privacy.agreement_unavailable", { action: "GET /privacy", outcome: "error", error_code: String(err).slice(0, 80) });
      return null;
    }),
    getPortals(),
  ]);
  const privacy = agreement ? splitAgreement(agreement.body).privacy : null;
  const portalNotice = agreementPortalNotice(portals);
  return (
    <article aria-labelledby="page-title" className="mx-auto flex max-w-[44rem] flex-col gap-6 px-[var(--page-gutter)] pt-12 pb-20 sm:pt-16">
      <header className="flex flex-col gap-2">
        <h1 id="page-title" className="font-display text-h1">
          {copy.title}
        </h1>
      </header>
      {portalNotice ? (
        <p className="rounded-md border border-border-default bg-bg-subtle px-4 py-3 text-body-sm text-text-secondary" data-testid="agreement-portal-notice">
          {portalNotice}
        </p>
      ) : null}
      {privacy ? <AgreementText markdown={privacy} /> : <p className="text-body text-text-secondary">{copy.unavailable}</p>}
    </article>
  );
}
