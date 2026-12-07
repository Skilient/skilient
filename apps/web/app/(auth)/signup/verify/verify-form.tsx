"use client";

import { useEffect, useState, useTransition, type FormEvent } from "react";
import { CodeInput } from "@/components/auth/code-input";
import { FormAlert } from "@/components/auth/form-alert";
import { Button } from "@/components/ui";
import { resendVerificationCode, verifyEmailCode } from "@/lib/actions/auth";
import type { ActionError } from "@/lib/actions/result";
import { hardNavigate, onAuthMessage } from "@/lib/auth/channel";

const RESEND_COOLDOWN = 60;
const MAX_CODE_ATTEMPTS = 5;
const COOLDOWN_KEY_PREFIX = "skilient:verify-cooldown:";
const CONFIRMED_EMAIL_KEY = "skilient:signin-email";

type VerifyStatusResponse =
  | { status: "signed_in"; next?: string }
  | { status: "confirmed_elsewhere" }
  | { status: "pending" }
  | { status: "none" };

function readRemainingCooldown(email: string, resetNow: boolean): number {
  const key = `${COOLDOWN_KEY_PREFIX}${email.toLowerCase()}`;
  try {
    if (!resetNow) {
      const stored = Number(window.sessionStorage.getItem(key) ?? "0");
      if (Number.isFinite(stored) && stored > 0) {
        return Math.max(0, Math.ceil((stored - Date.now()) / 1000));
      }
    }
    const deadline = Date.now() + RESEND_COOLDOWN * 1000;
    window.sessionStorage.setItem(key, String(deadline));
    return RESEND_COOLDOWN;
  } catch {
    return RESEND_COOLDOWN;
  }
}

function writeCooldownDeadline(email: string): void {
  try {
    window.sessionStorage.setItem(`${COOLDOWN_KEY_PREFIX}${email.toLowerCase()}`, String(Date.now() + RESEND_COOLDOWN * 1000));
  } catch {
    // ignore storage errors
  }
}

/**
 * "Check your inbox" (PRD 5.2, UX-090): the code works here; the link works in any tab or device.
 * Checks on load, window focus, visibilitychange, BroadcastChannel and a light poll so confirming
 * in another tab or on another device advances automatically without restarting the resend timer.
 */
function useAdvanceWhenConfirmed(email: string) {
  useEffect(() => {
    let done = false;
    const go = (to: string) => {
      if (done) return;
      done = true;
      hardNavigate(to);
    };
    const check = async () => {
      const res = await fetch("/api/auth/verify-status", { cache: "no-store" }).catch(() => null);
      if (!res?.ok) return;
      const data = (await res.json().catch(() => null)) as VerifyStatusResponse | null;
      if (!data) return;
      if (data.status === "signed_in") {
        go(data.next || "/feed");
      } else if (data.status === "confirmed_elsewhere") {
        try {
          window.sessionStorage.setItem(CONFIRMED_EMAIL_KEY, email);
        } catch {
          // ignore storage errors
        }
        go("/signin?confirmed=1");
      }
    };
    void check();
    const stopChannel = onAuthMessage((m) => {
      if (m === "confirmed") void check();
    });
    const onFocus = () => void check();
    const onVisibility = () => {
      if (document.visibilityState === "visible") void check();
    };
    window.addEventListener("focus", onFocus);
    document.addEventListener("visibilitychange", onVisibility);
    const timer = window.setInterval(() => void check(), 4000);
    return () => {
      stopChannel();
      window.removeEventListener("focus", onFocus);
      document.removeEventListener("visibilitychange", onVisibility);
      window.clearInterval(timer);
    };
  }, [email]);
}

