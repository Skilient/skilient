"use client";

import { useEffect, useRef, useState, useTransition } from "react";
import { FieldError, useOptionalToast } from "@/components/ui";
import { setNotificationPref } from "@/lib/actions/notifications";
import type { EmailChannel } from "@/lib/data/notifications";
import { cn } from "@/lib/cn";

const OPTIONS: { value: EmailChannel; label: string }[] = [
  { value: "instant_email", label: "Instant email" },
  { value: "digest", label: "Daily digest" },
  { value: "off", label: "Off" },
];

export const NOTIFICATION_SAVED_TOAST_KEY = "notification-settings-saved";

/** Email channel for one category; saves on change. In-app notifications always stay on. */
export function ChannelPicker({
  category,
  label,
  description,
  channel,
  allowInstant,
  savedMessage,
  onSaveStart,
  onSaved,
}: {
  category: string;
  label: string;
  description: string;
  channel: EmailChannel;
  allowInstant: boolean;
  /** Controlled status line from `NotificationPrefsList` so only the last-changed row announces. */
  savedMessage?: string | null;
  onSaveStart?: (category: string) => void;
  onSaved?: (category: string, channelLabel: string, categoryLabel: string) => void;
}) {
  const toast = useOptionalToast();
  const [value, setValue] = useState(channel);
  const [error, setError] = useState<string | null>(null);
  const [localSaved, setLocalSaved] = useState<string | null>(null);
  const [pending, startTransition] = useTransition();
  const clearTimerRef = useRef<ReturnType<typeof setTimeout> | null>(null);
  const options = OPTIONS.filter((o) => allowInstant || o.value !== "instant_email");
  const controlled = onSaved !== undefined;
  const statusText = controlled ? (savedMessage ?? "") : (localSaved ?? "");

  useEffect(() => {
    return () => {
      if (clearTimerRef.current) clearTimeout(clearTimerRef.current);
    };
  }, []);

  return (
    <fieldset
      className={cn("flex flex-col gap-3 px-5 py-4 transition-opacity", pending && "opacity-75")}
      data-testid={`pref-${category}`}
      aria-busy={pending || undefined}
    >
      <legend className="sr-only">{label}</legend>
      <div aria-hidden>
        <p className="text-h4">{label}</p>
        <p className="text-body-sm text-text-secondary">{description}</p>
      </div>
      <div className="flex flex-wrap gap-2">
        {options.map((o) => (
          <label
            key={o.value}
            className={cn(
              "inline-flex min-h-10 cursor-pointer items-center gap-2 rounded-md border px-3 py-1.5 text-body-sm font-semibold",
              "has-[:focus-visible]:outline-2 has-[:focus-visible]:outline-offset-2 has-[:focus-visible]:outline-focus-ring",
              value === o.value ? "border-primary bg-primary-subtle text-text-primary" : "border-border-default text-text-secondary hover:border-border-strong",
            )}
          >
            <input
              type="radio"
              name={`channel-${category}`}
              value={o.value}
              checked={value === o.value}
              className="sr-only"
              onChange={() => {
                const previous = value;
                setValue(o.value);
                if (controlled) {
                  onSaveStart?.(category);
                } else {
                  setLocalSaved(null);
                  if (clearTimerRef.current) clearTimeout(clearTimerRef.current);
                }
                startTransition(async () => {
                  setError(null);
                  const result = await setNotificationPref(category, o.value);
                  if (result.ok) {
                    if (controlled) {
                      onSaved(category, o.label, label);
                    } else {
                      const msg = `Saved: ${o.label.toLowerCase()} for ${label.toLowerCase()}.`;
                      setLocalSaved(msg);
                      toast({
                        dedupeKey: NOTIFICATION_SAVED_TOAST_KEY,
                        title: "Saved",
                        description: `${o.label} for ${label.toLowerCase()}.`,
                        tone: "success",
                        duration: 3000,
                      });
                      clearTimerRef.current = setTimeout(() => setLocalSaved(null), 4000);
                    }
                  } else {
                    setValue(previous);
                    setError(result.message);
                  }
                });
              }}
            />
            {o.label}
          </label>
        ))}
      </div>
      <p role="status" className="sr-only">
        {statusText}
      </p>
      {error ? <FieldError>{error}</FieldError> : null}
    </fieldset>
  );
}
