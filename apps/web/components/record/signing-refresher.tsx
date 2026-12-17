"use client";

import { useRouter } from "next/navigation";
import { useEffect, useRef, useState } from "react";
import { Button } from "@/components/ui";

const DEFAULT_INTERVAL_MS = 8_000;
const DEFAULT_MAX_TICKS = 30;

function ActiveSigningRefresher({ intervalMs, maxTicks }: { intervalMs: number; maxTicks: number }) {
  const router = useRouter();
  const routerRef = useRef(router);
  const [timedOut, setTimedOut] = useState(false);
  const [cycle, setCycle] = useState(0);

  useEffect(() => {
    routerRef.current = router;
  }, [router]);

  useEffect(() => {
    if (timedOut) return;
    let ticks = 0;
    const poll = () => {
      if (typeof document !== "undefined" && document.visibilityState === "hidden") return;
      ticks += 1;
      routerRef.current.refresh();
      if (ticks >= maxTicks) {
        clearInterval(timer);
        setTimedOut(true);
      }
    };
    const timer = setInterval(poll, intervalMs);
    const onVisible = () => {
      if (document.visibilityState === "visible" && ticks < maxTicks) {
        routerRef.current.refresh();
      }
    };
    document.addEventListener("visibilitychange", onVisible);
    return () => {
      clearInterval(timer);
      document.removeEventListener("visibilitychange", onVisible);
    };
  }, [timedOut, intervalMs, maxTicks, cycle]);

  if (!timedOut) return null;

  return (
    <div role="status" className="neu-well-s flex flex-wrap items-center justify-between gap-2 px-4 py-2 text-body-sm text-text-secondary" data-testid="signing-refresh-fallback">
      <span>Still sealing your entry — it can take a moment longer during busy times.</span>
      <Button
        type="button"
        size="sm"
        variant="secondary"
        onClick={() => {
          setTimedOut(false);
          setCycle((c) => c + 1);
          routerRef.current.refresh();
        }}
      >
        Check again
      </Button>
    </div>
  );
}

/**
 * Gently refreshes /me/record while any entry is pending signature (UX-027), pausing in hidden
 * tabs and stopping automatically once every entry is sealed (or after maxTicks).
 */
export function SigningRefresher({
  active,
  intervalMs = DEFAULT_INTERVAL_MS,
  maxTicks = DEFAULT_MAX_TICKS,
}: {
  active: boolean;
  intervalMs?: number;
  maxTicks?: number;
}) {
  if (!active) return null;
  return <ActiveSigningRefresher intervalMs={intervalMs} maxTicks={maxTicks} />;
}
