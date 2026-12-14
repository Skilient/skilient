"use client";

import { useRouter } from "next/navigation";
import { useEffect, useId, useRef, useState, useTransition } from "react";
import { Button, FieldError, Switch, useOptionalToast } from "@/components/ui";
import { deletePushSubscription, getPushKey, savePushSubscription, setPushPref } from "@/lib/actions/community";
import { currentSubscription, pushSupported, subscribeThisDevice } from "@/lib/pwa/client";
import { NOTIFICATION_SAVED_TOAST_KEY } from "./channel-picker";

export type PushDeviceState = "unknown" | "on" | "off" | "unsupported" | "insecure" | "blocked";

/** Maps a browser push subscribe error into a plain cause + next step (UX-036). */
export function describeSubscribeError(err: unknown): { state?: PushDeviceState; message: string } {
  const name = err instanceof Error ? err.name : "";
  const detail = err instanceof Error && err.message ? err.message.trim() : "";
  if (name === "NotAllowedError") {
    return {
      state: "blocked",
      message: "Notifications are blocked for Skilient in your browser. Allow them in your browser's site settings, then reload this page and try again.",
    };
  }
  if (name === "SecurityError") {
    return {
      state: "insecure",
      message: "Browser notifications require a secure HTTPS connection (or localhost). Open Skilient over HTTPS and reload the page.",
    };
  }
  if (name === "InvalidAccessError" || name === "InvalidCharacterError") {
    return {
      message: "This server's push notification key isn't valid. Use email notifications below while this is fixed.",
    };
  }
  if (name === "AbortError") {
    return {
      message: "Your browser's push service couldn't be reached. Check that push messaging isn't disabled in your browser settings (or try another browser), then try again.",
    };
  }
  if (name === "InvalidStateError") {
    return {
      message: "This browser had a stale notification subscription. Reload the page and click Turn on for this device again.",
    };
  }
  return {
    message: `Couldn't turn on notifications on this device${detail ? ` (${detail})` : ""}. Reload the page and try again, or use email notifications below.`,
  };
}

/**
 * Phone and browser notifications (PRD 5.34), next to instant email and digest: turn push on or off
 * for this device, and choose which kinds are pushed (chat messages, event reminders and changes,
 * Record entries, induction results, swap requests and reminders).
 */
