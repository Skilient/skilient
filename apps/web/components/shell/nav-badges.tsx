"use client";

import { useEffect, useSyncExternalStore } from "react";
import { usePathname } from "next/navigation";
import { NO_BADGES, type NavBadges } from "@/lib/nav";
import { subscribe as listen } from "@/lib/realtime/client";

/**
 * The counts on every nav item (PRD 5.25). They live in a tiny external store, not in a
 * React context provider: a provider that wraps the page and re-renders when a count arrives
 * made React re-hydrate the still-streaming page content and leave a hidden second copy of it
 * in the DOM. `NavBadgesSync` (renders nothing, sits beside the page, not around it) fills the
 * store; the nav items read it with `useNavBadges()`.
 */
let current: NavBadges = NO_BADGES;
const listeners = new Set<() => void>();

function publish(next: NavBadges) {
  current = next;
  for (const l of listeners) l();
}
function subscribe(l: () => void) {
  listeners.add(l);
  return () => void listeners.delete(l);
}

export function useNavBadges(): NavBadges {
  return useSyncExternalStore(subscribe, () => current, () => NO_BADGES);
}

/** Update a single badge immediately from a page or action that holds the authoritative count. */
export function setNavBadge(key: keyof NavBadges, count: number) {
  const next = Math.max(0, count);
  if (current[key] !== next) publish({ ...current, [key]: next });
}

export function decrementNavBadge(key: keyof NavBadges) {
  if (current[key] > 0) publish({ ...current, [key]: current[key] - 1 });
}

/** Keeps the nav badge aligned with a server-rendered page's authoritative count (UX-003). */
export function SyncNavBadge({ badge, count }: { badge: keyof NavBadges; count: number }) {
  useEffect(() => {
    setNavBadge(badge, count);
  }, [badge, count]);
  return null;
}

/** One shell read (/api/shell/badges), refreshed on each navigation and on focus, and live over the realtime socket. */
export function NavBadgesSync({ userId }: { userId: string }) {
  const pathname = usePathname();

  useEffect(() => {
    let alive = true;
    const refresh = () =>
      fetch("/api/shell/badges", { cache: "no-store" })
        .then((r) => (r.ok ? (r.json() as Promise<Partial<NavBadges>>) : null))
        .then((data) => {
          if (alive && data) publish({ ...NO_BADGES, ...data });
        })
        .catch(() => undefined);
    void refresh();
    // Each owner publishes `badge {key, count}` on user:{id} when a count changes (people, messaging, notify).
    const stop = listen(`user:${userId}`, (m) => {
      if (m.event === "badge" && typeof m.payload["key"] === "string" && typeof m.payload["count"] === "number") {
        const key = m.payload["key"] as keyof NavBadges;
        if (key in current) publish({ ...current, [key]: m.payload["count"] as number });
      } else if (m.event === "notification") void refresh();
    });
    const onFocus = () => void refresh();
    window.addEventListener("focus", onFocus);
    return () => {
      alive = false;
      window.removeEventListener("focus", onFocus);
      stop();
    };
  }, [userId, pathname]);

  // Another account signing in must not inherit the previous counts.
  useEffect(() => () => publish(NO_BADGES), [userId]);
  return null;
}
