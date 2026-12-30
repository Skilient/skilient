"use client";

import Link from "next/link";
import { useNavBadges } from "@/components/shell/nav-badges";

/** Header "Chat" link with the unread count (PRD 5.9), from the shell's badge store (NavBadgesSync in the header fills it). */
export function ChatNavLink() {
  const { chat: count } = useNavBadges();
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
