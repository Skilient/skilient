"use client";

import { useEffect, useState } from "react";
import type { DomainDirectory } from "@/lib/auth/email-domain";

const CACHE_MS = 30_000;
let cached: { promise: Promise<DomainDirectory | null>; expiresAt: number } | null = null;

/**
 * Fetches the public university domain list, deduplicates requests, then refreshes every 30 seconds.
 * Detection runs locally, with no request per keystroke (PRD 5.1). Resolves null if it fails;
 * forms then rely on the server's check.
 */
export function fetchDomainDirectory(): Promise<DomainDirectory | null> {
  if (cached && cached.expiresAt > Date.now()) return cached.promise;

  const entry = {
    expiresAt: Date.now() + CACHE_MS,
    promise: fetch("/api/universities/domains", { cache: "no-store" })
      .then((res) => (res.ok ? (res.json() as Promise<DomainDirectory>) : null))
      .catch(() => null),
  };
  cached = entry;
  void entry.promise.then((directory) => {
    if (!directory && cached === entry) cached = null;
  });
  return entry.promise;
}

/** The directory, loaded on mount. Null while loading or if it fails. */
export function useDomainDirectory(): DomainDirectory | null {
  const [directory, setDirectory] = useState<DomainDirectory | null>(null);
  useEffect(() => {
    let alive = true;
    let timer: number | undefined;

    const refresh = () => {
      fetchDomainDirectory().then((d) => {
        if (!alive) return;
        setDirectory(d);
        timer = window.setTimeout(refresh, CACHE_MS);
      });
    };

    refresh();
    return () => {
      alive = false;
      if (timer !== undefined) window.clearTimeout(timer);
    };
  }, []);
  return directory;
}
