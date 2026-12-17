import type { Metadata } from "next";
import { redirect } from "next/navigation";
import { PortalHeader } from "@/components/recruit/portal-header";
import { getPortals } from "@/lib/data/portals";
import { getMyOrg } from "@/lib/features/organizations/data";

export const metadata: Metadata = { title: { template: "%s · Host", default: "Skilient · Host" }, robots: { index: false, follow: false } };

/** Organisation workspace (PRD 5.20 + December 2026 rework, part 3.4): organiser events, organisation page, team and settings. */
export default async function OrgLayout({ children }: LayoutProps<"/org">) {
  const [org, portals] = await Promise.all([getMyOrg(), getPortals()]);
  if (!org || org.member_status !== "active") redirect("/org/join");
  return (
    <div className="mx-auto flex w-full max-w-page flex-col gap-6 px-[var(--page-gutter)] py-6">
      <PortalHeader org={org} recruiterPortal={portals.recruiter} />
      {children}
    </div>
  );
}
