"use client";

import { DeviceMobile, DownloadSimple } from "@phosphor-icons/react/dist/ssr";
import { useEffect, useState, useSyncExternalStore } from "react";
import { Button } from "@/components/ui";

interface BeforeInstallPromptEvent extends Event {
  prompt(): Promise<void>;
  userChoice: Promise<{ outcome: "accepted" | "dismissed" }>;
}

const noop = () => () => {};

/**
 * Lightweight PWA install card for /settings (UX-126). Uses the browser's `beforeinstallprompt`
 * when available, detects standalone mode, and otherwise shows concise browser/iOS instructions.
 */
export function InstallAppCard() {
  const [promptEvent, setPromptEvent] = useState<BeforeInstallPromptEvent | null>(null);
  const [installedNow, setInstalledNow] = useState(false);
  const isStandalone = useSyncExternalStore(
    noop,
    () =>
      window.matchMedia?.("(display-mode: standalone)").matches ||
      (window.navigator as { standalone?: boolean }).standalone === true,
    () => false,
  );
  const ios = useSyncExternalStore(
    noop,
    () => /iphone|ipad|ipod/i.test(window.navigator.userAgent),
    () => false,
  );
  const installed = isStandalone || installedNow;

  useEffect(() => {
    if (isStandalone) return;
    const onBeforeInstall = (event: Event) => {
      event.preventDefault();
      setPromptEvent(event as BeforeInstallPromptEvent);
    };
    const onAppInstalled = () => {
      setPromptEvent(null);
      setInstalledNow(true);
    };
    window.addEventListener("beforeinstallprompt", onBeforeInstall);
    window.addEventListener("appinstalled", onAppInstalled);
    return () => {
      window.removeEventListener("beforeinstallprompt", onBeforeInstall);
      window.removeEventListener("appinstalled", onAppInstalled);
    };
  }, [isStandalone]);

  async function onInstall() {
    if (!promptEvent) return;
    await promptEvent.prompt();
    const choice = await promptEvent.userChoice.catch(() => null);
    if (choice?.outcome === "accepted") {
      setInstalledNow(true);
    }
    setPromptEvent(null);
  }

  return (
    <div className="flex items-start gap-4 px-5 py-4" data-testid="install-app-card">
      <DeviceMobile aria-hidden weight="bold" className="mt-0.5 size-6 shrink-0 text-text-muted" />
      <div className="min-w-0 flex-1">
        <p className="text-h4">Install Skilient</p>
        {installed ? (
          <p className="text-body-sm text-text-secondary">Skilient is installed on this device.</p>
        ) : promptEvent ? (
          <div className="mt-1 flex flex-col items-start gap-3">
            <p className="text-body-sm text-text-secondary">Add Skilient to your home screen for faster access and offline support.</p>
            <Button type="button" variant="secondary" size="sm" onClick={() => void onInstall()}>
              <DownloadSimple aria-hidden weight="bold" className="size-4" />
              Add to home screen
            </Button>
          </div>
        ) : (
          <p className="text-body-sm text-text-secondary">
            {ios
              ? "Add Skilient to your home screen: in Safari, tap Share and choose \"Add to Home Screen\"."
              : "Add Skilient to your home screen from your browser menu (\"Install app\" or \"Add to Home Screen\")."}
          </p>
        )}
      </div>
    </div>
  );
}
