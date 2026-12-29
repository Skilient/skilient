"use client";

import { useEffect, useRef, useSyncExternalStore } from "react";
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

/**
 * When each count last came from its owner: live, or from this page's own read or action. /api/shell/badges reads
 * people's copy, which trails the owner by a moment, so for a few seconds after that the owner's number stands.
 * Without this, opening a notification cleared the dot and the next navigation brought it back.
 */
const COPY_LAG_MS = 5_000;
const ownedAt = new Map<keyof NavBadges, number>();

function publishOwned(key: keyof NavBadges, count: number) {
  ownedAt.set(key, Date.now());
  if (current[key] !== count) publish({ ...current, [key]: count });
}

/**
 * The shell's counts, asked for at `askedAt`; a count its owner gave since (or just before) is kept. Returns whether one
 * was kept against a different number: the copy was behind, or the page missed a change, so ask again after the lag.
 */
export function applyShellBadges(data: Partial<NavBadges>, askedAt: number): boolean {
  const next = { ...NO_BADGES, ...data };
  let unsettled = false;
  for (const [key, at] of ownedAt) {
    if (at <= askedAt - COPY_LAG_MS || next[key] === current[key]) continue;
    next[key] = current[key];
    unsettled = true;
  }
  publish(next);
  return unsettled;
}

export function useNavBadges(): NavBadges {
  return useSyncExternalStore(subscribe, () => current, () => NO_BADGES);
}

/** Update a single badge immediately from a page or action that holds the authoritative count. */
export function setNavBadge(key: keyof NavBadges, count: number) {
  publishOwned(key, Math.max(0, count));
}

export function decrementNavBadge(key: keyof NavBadges) {
  if (current[key] > 0) publishOwned(key, current[key] - 1);
}

/** How long after the socket subscribes to read again: long enough for people's copy to have what landed before it. */
const CATCH_UP_MS = 1_000;

/**
 * One shell read (/api/shell/badges), refreshed on each navigation and on focus, and live over the realtime socket. The
 * socket is per account, not per page: subscribing again on every navigation lost the counts sent in between. What lands
 * after the first read but before the socket is listening is caught by one more read once it is.
 */
export function NavBadgesSync({ userId }: { userId: string }) {
  const pathname = usePathname();
  const read = useRef<() => void>(() => undefined);

  useEffect(() => {
    let alive = true;
    let asked = 0;
    let applied = 0;
    const timers = new Map<"catchUp" | "settle", ReturnType<typeof setTimeout>>();
    const later = (name: "catchUp" | "settle", ms: number) => {
      clearTimeout(timers.get(name));
      timers.set(name, setTimeout(refresh, ms));
    };
    function refresh() {
      const askedAt = Date.now();
      const turn = ++asked;
      fetch("/api/shell/badges", { cache: "no-store" })
        .then((r) => (r.ok ? (r.json() as Promise<Partial<NavBadges>>) : null))
        .then((data) => {
          // An answer overtaken by a newer one is old news.
          if (!alive || !data || turn < applied) return;
          applied = turn;
          if (applyShellBadges(data, askedAt)) later("settle", COPY_LAG_MS);
        })
        .catch(() => undefined);
    }
    read.current = refresh;
    // Each owner publishes `badge {key, count}` on user:{id} when a count changes (people, messaging, notify, work).
    const stop = listen(`user:${userId}`, (m) => {
      if (m.event === "badge" && typeof m.payload["key"] === "string" && typeof m.payload["count"] === "number") {
        const key = m.payload["key"] as keyof NavBadges;
        if (key in current) publishOwned(key, m.payload["count"] as number);
      } else if (m.event === "notification") refresh();
      else if (m.event === "subscribed") later("catchUp", CATCH_UP_MS);
    });
    window.addEventListener("focus", refresh);
    return () => {
      alive = false;
      read.current = () => undefined;
      for (const t of timers.values()) clearTimeout(t);
      window.removeEventListener("focus", refresh);
      stop();
      // Another account signing in must not inherit the previous counts.
      ownedAt.clear();
      publish(NO_BADGES);
    };
  }, [userId]);

  useEffect(() => read.current(), [userId, pathname]);
  return null;
}
