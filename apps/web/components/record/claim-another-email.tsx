"use client";

import { useRouter } from "next/navigation";
import { useId, useState, useTransition } from "react";
import { CodeInput } from "@/components/auth/code-input";
import { FormAlert } from "@/components/auth/form-alert";
import { Button, Field, Input } from "@/components/ui";
import { confirmClaimEmail, startClaimEmail } from "@/lib/actions/record";

/**
 * "Claim with another email" (December 2026 rework, part 3.3; scope section 5.1 step 8):
 * lets a student who registered as an event guest with a different address (e.g. Gmail) verify that address
 * via a 6-digit email code and move its held Record certificates and guest registrations onto their account.
 */
export function ClaimAnotherEmail() {
  const id = useId();
  const router = useRouter();
  const [open, setOpen] = useState(false);
  const [step, setStep] = useState<"email" | "code" | "done">("email");
  const [email, setEmail] = useState("");
  const [challengeId, setChallengeId] = useState("");
  const [code, setCode] = useState("");
  const [claimed, setClaimed] = useState(0);
  const [error, setError] = useState<string | null>(null);
  const [pending, startTransition] = useTransition();

  function sendCode(e?: React.FormEvent) {
    e?.preventDefault();
    setError(null);
    startTransition(async () => {
      const r = await startClaimEmail({ email });
      if (!r.ok) {
        setError(r.message);
        return;
      }
      setChallengeId(r.data.challengeId);
      setCode("");
      setStep("code");
    });
  }

  function verifyCode(e?: React.FormEvent) {
    e?.preventDefault();
    setError(null);
    startTransition(async () => {
      const r = await confirmClaimEmail({ challengeId, email, code });
      if (!r.ok) {
        setError(r.message);
        return;
      }
      setClaimed(r.data.claimed);
      setStep("done");
      router.refresh();
    });
  }

  return (
    <section aria-labelledby={`${id}-h`} className="neu-card flex flex-col gap-3 p-5" data-testid="claim-another-email">
      <div className="flex flex-wrap items-center justify-between gap-3">
        <div className="flex flex-col gap-1">
          <h2 id={`${id}-h`} className="text-h4">
            Claim with another email
          </h2>
          <p className="text-body-sm text-text-secondary">
            Registered for an event as a guest with Gmail or another address? Verify that email to move its waiting certificates and tickets to your account.
          </p>
        </div>
        {!open ? (
          <Button type="button" variant="secondary" data-testid="claim-another-open" onClick={() => setOpen(true)}>
            Verify another email
          </Button>
        ) : null}
      </div>

      {open && step === "email" ? (
        <form method="post" onSubmit={sendCode} className="flex flex-col gap-3 pt-1">
          {error ? <FormAlert>{error}</FormAlert> : null}
          <Field id={`${id}-email`} label="Email used at the event">
            <Input
              id={`${id}-email`}
              type="email"
              required
              autoComplete="email"
              placeholder="you@gmail.com"
              value={email}
              onChange={(e) => setEmail(e.target.value)}
            />
          </Field>
          <div className="flex flex-wrap items-center gap-2">
            <Button type="submit" loading={pending} loadingText="Sending code…" data-testid="claim-another-send">
              Send 6-digit code
            </Button>
            <Button
              type="button"
              variant="ghost"
              onClick={() => {
                setOpen(false);
                setError(null);
              }}
            >
              Cancel
            </Button>
          </div>
        </form>
      ) : null}

      {open && step === "code" ? (
        <form method="post" onSubmit={verifyCode} className="flex flex-col gap-3 pt-1">
          {error ? <FormAlert>{error}</FormAlert> : null}
          <p className="text-body-sm text-text-secondary">
            Enter the 6-digit code sent to <strong className="text-text-primary">{email}</strong>. It works for 15 minutes.
          </p>
          <CodeInput id={`${id}-code`} value={code} onChange={setCode} label="Verification code" />
          <div className="flex flex-wrap items-center gap-2">
            <Button type="submit" loading={pending} loadingText="Checking…" disabled={code.length !== 6} data-testid="claim-another-confirm">
              Verify and claim
            </Button>
            <Button
              type="button"
              variant="ghost"
              onClick={() => {
                setStep("email");
                setError(null);
              }}
            >
              Use another email
            </Button>
          </div>
        </form>
      ) : null}

      {open && step === "done" ? (
        <div className="flex flex-col gap-2 pt-1" data-testid="claim-another-done">
          <p className="text-body-sm text-text-primary">
            {claimed > 0
              ? `${claimed} ${claimed === 1 ? "certificate" : "certificates"} added to your Record. They are being signed now and will appear in a minute.`
              : "Address verified. No unclaimed certificates were waiting there, and any guest event registrations under that address have been linked to your account."}
          </p>
          <div>
            <Button
              type="button"
              variant="secondary"
              onClick={() => {
                setStep("email");
                setEmail("");
                setCode("");
                setChallengeId("");
                setError(null);
              }}
            >
              Claim another address
            </Button>
          </div>
        </div>
      ) : null}
    </section>
  );
}
