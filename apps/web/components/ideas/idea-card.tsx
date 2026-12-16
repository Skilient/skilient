"use client";

import type { Route } from "next";
import Link from "next/link";
import { useState } from "react";
import { Badge, Button, SkillChip } from "@/components/ui";
import { IdeaVote } from "@/components/ideas/idea-vote";
import type { Idea } from "@/lib/data/ideas";

/** Ideas below -5 collapse behind "Show anyway" (Ahmed, Q40). */
export const COLLAPSE_SCORE_THRESHOLD = -5;

export function IdeaCard({ idea, viewerId }: { idea: Idea; viewerId: string | null }) {
  const shouldCollapse = idea.score < COLLAPSE_SCORE_THRESHOLD;
  const [revealed, setRevealed] = useState(false);

  if (shouldCollapse && !revealed) {
    return (
      <div className="neu-well flex items-center justify-between gap-3 px-4 py-3 text-body-sm text-text-secondary" data-testid="collapsed-idea">
        <span>Idea hidden (score {idea.score}).</span>
        <Button type="button" variant="ghost" size="sm" onClick={() => setRevealed(true)}>
          Show anyway
        </Button>
      </div>
    );
  }

  return (
    <article className="neu-card flex items-start gap-3 p-4" data-testid="idea-card">
      <IdeaVote ideaId={idea.id} initialScore={idea.score} initialVote={idea.myVote} isOwn={viewerId === idea.authorId} />
      <div className="flex min-w-0 flex-1 flex-col gap-2">
        <div className="flex flex-wrap items-center gap-2">
          <Link href={`/ideas/${idea.id}` as Route} className="text-h4 underline-offset-4 hover:underline">
            {idea.title}
          </Link>
          <Badge tone={idea.isOpen ? "success" : "neutral"}>{idea.isOpen ? "Open" : "Closed"}</Badge>
        </div>
        <p className="line-clamp-3 text-body-sm text-text-secondary">{idea.problem}</p>
        {idea.skills.length ? (
          <div className="flex flex-wrap gap-1.5">
            {idea.skills.map((s) => (
              <SkillChip key={s.id} name={s.name} />
            ))}
          </div>
        ) : null}
        <p className="flex flex-wrap items-center gap-x-2 gap-y-1 text-caption text-text-secondary">
          <span>
            {idea.authorName}
            {idea.university ? ` · ${idea.university}` : ""}
          </span>
          <span>· Team of {idea.teamSize}</span>
          {idea.teams > 0 ? (
            <span className="font-medium text-text-primary">
              · {idea.teams} {idea.teams === 1 ? "team" : "teams"} building this
            </span>
          ) : null}
          <span>
            · {idea.commentsCount} {idea.commentsCount === 1 ? "comment" : "comments"}
          </span>
          {idea.timeLabel ? <span>· {idea.timeLabel}</span> : null}
        </p>
      </div>
    </article>
  );
}
