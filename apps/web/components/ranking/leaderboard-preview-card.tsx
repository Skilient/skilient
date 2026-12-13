"use client";

import { ArrowsOutSimple, Trophy } from "@phosphor-icons/react/dist/ssr";
import { useState } from "react";
import { LeaderboardModal } from "@/components/ranking/leaderboard-modal";
import { MIN_RANKED_FOR_BOARD } from "@/components/ranking/leaderboard-place";
import { Avatar, TierBadge } from "@/components/ui";
import { cn } from "@/lib/cn";
import type { BoardMe, BoardRow } from "@/lib/data/ranking";
import { weeklyChangeLabel } from "@/lib/ranking/labels";

export interface LeaderboardPreviewCardProps {
  rows: BoardRow[];
  me: BoardMe;
  universityName?: string | null;
}

function rankBadgeTone(rank: number): string {
  if (rank === 1) return "text-amber-600 dark:text-amber-300";
  if (rank === 2) return "text-slate-600 dark:text-slate-300";
  if (rank === 3) return "text-orange-600 dark:text-orange-300";
  return "text-text-secondary";
}

export function LeaderboardPreviewCard({ rows, me, universityName }: LeaderboardPreviewCardProps) {
  const [open, setOpen] = useState(false);
  const topRows = rows.slice(0, 5);
  const smallBoard = me.size < MIN_RANKED_FOR_BOARD;
  const meInTopRows = topRows.some((r) => r.isMe);
  const scopeSubtitle = universityName || "University";

  return (
    <section aria-label="University leaderboard preview">
      <button
        type="button"
        onClick={() => setOpen(true)}
        data-testid="feed-leaderboard-preview"
        aria-haspopup="dialog"
        aria-expanded={open}
        className="glass-panel glass-interactive group flex w-full cursor-pointer flex-col gap-3 p-4 text-left focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-focus-ring"
      >
        <span className="flex w-full items-start justify-between gap-2">
          <span className="flex min-w-0 items-center gap-2.5">
            <span className="inline-flex size-8 shrink-0 items-center justify-center rounded-full border border-[var(--glass-border)] bg-[image:var(--selected-bg)] text-[var(--signal-ink)]">
              <Trophy aria-hidden className="size-4" weight="duotone" />
            </span>
            <span className="min-w-0">
              <span className="block truncate text-h4 text-text-primary">Leaderboard</span>
              <span className="block truncate text-caption text-text-secondary">{scopeSubtitle}</span>
            </span>
          </span>
          <span className="glass-pill-unselected inline-flex shrink-0 items-center gap-1 rounded-full px-2.5 py-1 text-[0.72rem] font-semibold transition-colors group-hover:border-[var(--glass-border-hover)]">
            <ArrowsOutSimple aria-hidden className="size-3.5" weight="bold" />
            Enlarge
          </span>
        </span>

        {smallBoard ? (
          <span className="flex flex-col gap-2 rounded-xl border border-[var(--glass-border)] bg-[var(--glass-bg-subtle)] p-3">
            <span className="flex flex-wrap items-center justify-between gap-2">
              <span className="text-caption font-semibold text-text-primary">Tier progress</span>
              {me.tier ? <TierBadge tier={me.tier} size="sm" /> : <span className="text-caption text-text-secondary">Not ranked yet</span>}
            </span>
            <span className="text-caption text-text-secondary">
              {me.size > 0
                ? `${me.size} of ${MIN_RANKED_FOR_BOARD} ranked at ${universityName ?? "your university"} so far.`
                : `Rankings open once ${MIN_RANKED_FOR_BOARD} students are ranked.`}
            </span>
          </span>
        ) : topRows.length > 0 ? (
          <span className="flex flex-col gap-1.5">
            {topRows.map((r) => {
              const change = weeklyChangeLabel(r.weeklyChange);
              return (
                <span
                  key={r.position}
                  className={cn(
                    "flex items-center gap-2.5 rounded-xl border px-2.5 py-1.5 transition-colors",
                    r.isMe
                      ? "border-[var(--selected-border)] bg-[image:var(--selected-bg)]"
                      : "border-transparent bg-[var(--glass-bg-subtle)]/60 group-hover:border-[var(--glass-border)]",
                  )}
                >
                  <span className={cn("w-6 shrink-0 text-caption font-bold tabular-nums", rankBadgeTone(r.rank))}>#{r.rank}</span>
                  <Avatar decorative name={r.name} src={r.avatarUrl} tier={r.tier} size="xs" />
                  <span className="min-w-0 flex-1 truncate text-body-sm font-medium text-text-primary">
                    {r.name}
                    {r.isMe ? <span className="ml-1 text-caption font-normal text-text-secondary">(you)</span> : null}
                  </span>
                  {r.tier ? <TierBadge tier={r.tier} size="sm" className="shrink-0" /> : null}
                  <span className="sr-only">{change.sr}</span>
                </span>
              );
            })}
            {!meInTopRows && me.ranked && me.rank ? (
              <span className="mt-1 flex items-center justify-between gap-2 rounded-xl border border-[var(--selected-border)] bg-[image:var(--selected-bg)] px-2.5 py-1.5 text-caption">
                <span className="font-semibold text-text-primary">
                  Your place: <span className="tabular-nums">#{me.rank}</span>
                </span>
                <span className="text-text-secondary tabular-nums">of {me.size}</span>
              </span>
            ) : null}
          </span>
        ) : (
          <span className="rounded-xl border border-[var(--glass-border)] bg-[var(--glass-bg-subtle)] p-3 text-caption text-text-secondary">
            No ranked students yet. Contributions appear after the nightly run.
          </span>
        )}
      </button>

      <LeaderboardModal
        open={open}
        onOpenChange={setOpen}
        rows={rows}
        me={me}
        scopeLabel="University"
        universityName={universityName}
        showFullLink
      />
    </section>
  );
}
