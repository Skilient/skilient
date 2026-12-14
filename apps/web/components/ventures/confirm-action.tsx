"use client";

import { useRouter } from "next/navigation";
import { useState, useTransition } from "react";
import { FormAlert } from "@/components/auth/form-alert";
import { Button, Dialog, DialogClose, DialogContent, DialogFooter, DialogTrigger, useOptionalToast } from "@/components/ui";
import type { ActionError, ActionResult } from "@/lib/actions/result";

/**
 * A button that runs a bound server action, optionally behind a confirm dialog. Server pages
 * pass `action.bind(null, ...)`, so the ids travel as bound arguments and SQL re-checks them.
 */
export function ConfirmAction({
  action,
  label,
  pendingLabel = "Working…",
  confirm,
  confirmLabel,
  variant = "ghost",
  size = "sm",
  danger = false,
  ariaLabel,
  toastMessage,
}: {
  action: () => Promise<ActionResult<unknown>>;
  label: string;
  pendingLabel?: string;
  confirm?: { title: string; description: string };
  confirmLabel?: string;
  variant?: "primary" | "secondary" | "ghost" | "danger";
  size?: "sm" | "md";
  danger?: boolean;
  /** A fuller name when several buttons share one label (e.g. "Confirm Amna's entry"). */
  ariaLabel?: string;
  /** Optional toast title shown when the action succeeds. */
  toastMessage?: string;
}) {
  const router = useRouter();
  const toast = useOptionalToast();
  const [open, setOpen] = useState(false);
  const [error, setError] = useState<ActionError | null>(null);
  const [pending, startTransition] = useTransition();

  const run = () =>
    startTransition(async () => {
      setError(null);
      const result = await action();
      if (result.ok) {
        setOpen(false);
        if (toastMessage) toast({ title: toastMessage, tone: "success" });
        router.refresh();
      } else {
        setError(result);
      }
    });

  if (!confirm) {
    return (
      <span className="inline-flex flex-col gap-2">
        <Button variant={variant} size={size} loading={pending} loadingText={pendingLabel} onClick={run} aria-label={ariaLabel}>
          {label}
        </Button>
        {error ? <FormAlert requestId={error.requestId}>{error.message}</FormAlert> : null}
      </span>
    );
  }

  return (
    <Dialog
      open={open}
      onOpenChange={(o) => {
        setOpen(o);
        if (!o) setError(null);
      }}
    >
      <DialogTrigger asChild>
        <Button variant={variant} size={size} aria-label={ariaLabel}>
          {label}
        </Button>
      </DialogTrigger>
      <DialogContent title={confirm.title} description={confirm.description}>
        {error ? <FormAlert requestId={error.requestId}>{error.message}</FormAlert> : null}
        <DialogFooter>
          <DialogClose asChild>
            <Button variant="ghost">Cancel</Button>
          </DialogClose>
          <Button variant={danger ? "danger" : "primary"} loading={pending} loadingText={pendingLabel} onClick={run}>
            {confirmLabel ?? label}
          </Button>
        </DialogFooter>
      </DialogContent>
    </Dialog>
  );
}
