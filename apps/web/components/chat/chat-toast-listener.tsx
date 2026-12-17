"use client";

import type { Route } from "next";
import { usePathname, useRouter } from "next/navigation";
import { useEffect } from "react";
import { useOptionalToast } from "@/components/ui";
import { subscribe } from "@/lib/realtime/client";

/**
 * In-app toast for a new chat message when the viewer is on another page (December 2026 rework, part 5; scope 9.1).
 * Muted chats never pop a toast; active thread pages suppress it.
 */
export function ChatToastListener({ userId }: { userId: string }) {
  const pathname = usePathname();
  const router = useRouter();
  const toast = useOptionalToast();

  useEffect(() => {
    return subscribe(`user:${userId}`, (m) => {
      if (m.event !== "badge") return;
      const p = m.payload;
      if (p["key"] !== "chat" || p["muted"] === true) return;
      const threadId = typeof p["thread_id"] === "string" ? p["thread_id"] : null;
      if (!threadId) return;
      if (pathname === `/chat/${threadId}`) return;
      const isReq = p["request"] === true;
      toast({
        title: isReq ? "New message request" : "New message",
        tone: "info",
        duration: 5000,
        undo: {
          label: "Open",
          onUndo: () => router.push(`/chat/${threadId}` as Route),
        },
      });
    });
  }, [userId, pathname, router, toast]);

  return null;
}
