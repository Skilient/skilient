"use client";

import Link from "next/link";
import { usePathname } from "next/navigation";
import { useEffect, useState } from "react";
import { subscribe } from "@/lib/realtime/client";

/**
 * Header "Friends" link with the number of unanswered requests (PRD 5.8 live badge): the shell's count
 * (/api/shell/badges), re-read on each navigation, and live from people's `badge {key: friends}` on user:{id}.
 */
export function FriendsNavLink({ userId }: { userId: string }) {
  const pathname = usePathname();
  const [count, setCount] = useState(0);

  useEffect(() => {
    let alive = true;
    fetch("/api/shell/badges", { cache: "no-store" })
      .then((r) => (r.ok ? (r.json() as Promise<{ friends?: number }>) : null))
      .then((d) => {
        if (alive && typeof d?.friends === "number") setCount(d.friends);
      })
      .catch(() => undefined);
    const stop = subscribe(`user:${userId}`, (m) => {
      if (m.event === "badge" && m.payload["key"] === "friends" && typeof m.payload["count"] === "number") setCount(m.payload["count"] as number);
    });
    return () => {
      alive = false;
      stop();
    };
  }, [userId, pathname]);

  return (
    <Link
      href="/friends"
      className="inline-flex items-center gap-1.5 rounded-md px-2 py-1 text-body-sm text-text-secondary hover:bg-bg-subtle hover:text-text-primary"
      data-testid="friends-link"
    >
      Friends
      {count > 0 ? (
        <span className="rounded-full bg-primary px-1.5 text-caption font-semibold text-text-on-primary" data-testid="friends-badge">
          {count > 99 ? "99+" : count}
          <span className="sr-only"> {count === 1 ? "request" : "requests"} waiting</span>
        </span>
      ) : null}
    </Link>
  );
}
