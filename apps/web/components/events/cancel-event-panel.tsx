"use client";

import { useRouter } from "next/navigation";
import { useId, useState } from "react";
import { Button, Dialog, DialogContent, DialogFooter, FieldError, Label, Textarea } from "@/components/ui";
import { cancelSocietyEvent } from "@/lib/actions/events";
import { safeAction } from "@/lib/actions/safe-call";
import { pkr } from "@/lib/societies/constants";

/**
 * Cancelling an event (UX-017): asks for explicit confirmation showing how many people are
 * registered and, for paid events, how many paid students are owed refunds and the PKR total.
 */
export function CancelEventPanel({
  eventId,
  paid,
  paidCount,
  refundsPkr,
  activeRegistrations,
}: {
  eventId: string;
  paid: boolean;
  paidCount: number;
  refundsPkr: number;
  activeRegistrations: number;
}) {
  const router = useRouter();
  const id = useId();
  const [reason, setReason] = useState("");
  const [open, setOpen] = useState(false);
  const [submitting, setSubmitting] = useState(false);
  const [error, setError] = useState<string | null>(null);

  async function confirmCancel() {
    if (submitting) return;
    setSubmitting(true);
    setError(null);
    try {
      const result = await safeAction(() => cancelSocietyEvent({ eventId, reason }));
      if (!result.ok) {
        setError(result.message);
        return;
      }
      setOpen(false);
      router.refresh();
    } finally {
      setSubmitting(false);
    }
  }

  return (
    <details className="neu-card max-w-xl p-5" data-testid="cancel-event-section">
      <summary className="cursor-pointer font-semibold text-text-error">Cancel the event</summary>
      <div className="mt-3 flex flex-col gap-4" data-testid="cancel-event">
        <div className="flex flex-col gap-1">
          <Label htmlFor={`${id}-reason`}>Why (everyone registered reads this)</Label>
          <Textarea
            id={`${id}-reason`}
            name="reason"
            rows={3}
            value={reason}
            onChange={(e) => setReason(e.target.value)}
            placeholder="Let registrants know why the event is cancelled"
          />
        </div>
        {paid && paidCount > 0 ? (
          <p className="rounded-md border border-error bg-bg-subtle px-3 py-2 text-body-sm text-text-primary" data-testid="cancel-refund-summary">
            <strong className="font-semibold">
              {paidCount} paid {paidCount === 1 ? "student is" : "students are"} owed refunds totalling {pkr(refundsPkr)}.
            </strong>{" "}
            Your society must send these refunds directly and mark each one sent on the Payments tab.
          </p>
        ) : null}
        {error && !open ? <FieldError>{error}</FieldError> : null}
        <div>
          <Button type="button" variant="danger" onClick={() => { setError(null); setOpen(true); }} data-testid="cancel-event-trigger">
            Cancel the event
          </Button>
        </div>
      </div>

      <Dialog open={open} onOpenChange={(next) => !submitting && setOpen(next)}>
        <DialogContent
          title="Cancel this event?"
          description="This can't be undone. Registrations will close and existing tickets will be marked Cancelled."
          data-testid="cancel-event-dialog"
        >
          <div className="flex flex-col gap-3 text-body-sm text-text-secondary">
            {activeRegistrations > 0 ? (
              <p>
                <strong className="text-text-primary">
                  {activeRegistrations} registered {activeRegistrations === 1 ? "person" : "people"}
                </strong>{" "}
                will be notified{reason.trim() ? " with your reason" : ""} and their tickets will be cancelled.
              </p>
            ) : (
              <p>No students are registered yet.</p>
            )}
            {paid && paidCount > 0 ? (
              <p className="rounded-md border border-error bg-bg-subtle p-3 text-text-primary" data-testid="cancel-dialog-refunds">
                <strong className="font-semibold">
                  Refunds owed: {pkr(refundsPkr)} across {paidCount} paid {paidCount === 1 ? "ticket" : "tickets"}.
                </strong>{" "}
                Every paid student&apos;s refund status will switch to requested. Refunds not marked sent within 14 days are flagged to Skilient.
              </p>
            ) : paid ? (
              <p>Any unpaid payment holds will be released automatically.</p>
            ) : null}
            {error ? <FieldError>{error}</FieldError> : null}
          </div>
          <DialogFooter>
            <Button type="button" variant="secondary" disabled={submitting} onClick={() => setOpen(false)}>
              Keep event
            </Button>
            <Button type="button" variant="danger" loading={submitting} onClick={() => void confirmCancel()} data-testid="cancel-event-confirm">
              {submitting ? "Cancelling…" : "Yes, cancel event"}
            </Button>
          </DialogFooter>
        </DialogContent>
      </Dialog>
    </details>
  );
}
