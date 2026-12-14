"use client";

import { useRouter } from "next/navigation";
import { useId, useState, useTransition } from "react";
import { Badge, Button, ConfirmDialog, Dialog, DialogContent, DialogFooter, FieldError, Label, Textarea, useOptionalToast } from "@/components/ui";
import { decideInductionApplication } from "@/lib/actions/societies";
import { safeAction } from "@/lib/actions/safe-call";

/**
 * Officer decision controls for an induction application (UX-095):
 * - Keeps the Shortlisted state clearly visible.
 * - Accept opens a ConfirmDialog explaining the student joins the role.
 * - Decline opens a confirmation dialog with an optional kind note sent to the applicant.
 */
export function InductionDecisionControls({
  applicationId,
  applicantName,
  roleTitle,
  status,
}: {
  applicationId: string;
  applicantName: string;
  roleTitle: string;
  status: string;
}) {
  const id = useId();
  const router = useRouter();
  const toast = useOptionalToast();
  const [confirmAccept, setConfirmAccept] = useState(false);
  const [confirmDecline, setConfirmDecline] = useState(false);
  const [note, setNote] = useState("");
  const [error, setError] = useState<string | null>(null);
  const [pending, startTransition] = useTransition();

  if (status !== "pending" && status !== "shortlisted") return null;

  const runDecision = (action: "shortlist" | "accept" | "decline", declineNote = "") => {
    setError(null);
    startTransition(async () => {
      const r = await safeAction(() => decideInductionApplication({ applicationId, action, note: declineNote }));
      if (!r.ok) {
        setError(r.message);
        return;
      }
      setConfirmAccept(false);
      setConfirmDecline(false);
      setNote("");
      toast({
        title: action === "shortlist" ? `Shortlisted ${applicantName}.` : action === "accept" ? `Accepted ${applicantName}.` : `Declined ${applicantName}.`,
        tone: action === "accept" ? "success" : "info",
      });
      router.refresh();
    });
  };

  return (
    <div className="flex flex-col gap-1.5">
      <div className="flex flex-wrap items-center gap-2">
        {status === "pending" ? (
          <Button
            type="button"
            variant="secondary"
            size="sm"
            loading={pending && !confirmAccept && !confirmDecline}
            data-testid="shortlist-application"
            onClick={() => runDecision("shortlist")}
          >
            Shortlist
          </Button>
        ) : (
          <Badge tone="warning" data-testid="shortlisted-indicator">
            Shortlisted
          </Badge>
        )}
        <Button
          type="button"
          variant="primary"
          size="sm"
          disabled={pending}
          data-testid="accept-application"
          onClick={() => {
            setError(null);
            setConfirmAccept(true);
          }}
        >
          Accept
        </Button>
        <Button
          type="button"
          variant="ghost"
          size="sm"
          disabled={pending}
          data-testid="decline-application"
          onClick={() => {
            setError(null);
            setConfirmDecline(true);
          }}
        >
          Decline
        </Button>
      </div>

      {error && !confirmAccept && !confirmDecline ? <FieldError>{error}</FieldError> : null}

      <ConfirmDialog
        open={confirmAccept}
        onOpenChange={(next) => {
          setConfirmAccept(next);
          if (!next) setError(null);
        }}
        title={`Accept ${applicantName}?`}
        description={`${applicantName} will join the society as ${roleTitle} and be notified.`}
        confirmLabel="Accept"
        loading={pending}
        error={confirmAccept ? error : null}
        onConfirm={() => runDecision("accept")}
        testId="accept-application-dialog"
      />

      <Dialog
        open={confirmDecline}
        onOpenChange={(next) => {
          if (pending) return;
          setConfirmDecline(next);
          if (!next) setError(null);
        }}
      >
        <DialogContent
          title={`Decline ${applicantName}?`}
          description={`${applicantName} will be notified that their application was declined.`}
          data-testid="decline-application-dialog"
        >
          <div className="flex flex-col gap-1.5">
            <Label htmlFor={`${id}-note`}>Kind note (optional)</Label>
            <Textarea
              id={`${id}-note`}
              rows={3}
              maxLength={500}
              value={note}
              onChange={(e) => setNote(e.target.value)}
              placeholder="Thanks for applying — we'd love to see you in our next round."
              data-testid="decline-note-input"
            />
          </div>
          {confirmDecline && error ? <FieldError>{error}</FieldError> : null}
          <DialogFooter>
            <Button type="button" variant="ghost" disabled={pending} onClick={() => setConfirmDecline(false)}>
              Cancel
            </Button>
            <Button
              type="button"
              variant="danger"
              loading={pending}
              data-testid="confirm-decline-application"
              onClick={() => runDecision("decline", note)}
            >
              Decline
            </Button>
          </DialogFooter>
        </DialogContent>
      </Dialog>
    </div>
  );
}
