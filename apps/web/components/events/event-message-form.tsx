"use client";

import { useRouter } from "next/navigation";
import { useId, useState, useTransition } from "react";
import { Button, FieldError, HelperText, Label, Textarea, useOptionalToast } from "@/components/ui";
import { messageRegistrants } from "@/lib/actions/events";
import { safeAction } from "@/lib/actions/safe-call";

/**
 * Send a notice to event registrants (UX-139): resets the input on success and confirms with
 * both a toast and an inline status message showing the recipient count ("Sent to N people.").
 */
export function EventMessageForm({ eventId }: { eventId: string }) {
  const id = useId();
  const router = useRouter();
  const toast = useOptionalToast();
  const [body, setBody] = useState("");
  const [error, setError] = useState<string | null>(null);
  const [status, setStatus] = useState<string | null>(null);
  const [pending, startTransition] = useTransition();

  return (
    <form
      method="post"
      className="flex flex-col gap-4"
      data-testid="message-form"
      noValidate
      onSubmit={(e) => {
        e.preventDefault();
        startTransition(async () => {
          setError(null);
          setStatus(null);
          const r = await safeAction(() => messageRegistrants({ eventId, body }));
          if (!r.ok) {
            setError(r.message);
            return;
          }
          const n = r.data.sent;
          const confirmation = `Sent to ${n} ${n === 1 ? "person" : "people"}.`;
          setBody("");
          setStatus(confirmation);
          toast({ title: confirmation, tone: "success" });
          router.refresh();
        });
      }}
    >
      <div className="flex flex-col gap-1">
        <Label htmlFor={`${id}-body`}>Message</Label>
        <Textarea
          id={`${id}-body`}
          name="body"
          rows={4}
          maxLength={1000}
          value={body}
          onChange={(e) => setBody(e.target.value)}
          aria-invalid={Boolean(error)}
          aria-describedby={`${id}-help`}
        />
        <HelperText id={`${id}-help`}>Goes to everyone confirmed, waiting or on the waitlist, as a notification.</HelperText>
      </div>
      {error ? <FieldError>{error}</FieldError> : null}
      {status ? (
        <p role="status" className="text-body-sm text-text-secondary" data-testid="message-form-done">
          {status}
        </p>
      ) : null}
      <div>
        <Button type="submit" loading={pending}>
          Send to everyone registered
        </Button>
      </div>
    </form>
  );
}
