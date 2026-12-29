"use client";

import Link from "next/link";
import { useNavBadges } from "@/components/shell/nav-badges";

/** Header "Friends" link with the number of new requests (PRD 5.8 live badge), from the shell's badge store. */
export function FriendsNavLink() {
  const { friends: count } = useNavBadges();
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
