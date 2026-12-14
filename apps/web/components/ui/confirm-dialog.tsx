"use client";

import { Button, Dialog, DialogContent, DialogFooter, FieldError } from "@/components/ui";

export interface ConfirmDialogProps {
  open: boolean;
  onOpenChange: (open: boolean) => void;
  title: string;
  description?: string;
  confirmLabel?: string;
  loadingLabel?: string;
  cancelLabel?: string;
  danger?: boolean;
  loading?: boolean;
  error?: string | null;
  onConfirm: () => void;
  testId?: string;
}

/**
 * Shared confirmation dialog (UX-001): replaces native `window.confirm()` across destructive
 * actions with an accessible Radix dialog that traps focus and returns focus to its trigger.
 */
export function ConfirmDialog({
  open,
  onOpenChange,
  title,
  description,
  confirmLabel = "Confirm",
  loadingLabel = "Working…",
  cancelLabel = "Cancel",
  danger = false,
  loading = false,
  error,
  onConfirm,
  testId = "confirm-dialog",
}: ConfirmDialogProps) {
  return (
    <Dialog open={open} onOpenChange={(next) => !loading && onOpenChange(next)}>
      <DialogContent title={title} description={description} data-testid={testId}>
        {error ? <FieldError>{error}</FieldError> : null}
        <DialogFooter>
          <Button type="button" variant="ghost" disabled={loading} onClick={() => onOpenChange(false)} data-testid="confirm-dialog-cancel">
            {cancelLabel}
          </Button>
          <Button
            type="button"
            variant={danger ? "danger" : "primary"}
            loading={loading}
            loadingText={loadingLabel}
            onClick={onConfirm}
            data-testid="confirm-dialog-confirm"
          >
            {confirmLabel}
          </Button>
        </DialogFooter>
      </DialogContent>
    </Dialog>
  );
}
