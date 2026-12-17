"use client";

import { useCallback, useEffect, useRef, useState } from "react";
import { useOptionalToast } from "@/components/ui";
import type { NotificationSetting } from "@/lib/data/notifications";
import { ChannelPicker, NOTIFICATION_SAVED_TOAST_KEY } from "./channel-picker";

const STATUS_CLEAR_MS = 4000;
const BATCH_RESET_MS = 3500;

/**
 * Email notification preferences list (UX-048): coordinates row-level saves so rapid changes
 * coalesce into a single deduplicated "Saved" toast instead of stacking one banner per category.
 */
export function NotificationPrefsList({ settings }: { settings: NotificationSetting[] }) {
  const toast = useOptionalToast();
  const [activeSaved, setActiveSaved] = useState<{ category: string; message: string } | null>(null);
  const statusTimerRef = useRef<ReturnType<typeof setTimeout> | null>(null);
  const batchTimerRef = useRef<ReturnType<typeof setTimeout> | null>(null);
  const batchCountRef = useRef(0);

  useEffect(() => {
    return () => {
      if (statusTimerRef.current) clearTimeout(statusTimerRef.current);
      if (batchTimerRef.current) clearTimeout(batchTimerRef.current);
    };
  }, []);

  const handleSaveStart = useCallback(() => {
    setActiveSaved(null);
    if (statusTimerRef.current) clearTimeout(statusTimerRef.current);
  }, []);

  const handleSaved = useCallback(
    (category: string, channelLabel: string, categoryLabel: string) => {
      const message = `Saved: ${channelLabel.toLowerCase()} for ${categoryLabel.toLowerCase()}.`;
      setActiveSaved({ category, message });
      if (statusTimerRef.current) clearTimeout(statusTimerRef.current);
      statusTimerRef.current = setTimeout(() => setActiveSaved(null), STATUS_CLEAR_MS);

      batchCountRef.current += 1;
      const count = batchCountRef.current;
      if (batchTimerRef.current) clearTimeout(batchTimerRef.current);
      batchTimerRef.current = setTimeout(() => {
        batchCountRef.current = 0;
      }, BATCH_RESET_MS);

      toast({
        dedupeKey: NOTIFICATION_SAVED_TOAST_KEY,
        title: "Saved",
        description:
          count === 1
            ? `${channelLabel} for ${categoryLabel.toLowerCase()}.`
            : `${count} notification preferences updated.`,
        tone: "success",
        duration: 3000,
      });
    },
    [toast],
  );

  return (
    <div className="divide-y divide-border-muted overflow-hidden rounded-lg border border-border-default bg-bg-surface">
      {settings.map((s) =>
        // Billing notices are transactional (decisions.md 2026-10-05): always emailed at once, not a choice.
        s.category === "billing" ? (
          <div key={s.category} className="flex flex-col gap-1 px-5 py-4" data-testid="pref-billing">
            <p className="text-body font-semibold">{s.label}</p>
            <p className="text-body-sm text-text-secondary">{s.description}</p>
          </div>
        ) : (
          <ChannelPicker
            key={s.category}
            {...s}
            savedMessage={activeSaved?.category === s.category ? activeSaved.message : null}
            onSaveStart={handleSaveStart}
            onSaved={handleSaved}
          />
        ),
      )}
    </div>
  );
}
