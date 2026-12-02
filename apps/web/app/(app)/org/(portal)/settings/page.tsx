import type { Metadata } from "next";
import Link from "next/link";
import { notFound } from "next/navigation";
import { OrgDocumentForm } from "@/components/recruit/org-document-form";
import { CompanyPageForm } from "@/components/recruit/org-forms";
import { doc as parse } from "@/lib/services/doc";
import { market } from "@/lib/services/market";
import { dayLabel } from "@/lib/format/time";
import { getMyOrg } from "@/lib/features/organizations/data";

export const metadata: Metadata = { title: "Company page" };

/** /org/settings (PRD 5.20): the page students read before answering a contact request. */
export default async function CompanySettingsPage() {
  const org = await getMyOrg();
  if (org?.role !== "admin") notFound();
  const doc = parse<{ path: string | null; at: string | null } | null>((await (await market()).myOrgDocument({})).json);
  return (
    <main className="flex max-w-2xl flex-col gap-6">
      <div>
        <h1 className="font-display text-h1">Company page</h1>
        <p className="text-body text-text-secondary">
          Students see this before they answer your contact requests:{" "}
          <Link href={`/companies/${org.slug}`} className="font-semibold underline underline-offset-4">/companies/{org.slug}</Link>. Hiring and response statistics are never shown.
        </p>
      </div>
      <CompanyPageForm initial={{ about: org.about ?? "", locations: org.locations, industry: org.industry, size: org.size, linkedinUrl: org.linkedin_url ?? "" }} />
      <OrgDocumentForm orgId={org.id} uploadedLabel={doc?.at ? dayLabel(doc.at) : null} />
    </main>
  );
}
