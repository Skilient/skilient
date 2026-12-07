"use client";

import { useRouter } from "next/navigation";
import { useState, useTransition } from "react";
import { Button, ConfirmDialog, useOptionalToast, type ButtonProps } from "@/components/ui";
import type { ActionResult } from "@/lib/actions/result";
import { safeAction } from "@/lib/actions/safe-call";

export type ActionConfirm =
  | string
  | {
      title: string;
      description?: string;
      confirmLabel?: string;
      danger?: boolean;
    };

export interface ActionUndo {
  toastTitle: string;
  description?: string;
  label?: string;
  action: (input: unknown) => Promise<ActionResult<unknown>>;
  args: Record<string, unknown>;
}

/**
 * One button, one server action with fixed arguments (follow, join, accept, publish…). The action
 * re-checks everything in SQL; a refusal is shown under the button and announced. Irreversible
 * actions use an accessible Radix ConfirmDialog (never native window.confirm); reversible ones can
 * pass `undo` to show an Undo toast (UX-001).
 */
export function ActionButton({
  action,
  args,
  children,
  variant = "secondary",
  size = "sm",
  confirm,
  undo,
  done,
  toastMessage,
  testId,
  onDone,
}: {
  action: (input: unknown) => Promise<ActionResult<unknown>>;
  args: Record<string, unknown>;
  children: React.ReactNode;
  variant?: ButtonProps["variant"];
  size?: ButtonProps["size"];
  /** Ask in an accessible dialog before running (irreversible steps). */
  confirm?: ActionConfirm;
  /** Show an Undo toast after running (reversible steps like unfollow). */
  undo?: ActionUndo;
  /** Announced after it works. */
  done?: string;
  /** Confirmation toast shown after it works (when `undo` is not set). */
  toastMessage?: string;
  testId?: string;
  onDone?: (data: unknown) => void;
}) {
  const router = useRouter();
  const toast = useOptionalToast();
  const [open, setOpen] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const [message, setMessage] = useState<string | null>(null);
  const [pending, startTransition] = useTransition();

  const confirmConfig =
    typeof confirm === "string"
      ? { title: confirm, danger: variant === "danger" }
      : confirm
        ? { ...confirm, danger: confirm.danger ?? variant === "danger" }
        : null;

  const execute = () => {
    setError(null);
    startTransition(async () => {
      const result = await safeAction(() => action(args));
      if (!result.ok) {
        setError(result.message);
        return;
      }
      setOpen(false);
      if (done) setMessage(done);
      if (undo) {
        toast({
          title: undo.toastTitle,
          description: undo.description,
          tone: "info",
          duration: 6000,
          undo: {
            label: undo.label ?? "Undo",
            onUndo: () => {
              startTransition(async () => {
                const r = await safeAction(() => undo.action(undo.args));
                if (r.ok) router.refresh();
                else toast({ title: r.message, tone: "error" });
              });
            },
          },
        });
      } else if (toastMessage) {
        toast({ title: toastMessage, tone: "success" });
      }
      onDone?.(result.data);
      router.refresh();
    });
  };

  return (
    <span className="inline-flex flex-col gap-1">
      <Button
        type="button"
        variant={variant}
        size={size}
        loading={pending && !open}
        data-testid={testId}
        onClick={() => {
          if (confirmConfig) {
            setError(null);
            setOpen(true);
            return;
          }
          execute();
        }}
      >
        {children}
      </Button>
      {confirmConfig ? (
        <ConfirmDialog
          open={open}
          onOpenChange={(next) => {
            setOpen(next);
            if (!next) setError(null);
          }}
          title={confirmConfig.title}
          description={confirmConfig.description}
          confirmLabel={confirmConfig.confirmLabel ?? (typeof children === "string" ? children : "Confirm")}
          danger={confirmConfig.danger}
          loading={pending}
          error={error}
          onConfirm={execute}
        />
      ) : null}
      <span role="status" className="text-caption">
        {error && !open ? <span className="text-text-error">{error}</span> : message ? <span className="text-text-secondary">{message}</span> : null}
      </span>
    </span>
  );
}
