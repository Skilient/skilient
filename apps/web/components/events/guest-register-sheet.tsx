"use client";

import type { Route } from "next";
import Link from "next/link";
import { useRouter } from "next/navigation";
import { useId, useState, useTransition } from "react";
import { CodeInput } from "@/components/auth/code-input";
import { FormAlert } from "@/components/auth/form-alert";
import { Turnstile } from "@/components/auth/turnstile";
import { Button, Dialog, DialogContent, DialogTrigger, Field, Input, Label, Textarea } from "@/components/ui";
import { confirmGuestRegistration, startGuestRegistration } from "@/lib/actions/event-guests";

export interface GuestRegisterSheetProps {
  eventId: string;
  title: string;
  host: string;
  ticketTypes: { id: string; name: string; left: number }[];
  questions: { position: number; label: string; kind: string; options: string[]; required: boolean }[];
  approvalMode: string;
  /** Which addresses may register: any, any university's, or these universities'. */
  guests: "any" | "any_university" | "universities";
  guestUniversities: string[];
  siteKey: string | null;
}

/**
 * Register without an account (December 2026 rework, part 3.2): name, email, the host's questions and the check
 * that you're human, then a 6-digit code from the email. The seat (or the waitlist) is taken once the code is right,
 * and the guest lands on their ticket page. The host sees the name and email; the form says so.
 */
