import Link from "next/link";
import { Badge } from "@/components/ui";
import { RecruitNav } from "@/components/recruit/recruit-nav";
import type { MyOrg } from "@/lib/features/organizations/data";
import { ORG_STATUS_LABELS } from "@/lib/recruit/constants";

/** Organisation name, verification state and workspace nav, shared by /org (Host) and /recruit (when open). */
export function PortalHeader({ org, recruiterPortal = false }: { org: MyOrg; recruiterPortal?: boolean }) {
  return (
    <header className="flex flex-col gap-2">
      <div className="flex flex-wrap items-center gap-2">
        <p className="text-caption font-semibold text-text-secondary uppercase">
          {recruiterPortal ? "Skilient · Recruiter" : "Skilient · Host"} · {org.name}
        </p>
        <Badge tone={org.status === "verified" ? "verified" : org.status === "pending" ? "info" : "warning"} data-testid="org-status">
          {ORG_STATUS_LABELS[org.status]}
        </Badge>
      </div>
      {org.status !== "verified" ? (
        <p className="rounded-md border border-border-default bg-bg-subtle px-3 py-2 text-body-sm" data-testid="org-banner">
          {org.status === "pending" ? (
            <>
              Under review · within 3 working days. You can draft events and build your{" "}
              <Link href="/org/settings" className="font-semibold underline underline-offset-4">
                organisation page
              </Link>{" "}
              while under review; Publish unlocks once verified.
            </>
          ) : org.status === "suspended" ? (
            <>Your organisation is suspended{org.status_reason ? `: ${org.status_reason}` : ""}. Publishing is paused. Reply to the email from Skilient to appeal.</>
          ) : (
            <>Skilient couldn&apos;t verify this organisation{org.status_reason ? `: ${org.status_reason}` : ""}.</>
          )}
        </p>
      ) : null}
      <RecruitNav role={org.role} recruiterPortal={recruiterPortal} />
    </header>
  );
}
