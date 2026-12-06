"use client";

import { ListChecks } from "@phosphor-icons/react/dist/ssr";
import { useState, useTransition } from "react";
import { useOptionalToast } from "@/components/ui";
import { restoreChecklist } from "@/lib/actions/learn";

/** Settings row (UX-039): restores the getting-started checklist on Home. */
export function ShowChecklistButton() {
  const toast = useOptionalToast();
  const [pending, startTransition] = useTransition();
  const [restored, setRestored] = useState(false);

  return (
    <button
      type="button"
      onClick={() =>
        startTransition(async () => {
          const result = await restoreChecklist();
          if (result.ok) {
            setRestored(true);
            toast({ title: "Getting started checklist restored on Home", tone: "success" });
          } else {
            toast({ title: result.message, tone: "error", requestId: result.requestId });
          }
        })
      }
      disabled={pending}
      aria-busy={pending || undefined}
      className="flex w-full items-center gap-4 px-5 py-4 text-left hover:bg-bg-subtle disabled:opacity-60"
      data-testid="show-checklist"
    >
      <ListChecks aria-hidden weight="bold" className="size-6 shrink-0 text-text-muted" />
      <span className="min-w-0 flex-1">
        <span className="block text-h4">Show getting started checklist</span>
        <span className="block text-body-sm text-text-secondary">
          {restored ? "Restored — it will show on your Home feed." : "Bring back the getting-started checklist on your Home feed."}
        </span>
      </span>
    </button>
  );
}
