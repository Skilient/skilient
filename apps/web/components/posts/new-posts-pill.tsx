"use client";

import { ArrowUp } from "@phosphor-icons/react";
import { useRouter } from "next/navigation";
import { useEffect, useState } from "react";
import { subscribe } from "@/lib/realtime/client";

/** The Global Feed's topic id; a university's feed uses the university's id (packages/platform/src/realtime.ts). */
const GLOBAL_FEED = "00000000-0000-0000-0000-000000000000";

/**
 * "New posts" pill (PRD 5.6): new posts in this feed never jump in mid-scroll; the pill
 * appears instead, and tapping it loads a freshly ranked feed from the top.
 */
export function NewPostsPill({ userId, scope, universityId }: { userId: string; scope: "university" | "global"; universityId: string | null }) {
  const router = useRouter();
  const [count, setCount] = useState(0);

  useEffect(() => {
    const feed = scope === "global" ? GLOBAL_FEED : universityId;
    if (!feed) return;
    // Content publishes `post.created` on the feed's topic; realtime checks that the reader may listen.
    return subscribe(`feed:${feed}`, (m) => {
      if (m.event === "post.created" && m.payload["author_id"] !== userId) setCount((c) => c + 1);
    });
  }, [userId, scope, universityId]);

  if (!count) return null;
  return (
    <div className="sticky top-3 z-10 flex justify-center" data-testid="new-posts-pill">
      <button
        type="button"
        onClick={() => {
          setCount(0);
          window.scrollTo({ top: 0, behavior: "smooth" });
          router.refresh();
        }}
        className="inline-flex h-10 items-center gap-2 rounded-full bg-primary px-4 text-body-sm font-semibold text-text-on-primary shadow-2 focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-focus-ring"
      >
        <ArrowUp aria-hidden weight="bold" className="size-4" />
        {count === 1 ? "1 new post" : `${count} new posts`}
      </button>
    </div>
  );
}
