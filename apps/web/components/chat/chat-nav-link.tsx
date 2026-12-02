"use client";

import Link from "next/link";
import { usePathname } from "next/navigation";
import { useEffect, useState } from "react";
import { subscribe } from "@/lib/realtime/client";

/** Header "Chat" link with the unread count: the shell's count, live from messaging's `badge {key: chat}` on user:{id} (PRD 5.9). */
export function ChatNavLink({ userId }: { userId: string }) {
  const pathname = usePathname();
  const [count, setCount] = useState(0);
  useEffect(() => {
    let alive = true;
    const refresh = () =>
      fetch("/api/shell/badges", { cache: "no-store" })
        .then((r) => (r.ok ? (r.json() as Promise<{ chat?: number }>) : null))
        .then((d) => {
          if (alive && typeof d?.chat === "number") setCount(d.chat);
        })
        .catch(() => undefined);
    void refresh();
    const stop = subscribe(`user:${userId}`, (m) => {
      if (m.event === "badge" && m.payload["key"] === "chat" && typeof m.payload["count"] === "number") setCount(m.payload["count"] as number);
    });
    const onFocus = () => void refresh();
    window.addEventListener("focus", onFocus);
    return () => {
      alive = false;
      window.removeEventListener("focus", onFocus);
      stop();
    };
  }, [userId, pathname]);
  return (
    <Link
      href="/chat"
      className="inline-flex items-center gap-1.5 rounded-md px-2 py-1 text-body-sm text-text-secondary hover:bg-bg-subtle hover:text-text-primary"
      data-testid="chat-link"
    >
      Chat
      {count > 0 ? (
        <span className="rounded-full bg-primary px-1.5 text-caption font-semibold text-text-on-primary" data-testid="chat-badge">
          {count > 99 ? "99+" : count}
          <span className="sr-only"> unread</span>
        </span>
      ) : null}
    </Link>
  );
}
