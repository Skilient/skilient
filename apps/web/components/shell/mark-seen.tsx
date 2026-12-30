"use client";

import { useEffect } from "react";
import { useCurrentUser } from "@/components/providers/current-user-provider";
import { setNavBadge } from "@/components/shell/nav-badges";
import type { ActionResult } from "@/lib/actions/result";
import type { BadgeKey } from "@/lib/nav";
import { tourActive } from "@/lib/tours/active";

/**
 * Opening a place clears its dot (decisions 2026-12-29): once the page has rendered, `action` tells the owning service
 * the reader has seen what was waiting, and the badge goes to 0. `waiting` names what the page shows as waiting (ids
 * will do); it is empty when nothing is, and a new value marks again.
 */
export function MarkSeen({ badge, waiting, action }: { badge: BadgeKey; waiting: string; action: () => Promise<ActionResult<unknown>> }) {
  const userId = useCurrentUser()?.id ?? "";
  useEffect(() => {
    if (!waiting) {
      setNavBadge(badge, 0);
      return;
    }
    // The guided tour walks through here: that visit isn't the student looking at what's waiting.
    if (userId && tourActive(userId)) return;
    let alive = true;
    void action()
      .then((r) => {
        if (alive && r.ok) setNavBadge(badge, 0);
      })
      .catch(() => undefined);
    return () => {
      alive = false;
    };
  }, [badge, waiting, action, userId]);
  return null;
}
