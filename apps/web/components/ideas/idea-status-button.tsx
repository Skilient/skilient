"use client";

import { useRouter } from "next/navigation";
import { useTransition } from "react";
import { Button, useOptionalToast } from "@/components/ui";
import { updateIdeaStatusAction } from "@/lib/actions/ideas";

export function IdeaStatusButton({ ideaId, status }: { ideaId: string; status: "open" | "closed" }) {
  const router = useRouter();
  const toast = useOptionalToast();
  const [pending, startTransition] = useTransition();
  const next = status === "open" ? "closed" : "open";

  return (
    <Button
      type="button"
      variant="secondary"
      size="sm"
      loading={pending}
      onClick={() =>
        startTransition(async () => {
          const res = await updateIdeaStatusAction(ideaId, next);
          if (res.ok) {
            toast({ title: next === "closed" ? "Idea closed." : "Idea reopened.", tone: "info" });
            router.refresh();
          } else {
            toast({ title: res.message, tone: "error" });
          }
        })
      }
    >
      {status === "open" ? "Close idea" : "Reopen idea"}
    </Button>
  );
}