export function PushSettings({ devices, categories }: { devices: number; categories: { category: string; label: string; push: boolean }[] }) {
  const router = useRouter();
  const id = useId();
  const toast = useOptionalToast();
  const [device, setDevice] = useState<PushDeviceState>("unknown");
  const [prefs, setPrefs] = useState(categories);
  const [error, setError] = useState<string | null>(null);
  const [pending, startTransition] = useTransition();
  const batchTimerRef = useRef<ReturnType<typeof setTimeout> | null>(null);
  const batchCountRef = useRef(0);

  useEffect(() => {
    return () => {
      if (batchTimerRef.current) clearTimeout(batchTimerRef.current);
    };
  }, []);

  useEffect(() => {
    void (async () => {
      if (typeof window !== "undefined" && window.isSecureContext === false) return setDevice("insecure");
      if (!pushSupported()) return setDevice("unsupported");
      if (Notification.permission === "denied") return setDevice("blocked");
      try {
        setDevice((await currentSubscription()) ? "on" : "off");
      } catch {
        setDevice("off");
      }
    })();
  }, []);

  const turnOn = () =>
    startTransition(async () => {
      setError(null);
      if (typeof window !== "undefined" && window.isSecureContext === false) {
        setDevice("insecure");
        return;
      }
      if (!pushSupported()) {
        setDevice("unsupported");
        return;
      }
      if (Notification.permission === "denied") {
        setDevice("blocked");
        return;
      }
      const key = await getPushKey();
      if (!key.ok) {
        if (key.code === "not_configured") {
          setError("Phone notifications aren't enabled on this server yet (missing push key). Use email notifications below for now, or try again later.");
        } else if (key.code === "no_session") {
          setError("Your session expired. Sign in again, then come back to turn on notifications for this device.");
        } else {
          setError(`Couldn't load push settings (${key.message}). Check your connection and try again, or use email notifications below.`);
        }
        return;
      }
      let sub: Awaited<ReturnType<typeof subscribeThisDevice>>;
      try {
        sub = await subscribeThisDevice(key.data);
      } catch (err) {
        const diagnosed = describeSubscribeError(err);
        if (diagnosed.state) setDevice(diagnosed.state);
        setError(diagnosed.message);
        return;
      }
      if (sub === "denied") {
        setDevice("blocked");
        return;
      }
      if (sub === "unsupported") {
        setDevice("unsupported");
        return;
      }
      const r = await savePushSubscription({ ...sub, userAgent: navigator.userAgent.slice(0, 200) });
      if (r.ok) {
        setDevice("on");
        router.refresh();
      } else {
        setError(
          r.code === "limit"
            ? `${r.message} Turn off notifications on an older device first, then try again.`
            : `Couldn't save this device (${r.message}). Try again in a moment, or use email notifications below.`,
        );
      }
    });

  const turnOff = () =>
    startTransition(async () => {
      setError(null);
      const sub = await currentSubscription();
      const r = await deletePushSubscription({ endpoint: sub?.endpoint ?? null });
      if (!r.ok) return setError(r.message);
      await sub?.unsubscribe().catch(() => undefined);
      setDevice("off");
      router.refresh();
    });

  return (
    <section aria-labelledby={`${id}-h`} className="flex flex-col gap-3 rounded-lg border border-border-default bg-bg-surface p-5" data-testid="push-settings">
      <div>
        <h2 id={`${id}-h`} className="text-h3">
          Phone notifications
        </h2>
        <p className="text-body-sm text-text-secondary">
          Pushes to this phone or browser, for things that can&apos;t wait.{" "}
          {devices ? `${devices} ${devices === 1 ? "device gets" : "devices get"} them now.` : "No device gets them yet."}
        </p>
      </div>
      <div className="flex flex-wrap items-center gap-3" data-testid="push-device" data-state={device}>
        {device === "on" ? (
          <>
            <p className="text-body-sm">On for this device.</p>
            <Button size="sm" variant="secondary" onClick={turnOff} loading={pending}>
              Turn off on this device
            </Button>
          </>
        ) : device === "off" ? (
          <Button size="sm" onClick={turnOn} loading={pending} loadingText="Turning on…">
            Turn on for this device
          </Button>
        ) : device === "blocked" ? (
          <p className="text-body-sm text-text-secondary">
            Notifications are blocked for Skilient in your browser. Allow them in your browser&apos;s site settings, then reload this page and try again.
          </p>
        ) : device === "insecure" ? (
          <p className="text-body-sm text-text-secondary">
            Browser notifications require a secure HTTPS connection (or localhost). Open Skilient over HTTPS to turn them on, or use email notifications below.
          </p>
        ) : device === "unsupported" ? (
          <p className="text-body-sm text-text-secondary">
            This browser doesn&apos;t support push notifications. On iPhone or iPad, tap Share &rarr; Add to Home Screen first and open Skilient from there, or use email notifications below.
          </p>
        ) : (
          <p role="status" className="text-body-sm text-text-secondary">
            Checking this device…
          </p>
        )}
      </div>
      <ul className="divide-y divide-border-muted">
        {prefs.map((c) => {
          const sid = `${id}-${c.category}`;
          return (
            <li key={c.category} className="flex items-center justify-between gap-4 py-3">
              <label htmlFor={sid} className="text-body">
                {c.label}
              </label>
              <Switch
                id={sid}
                checked={c.push}
                disabled={pending}
                data-testid={`push-pref-${c.category}`}
                onCheckedChange={(on) =>
                  startTransition(async () => {
                    setError(null);
                    const r = await setPushPref({ category: c.category, on });
                    if (r.ok) {
                      setPrefs((list) => list.map((x) => (x.category === c.category ? { ...x, push: on } : x)));
                      batchCountRef.current += 1;
                      const count = batchCountRef.current;
                      if (batchTimerRef.current) clearTimeout(batchTimerRef.current);
                      batchTimerRef.current = setTimeout(() => {
                        batchCountRef.current = 0;
                      }, 3500);
                      toast({
                        dedupeKey: NOTIFICATION_SAVED_TOAST_KEY,
                        title: "Saved",
                        description:
                          count === 1
                            ? `Phone notifications ${on ? "on" : "off"} for ${c.label.toLowerCase()}.`
                            : `${count} phone notification preferences updated.`,
                        tone: "success",
                        duration: 3000,
                      });
                    } else setError(r.message);
                  })
                }
              />
            </li>
          );
        })}
      </ul>
      {error ? <FieldError>{error}</FieldError> : null}
    </section>
  );
}
