"use client";

import { useRouter } from "next/navigation";
import { useEffect } from "react";

/**
 * Keeps a fair page current while the tab is visible (15-second refresh; realtime carries only
 * user, thread, feed and event topics on the Azure backend, prd.md "Realtime").
 */
export function FairLive({ channel }: { channel: string }) {
  const router = useRouter();
  useEffect(() => {
    void channel;
    const refresh = () => {
      if (document.visibilityState === "visible") router.refresh();
    };
    const t = setInterval(refresh, 15_000);
    document.addEventListener("visibilitychange", refresh);
    return () => {
      clearInterval(t);
      document.removeEventListener("visibilitychange", refresh);
    };
  }, [channel, router]);
  return null;
}
