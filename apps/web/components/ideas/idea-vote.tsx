"use client";

import { ArrowFatDown, ArrowFatUp } from "@phosphor-icons/react";
import { useState, useTransition } from "react";
import { useOptionalToast } from "@/components/ui";
import { voteIdeaAction } from "@/lib/actions/ideas";
import { cn } from "@/lib/cn";

export function IdeaVote({
  ideaId,
  initialScore,
  initialVote,
  isOwn,
}: {
  ideaId: string;
  initialScore: number;
  initialVote: -1 | 0 | 1;
  isOwn: boolean;
}) {
  const toast = useOptionalToast();
  const [score, setScore] = useState(initialScore);
  const [vote, setVote] = useState<-1 | 0 | 1>(initialVote);
  const [pending, startTransition] = useTransition();

  const cast = (next: -1 | 1) => {
    if (isOwn || pending) return;
    const target: -1 | 0 | 1 = vote === next ? 0 : next;
    const prevVote = vote;
    const prevScore = score;
    setVote(target);
    setScore(prevScore - prevVote + target);
    startTransition(async () => {
      const res = await voteIdeaAction(ideaId, target);
      if (res.ok) {
        setScore(res.data.score);
        setVote(res.data.myVote);
      } else {
        setVote(prevVote);
        setScore(prevScore);
        toast({ title: res.message, tone: "error" });
      }
    });
  };

  return (
    <div
      className="flex flex-col items-center justify-center gap-0.5 rounded-lg border border-border-default bg-bg-subtle px-1.5 py-1"
      role="group"
      aria-label="Vote on this idea"
      data-testid="idea-vote"
    >
      <button
        type="button"
        disabled={isOwn || pending}
        aria-label="Upvote idea"
        aria-pressed={vote === 1}
        onClick={() => cast(1)}
        className={cn(
          "inline-flex size-8 items-center justify-center rounded-md transition-colors hover:bg-bg-surface disabled:cursor-not-allowed disabled:opacity-40",
          vote === 1 ? "text-primary" : "text-text-secondary",
        )}
      >
        <ArrowFatUp aria-hidden weight={vote === 1 ? "fill" : "bold"} className="size-4" />
      </button>
      <span className="font-mono text-body-sm font-semibold tabular-nums" data-testid="idea-score">
        {score}
      </span>
      <button
        type="button"
        disabled={isOwn || pending}
        aria-label="Downvote idea"
        aria-pressed={vote === -1}
        onClick={() => cast(-1)}
        className={cn(
          "inline-flex size-8 items-center justify-center rounded-md transition-colors hover:bg-bg-surface disabled:cursor-not-allowed disabled:opacity-40",
          vote === -1 ? "text-text-error" : "text-text-secondary",
        )}
      >
        <ArrowFatDown aria-hidden weight={vote === -1 ? "fill" : "bold"} className="size-4" />
      </button>
    </div>
  );
}
