"use client";

import { useState, useTransition } from "react";
import { FieldError, Switch, useOptionalToast } from "@/components/ui";
import { setChatPrefs } from "@/lib/actions/chat";
import type { DmPolicy } from "@/lib/data/chat";
import { setPresenceOptOut } from "@/lib/realtime/client";

const DM_OPTIONS: { value: DmPolicy; label: string; hint: string }[] = [
  { value: "everyone", label: "Everyone on Skilient", hint: "Any student on Skilient can send you a message request." },
  { value: "university", label: "My university (default)", hint: "Students at your university can send a message request. Friends and shared ventures/events/societies can always message you." },
  { value: "friends", label: "Friends only", hint: "Only friends and people in a shared venture, event or society can message you." },
];

export function ChatSettingsForm({
  initialDmPolicy,
  initialShowActive,
}: {
  initialDmPolicy: DmPolicy;
  initialShowActive: boolean;
}) {
  const toast = useOptionalToast();
  const [dmPolicy, setDmPolicy] = useState<DmPolicy>(initialDmPolicy);
  const [showActive, setShowActive] = useState(initialShowActive);
  const [error, setError] = useState<string | null>(null);
  const [pending, startTransition] = useTransition();

  const updatePolicy = (next: DmPolicy) => {
    const prev = dmPolicy;
    setDmPolicy(next);
    setError(null);
    startTransition(async () => {
      const res = await setChatPrefs({ dmPolicy: next });
      if (res.ok) {
        toast({ title: "Message request setting saved.", tone: "success" });
      } else {
        setDmPolicy(prev);
        setError(res.message);
      }
    });
  };

  const updateShowActive = (next: boolean) => {
    const prev = showActive;
    setShowActive(next);
    setError(null);
    setPresenceOptOut(!next);
    startTransition(async () => {
      const res = await setChatPrefs({ showActive: next });
      if (res.ok) {
        toast({ title: next ? "Activity status visible." : "Activity status hidden.", tone: "info" });
      } else {
        setShowActive(prev);
        setPresenceOptOut(!prev);
        setError(res.message);
      }
    });
  };

  return (
    <div className="flex flex-col gap-5" data-testid="chat-settings-form">
      <fieldset className="flex flex-col gap-3 rounded-lg border border-border-default bg-bg-surface p-4">
        <legend className="px-1 text-body font-semibold">Who can message me</legend>
        <p className="text-body-sm text-text-secondary">
          People outside your friends land in Message requests: they can send one text message, no images, and can&apos;t see if you read it until you accept.
        </p>
        <div className="flex flex-col gap-2">
          {DM_OPTIONS.map((o) => (
            <label
              key={o.value}
              className="flex cursor-pointer items-start gap-3 rounded-md border border-border-muted p-3 hover:bg-bg-subtle"
            >
              <input
                type="radio"
                name="dm_policy"
                value={o.value}
                checked={dmPolicy === o.value}
                disabled={pending}
                onChange={() => updatePolicy(o.value)}
                className="mt-1 size-4"
              />
              <span className="flex flex-col">
                <span className="text-body-sm font-semibold">{o.label}</span>
                <span className="text-caption text-text-secondary">{o.hint}</span>
              </span>
            </label>
          ))}
        </div>
      </fieldset>

      <div className="rounded-lg border border-border-default bg-bg-surface p-4">
        <div className="flex items-center justify-between gap-4">
          <div className="flex flex-col gap-0.5">
            <span className="text-body font-semibold">Show when I&apos;m active</span>
            <span className="text-body-sm text-text-secondary">
              Lets people in your chats see when you&apos;re online or recently active. Turn off to stay invisible.
            </span>
          </div>
          <Switch checked={showActive} disabled={pending} onCheckedChange={updateShowActive} aria-label="Show when I'm active" />
        </div>
      </div>

      {error ? <FieldError>{error}</FieldError> : null}
    </div>
  );
}
