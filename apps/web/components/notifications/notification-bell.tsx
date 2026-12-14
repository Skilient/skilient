"use client";

import { Bell } from "@phosphor-icons/react";
import Link from "next/link";
import { usePathname } from "next/navigation";
import { useEffect, useState } from "react";
import { subscribe } from "@/lib/realtime/client";

/**
 * Header bell with the unread count (PRD 5.11): the shell's count (/api/shell/badges, notify's unread count),
 * re-read on each navigation, and live from notify's `badge {key: notifications}` on user:{id}.
 */
export function NotificationBell({ userId }: { userId: string }) {
  const pathname = usePathname();
  const [count, setCount] = useState(0);

  useEffect(() => {
    let alive = true;
    fetch("/api/shell/badges", { cache: "no-store" })
      .then((r) => (r.ok ? (r.json() as Promise<{ notifications?: number }>) : null))
      .then((d) => {
        if (alive && typeof d?.notifications === "number") setCount(d.notifications);
      })
      .catch(() => undefined);
    const stop = subscribe(`user:${userId}`, (m) => {
      if (m.event === "badge" && m.payload["key"] === "notifications" && typeof m.payload["count"] === "number") setCount(m.payload["count"] as number);
    });
    return () => {
      alive = false;
      stop();
    };
  }, [userId, pathname]);

  const label = count > 0 ? `Notifications, ${count} unread` : "Notifications";
  return (
    <Link
      href="/notifications"
      aria-label={label}
      title="Notifications"
      className="relative inline-flex size-9 items-center justify-center rounded-md text-text-secondary hover:bg-bg-subtle hover:text-text-primary"
      data-testid="notification-bell"
    >
      <Bell aria-hidden weight="bold" className="size-5" />
      {count > 0 ? (
        <span
          aria-hidden
          className="absolute -top-0.5 -right-0.5 min-w-4 rounded-full bg-primary px-1 text-center text-[0.7333rem] leading-4 font-semibold text-text-on-primary"
          data-testid="notification-count"
        >
          {count > 99 ? "99+" : count}
        </span>
      ) : null}
    </Link>
  );
}