function wrongCodeMessage(attempt: number): string {
  const remaining = Math.max(0, MAX_CODE_ATTEMPTS - attempt);
  if (remaining > 1) {
    return `That code isn't right (attempt ${attempt} of ${MAX_CODE_ATTEMPTS}). ${remaining} attempts remaining.`;
  }
  if (remaining === 1) {
    return `That code isn't right (attempt ${attempt} of ${MAX_CODE_ATTEMPTS}). 1 attempt remaining before a 15-minute wait.`;
  }
  return `That code isn't right (attempt ${attempt} of ${MAX_CODE_ATTEMPTS}). No attempts remaining — send a new code or wait 15 minutes.`;
}

export function VerifyForm({
  email,
  initialNotice = null,
  resetCooldownOnMount = false,
}: {
  email: string;
  initialNotice?: string | null;
  resetCooldownOnMount?: boolean;
}) {
  useAdvanceWhenConfirmed(email);
  const [code, setCode] = useState("");
  const [error, setError] = useState<ActionError | null>(null);
  const [wrongAttempts, setWrongAttempts] = useState(0);
  const [announcementSeq, setAnnouncementSeq] = useState(0);
  const [notice, setNotice] = useState<string | null>(initialNotice);
  const [cooldown, setCooldown] = useState(RESEND_COOLDOWN);
  const [pending, startTransition] = useTransition();
  const [resending, startResend] = useTransition();

  useEffect(() => {
    const frame = requestAnimationFrame(() => {
      setCooldown(readRemainingCooldown(email, resetCooldownOnMount));
    });
    return () => cancelAnimationFrame(frame);
  }, [email, resetCooldownOnMount]);

  useEffect(() => {
    if (cooldown <= 0) return;
    const t = window.setTimeout(() => setCooldown((c) => Math.max(0, c - 1)), 1000);
    return () => window.clearTimeout(t);
  }, [cooldown]);

  function onSubmit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    const form = new FormData(event.currentTarget);
    setNotice(null);
    startTransition(async () => {
      const result = await verifyEmailCode(form);
      if (result && !result.ok) {
        setAnnouncementSeq((s) => s + 1);
        if (result.code === "invalid_code") {
          const nextAttempt = wrongAttempts + 1;
          setWrongAttempts(nextAttempt);
          setError({ ...result, message: wrongCodeMessage(nextAttempt) });
        } else if (result.code === "too_many_attempts") {
          setWrongAttempts(MAX_CODE_ATTEMPTS);
          setError({ ...result, message: "Too many wrong codes. Send a new code or wait 15 minutes before trying again." });
        } else {
          setError(result);
        }
      }
    });
  }

  function onResend() {
    setError(null);
    setNotice(null);
    startResend(async () => {
      const result = await resendVerificationCode();
      if (result.ok) {
        setNotice("We sent a new code. Older codes stop working.");
        setCode("");
        setWrongAttempts(0);
        writeCooldownDeadline(email);
        setCooldown(RESEND_COOLDOWN);
      } else {
        setAnnouncementSeq((s) => s + 1);
        setError(result);
      }
    });
  }

  return (
    <form method="post" onSubmit={onSubmit} noValidate className="flex flex-col gap-5">
      <div role="alert" aria-live="assertive" aria-atomic="true">
        {error && !error.fields ? (
          <FormAlert key={announcementSeq} requestId={error.requestId}>
            {error.message}
          </FormAlert>
        ) : null}
      </div>
      {notice ? <FormAlert tone="success">{notice}</FormAlert> : null}
      <CodeInput id="code" label="6-digit code" value={code} onChange={setCode} error={error?.fields?.code} autoFocus />
      <Button type="submit" size="lg" loading={pending} disabled={code.length !== 6 || resending}>
        Confirm email
      </Button>
      <div className="flex flex-wrap items-center justify-between gap-2 text-body-sm text-text-secondary">
        <span>Didn&apos;t get it? Check spam, then:</span>
        <Button type="button" variant="ghost" size="sm" onClick={onResend} loading={resending} disabled={cooldown > 0 || pending}>
          {cooldown > 0 ? `Send a new code in ${cooldown}s` : "Send a new code"}
        </Button>
      </div>
    </form>
  );
}
