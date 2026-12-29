"use client";

import { Bell } from "@phosphor-icons/react";
import Link from "next/link";
import { useNavBadges } from "@/components/shell/nav-badges";

/** Header bell with the unread count (PRD 5.11), from the shell's badge store. */
export function NotificationBell() {
  const { notifications: count } = useNavBadges();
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
