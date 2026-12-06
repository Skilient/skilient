"use client";

import type { ReactNode } from "react";
import { Dialog, DialogTrigger, SideSheetContent } from "@/components/ui";
import { AgreementText } from "./agreement-text";

/** "I agree to the Skilient User Agreement and Privacy Notice": the link opens this side sheet. */
export function AgreementSheet({
  version,
  title,
  body,
  portalNotice,
  children,
}: {
  version: number;
  title: string;
  body: string;
  /** Shown above the legal text when recruiter or university portals are off (UX-046). */
  portalNotice?: string | null;
  children: ReactNode;
}) {
  return (
    <Dialog>
      <DialogTrigger asChild>{children}</DialogTrigger>
      <SideSheetContent title={title} description={`Version ${version}`}>
        {portalNotice ? (
          <p className="mb-4 rounded-md border border-border-default bg-bg-subtle px-3 py-2 text-body-sm text-text-secondary" data-testid="agreement-portal-notice">
            {portalNotice}
          </p>
        ) : null}
        <AgreementText markdown={body} />
      </SideSheetContent>
    </Dialog>
  );
}