export function GuestRegisterSheet({ eventId, title, host, ticketTypes, questions, approvalMode, guests, guestUniversities, siteKey }: GuestRegisterSheetProps) {
  const id = useId();
  const router = useRouter();
  const [open, setOpen] = useState(false);
  const [step, setStep] = useState<"form" | "code">("form");
  const [name, setName] = useState("");
  const [email, setEmail] = useState("");
  const [ticket, setTicket] = useState(ticketTypes[0]?.id ?? "");
  const [answers, setAnswers] = useState<(string | string[])[]>(questions.map((q) => (q.kind === "multi" ? [] : "")));
  const [token, setToken] = useState<string | null>(null);
  const [resetKey, setResetKey] = useState(0);
  const [pendingId, setPendingId] = useState("");
  const [code, setCode] = useState("");
  const [error, setError] = useState<string | null>(null);
  const [fields, setFields] = useState<Record<string, string>>({});
  const [pending, startTransition] = useTransition();
  const chosen = ticketTypes.find((t) => t.id === ticket);
  const next = encodeURIComponent(`/events/${eventId}`);

  const emailHint =
    guests === "any"
      ? "Any email works. We send a code to check it's yours."
      : guests === "any_university"
        ? "Use your university email. We send a code to check it's yours."
        : `Use your ${guestUniversities.length === 1 ? guestUniversities[0] : "university"} email. We send a code to check it's yours.`;

  function send(e?: React.FormEvent) {
    e?.preventDefault();
    setError(null);
    setFields({});
    startTransition(async () => {
      const r = await startGuestRegistration({ eventId, name, email, ticketTypeId: ticket, answers, turnstileToken: token ?? undefined });
      setResetKey((k) => k + 1);
      if (!r.ok) {
        setFields(r.fields ?? {});
        return setError(r.message);
      }
      setPendingId(r.data.pendingId);
      setCode("");
      setStep("code");
    });
  }

  function confirm(e: React.FormEvent) {
    e.preventDefault();
    setError(null);
    startTransition(async () => {
      const r = await confirmGuestRegistration({ pendingId, code });
      if (!r.ok) return setError(r.message);
      setOpen(false);
      router.push(`/events/${r.data.eventId}/guest?t=${encodeURIComponent(r.data.token)}` as Route);
    });
  }

  return (
    <Dialog
      open={open}
      onOpenChange={(o) => {
        setOpen(o);
        if (!o) setStep("form");
      }}
    >
      <DialogTrigger asChild>
        <Button size="lg" data-testid="guest-register">
          Register with your email
        </Button>
      </DialogTrigger>
      <DialogContent
        title={step === "form" ? "Register" : "Check your email"}
        description={step === "form" ? title : `We sent a 6-digit code to ${email}. It works for 15 minutes.`}
        className="max-h-[90dvh] overflow-y-auto"
      >
        {step === "form" ? (
          <form method="post" onSubmit={send} className="flex flex-col gap-4" data-testid="guest-form" noValidate>
            {error ? <FormAlert>{error}</FormAlert> : null}
            <Field id={`${id}-name`} label="Your name" error={fields.name}>
              <Input id={`${id}-name`} autoComplete="name" maxLength={120} required value={name} onChange={(e) => setName(e.target.value)} />
            </Field>
            <Field id={`${id}-email`} label="Email" error={fields.email} helper={emailHint}>
              <Input id={`${id}-email`} type="email" autoComplete="email" maxLength={254} required value={email} onChange={(e) => setEmail(e.target.value)} />
            </Field>
            {ticketTypes.length > 1 ? (
              <fieldset className="flex flex-col gap-2">
                <legend className="text-label text-text-secondary uppercase">Ticket</legend>
                {ticketTypes.map((t) => (
                  <label key={t.id} className="neu-tile flex min-h-[44px] items-center justify-between gap-3 p-3 text-body">
                    <span className="flex items-center gap-2">
                      <input type="radio" name={`${id}-ticket`} value={t.id} checked={ticket === t.id} onChange={() => setTicket(t.id)} className="size-4 accent-[var(--primary)]" />
                      {t.name}
                    </span>
                    <span className="neu-mono text-text-secondary">Free · {t.left > 0 ? `${t.left} left` : "waitlist"}</span>
                  </label>
                ))}
              </fieldset>
            ) : null}
            {questions.map((q, i) => (
              <div key={q.position} className="flex flex-col gap-1.5">
                {q.kind === "single" || q.kind === "multi" ? (
                  <fieldset className="flex flex-col gap-1.5">
                    <legend className="text-body font-semibold">
                      {q.label}
                      {q.required ? <span className="text-text-secondary"> (required)</span> : null}
                    </legend>
                    {q.options.map((o) => (
                      <label key={o} className="flex min-h-[44px] items-center gap-2 text-body">
                        <input
                          type={q.kind === "single" ? "radio" : "checkbox"}
                          name={`${id}-q${i}`}
                          value={o}
                          checked={q.kind === "single" ? answers[i] === o : (answers[i] as string[]).includes(o)}
                          onChange={(e) =>
                            setAnswers(answers.map((a, j) => (j !== i ? a : q.kind === "single" ? o : e.target.checked ? [...(a as string[]), o] : (a as string[]).filter((x) => x !== o))))
                          }
                          className="size-4 accent-[var(--primary)]"
                        />
                        {o}
                      </label>
                    ))}
                  </fieldset>
                ) : (
                  <>
                    <Label htmlFor={`${id}-q${i}`}>
                      {q.label}
                      {q.required ? <span className="text-text-secondary"> (required)</span> : null}
                    </Label>
                    {q.kind === "long" ? (
                      <Textarea id={`${id}-q${i}`} rows={3} maxLength={2000} value={answers[i] as string} onChange={(e) => setAnswers(answers.map((a, j) => (j === i ? e.target.value : a)))} />
                    ) : (
                      <Input id={`${id}-q${i}`} maxLength={200} value={answers[i] as string} onChange={(e) => setAnswers(answers.map((a, j) => (j === i ? e.target.value : a)))} />
                    )}
                  </>
                )}
              </div>
            ))}
            {siteKey ? <Turnstile siteKey={siteKey} onToken={setToken} resetKey={resetKey} action="event_guest" /> : null}
            <p className="text-body-sm text-text-secondary" data-testid="guest-privacy">
              {host} will see your name and email. We use them only for this event and delete them 180 days after it.
              {approvalMode === "manual" ? ` ${host} approves each registration.` : ""}{" "}
              <Link href={"/privacy" as Route} className="underline underline-offset-4" target="_blank">
                Privacy notice
              </Link>
            </p>
            <Button type="submit" loading={pending} loadingText="Sending the code…" disabled={Boolean(siteKey) && !token} data-testid="guest-send-code">
              {chosen && chosen.left <= 0 ? "Join the waitlist" : "Send me a code"}
            </Button>
            <p className="text-body-sm text-text-secondary">
              On Skilient?{" "}
              <Link href={`/signin?next=${next}` as Route} className="font-semibold underline underline-offset-4">
                Sign in to register
              </Link>
            </p>
          </form>
        ) : (
          <form method="post" onSubmit={confirm} className="flex flex-col gap-4" data-testid="guest-code-form">
            {error ? <FormAlert>{error}</FormAlert> : null}
            <CodeInput id={`${id}-code`} label="Code" value={code} onChange={setCode} autoFocus />
            <Button type="submit" loading={pending} loadingText="Checking…" disabled={code.length !== 6} data-testid="guest-confirm">
              Confirm
            </Button>
            <p className="flex flex-wrap gap-x-4 gap-y-2 text-body-sm">
              <button type="button" className="min-h-[24px] font-semibold underline underline-offset-4" onClick={() => setStep("form")}>
                Change the email
              </button>
            </p>
          </form>
        )}
      </DialogContent>
    </Dialog>
  );
}
