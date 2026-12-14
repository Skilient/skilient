"use client";

import { X } from "@phosphor-icons/react/dist/ssr";
import { useRouter } from "next/navigation";
import { useTransition } from "react";
import { Button, useOptionalToast } from "@/components/ui";
import { dismissChecklist, dismissProgressCard, restoreChecklist } from "@/lib/actions/learn";

/** "Hide for today": the card comes back tomorrow (Pakistan time). `label` shows the words (in the sheet) instead of the corner cross. */
export function DismissCardButton({ label = false }: { label?: boolean }) {
  const [pending, startTransition] = useTransition();
  const onClick = () => startTransition(async () => void (await dismissProgressCard()));
  if (label) {
    return (
      <Button variant="ghost" size="sm" loading={pending} onClick={onClick} data-testid="progress-dismiss-sheet">
        Hide until tomorrow
      </Button>
    );
  }
  return (
    <Button
      variant="ghost"
      size="sm"
      loading={pending}
      aria-label="Hide this card until tomorrow"
      title="Hide until tomorrow"
      className="-mr-2 -mt-1 size-8 shrink-0 px-0"
      onClick={onClick}
      data-testid="progress-dismiss"
    >
      <X aria-hidden weight="bold" className="size-4" />
    </Button>
  );
}

/** Hide the checklist with an Undo toast (UX-039); also restorable in Settings. */
export function DismissChecklistButton() {
  const router = useRouter();
  const toast = useOptionalToast();
  const [pending, startTransition] = useTransition();
  return (
    <Button
      variant="ghost"
      size="sm"
      loading={pending}
      onClick={() =>
        startTransition(async () => {
          const result = await dismissChecklist();
          if (result.ok) {
            toast({
              title: "Getting started checklist hidden",
              description: "You can turn it back on any time in Settings.",
              tone: "info",
              duration: 8000,
              dedupeKey: "checklist-dismissed",
              undo: {
                label: "Undo",
                onUndo: () => {
                  void restoreChecklist().then((r) => {
                    if (r.ok) router.refresh();
                  });
                },
              },
            });
            router.refresh();
          } else {
            toast({ title: result.message, tone: "error", requestId: result.requestId });
          }
        })
      }
      data-testid="checklist-dismiss"
    >
      Hide checklist
    </Button>
  );
}
