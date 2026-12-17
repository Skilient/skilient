"use client";

import { useState, useSyncExternalStore } from "react";
import { Button } from "@/components/ui";

const DISMISS_KEY = "skilient:ios-a2hs-dismissed";

const noop = () => () => {};
function getIsIosBrowserSnapshot(): boolean {
  if (typeof navigator === "undefined" || typeof window === "undefined") return false;
  const ua = navigator.userAgent;
  const isIos = /iPhone|iPad|iPod/i.test(ua);
  const standalone = window.matchMedia?.("(display-mode: standalone)")?.matches || (navigator as unknown as { standalone?: boolean }).standalone === true;
  if (!isIos || standalone) return false;
  try {
    return !window.localStorage.getItem(DISMISS_KEY);
  } catch {
    return true;
  }
}

/**
 * Clear "Add to Home Screen" moment on iPhone Safari after the first chat (December 2026 rework, part 5; Ahmed Q36),
 * because iOS 16.4+ only delivers Web Push to sites installed to the Home Screen.
 */
export function IosInstallPrompt() {
  const eligible = useSyncExternalStore(noop, getIsIosBrowserSnapshot, () => false);
  const [dismissed, setDismissed] = useState(false);

  if (!eligible || dismissed) return null;

  return (
    <div className="neu-well flex flex-wrap items-center justify-between gap-3 p-3 text-body-sm" data-testid="ios-install-prompt">
      <p className="min-w-0 flex-1">
        <strong>Get chat notifications on iPhone:</strong> tap Safari&apos;s Share button and choose <strong>Add to Home Screen</strong>.
      </p>
      <Button
        type="button"
        variant="ghost"
        size="sm"
        onClick={() => {
          setDismissed(true);
          try {
            window.localStorage.setItem(DISMISS_KEY, "1");
          } catch {
            /* ignore storage quota errors */
          }
        }}
      >
        Dismiss
      </Button>
    </div>
  );
}
