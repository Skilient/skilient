"use client";

import { ArrowUpRight, ArrowsOutSimple, Crown, Medal, Trophy } from "@phosphor-icons/react/dist/ssr";
import type { Route } from "next";
import Link from "next/link";
import { useState } from "react";
import { MIN_RANKED_FOR_BOARD } from "@/components/ranking/leaderboard-place";
import { Avatar, Button, Dialog, DialogContent, TierBadge } from "@/components/ui";
import { cn } from "@/lib/cn";
import type { BoardMe, BoardRow } from "@/lib/data/ranking";
import { weeklyChangeLabel } from "@/lib/ranking/labels";

export interface LeaderboardModalProps {
  open: boolean;
  onOpenChange: (open: boolean) => void;
  rows: BoardRow[];
  me: BoardMe;
  scopeLabel: string;
  universityName?: string | null;
  selectedRow?: BoardRow | null;
  showFullLink?: boolean;
}

function changeTone(change: number | null): string {
  if (change === null) return "text-[var(--synergy)]";
  if (change > 0) return "text-success";
  if (change < 0) return "text-text-error";
  return "text-text-secondary";
}

function changePillClasses(change: number | null): string {
  if (change === null) return "border-[var(--glass-border)] bg-[var(--glass-bg-subtle)] text-[var(--synergy)]";
  if (change > 0) return "border-success/30 bg-success/10 text-success";
  if (change < 0) return "border-error/30 bg-error/10 text-text-error";
  return "border-[var(--glass-border)] bg-[var(--glass-bg-subtle)] text-text-secondary";
}

const PODIUM_STYLES = [
  {
    badge: "bg-amber-500/15 text-amber-700 dark:text-amber-300 border-amber-500/30",
    ring: "border-amber-500/30",
    icon: Crown,
  },
  {
    badge: "bg-slate-400/15 text-slate-700 dark:text-slate-200 border-slate-400/30",
    ring: "border-slate-400/30",
    icon: Medal,
  },
  {
    badge: "bg-orange-500/15 text-orange-700 dark:text-orange-300 border-orange-500/30",
    ring: "border-orange-500/30",
    icon: Medal,
  },
] as const;

export function LeaderboardModal({
  open,
  onOpenChange,
  rows,
  me,
  scopeLabel,
  universityName,
  selectedRow = null,
  showFullLink = false,
}: LeaderboardModalProps) {
  const [inspectedRow, setInspectedRow] = useState<BoardRow | null>(null);
  const spotlight = inspectedRow ?? selectedRow;

  const isUniversityScope = scopeLabel.toLowerCase().includes("university");
  const title = isUniversityScope && universityName ? `${universityName} leaderboard` : `${scopeLabel} leaderboard`;
  const smallBoard = me.size < MIN_RANKED_FOR_BOARD;
  const description = smallBoard
    ? `Rankings open once at least ${MIN_RANKED_FOR_BOARD} students are ranked.`
    : `${me.size.toLocaleString("en-US")} ranked students · Updated every night. Points stay private.`;

  const podiumRows = !smallBoard && rows.length >= 3 ? rows.slice(0, 3) : [];

  function handleOpenChange(nextOpen: boolean) {
    if (!nextOpen) setInspectedRow(null);
    onOpenChange(nextOpen);
  }

  return (
    <Dialog open={open} onOpenChange={handleOpenChange}>
      <DialogContent
        title={
          <span className="inline-flex items-center gap-2.5">
            <span className="inline-flex size-8 shrink-0 items-center justify-center rounded-full border border-[var(--glass-border)] bg-[image:var(--selected-bg)] text-[var(--signal-ink)]">
              <Trophy aria-hidden className="size-4" weight="duotone" />
            </span>
            <span className="truncate">{title}</span>
          </span>
        }
        description={description}
        className={cn(
          "glass-panel flex max-h-[85dvh] max-w-3xl flex-col",
          "border-[var(--glass-border)] bg-[var(--glass-bg-elevated)] shadow-[var(--glass-shadow),var(--glass-specular)]",
          "[&>div]:flex [&>div]:min-h-0 [&>div]:flex-1 [&>div]:flex-col [&>div]:gap-4",
        )}
      >
        {spotlight ? (
          <section
            aria-label={`Spotlight on ${spotlight.name}`}
            data-testid="leaderboard-spotlight"
            className="shrink-0 rounded-2xl border border-[var(--selected-border)] bg-[image:var(--selected-bg)] p-4 shadow-[var(--glass-specular)] sm:p-5"
          >
            <div className="flex flex-wrap items-center justify-between gap-4">
              <div className="flex min-w-0 items-center gap-3.5 sm:gap-4">
                <Avatar name={spotlight.name} src={spotlight.avatarUrl} tier={spotlight.tier} size="lg" />
                <div className="min-w-0 space-y-1">
                  <div className="flex flex-wrap items-center gap-2">
                    <span className="inline-flex items-center rounded-full bg-[image:var(--accent-gradient)] px-2.5 py-0.5 text-caption font-bold text-white tabular-nums shadow-[var(--accent-glow)]">
                      #{spotlight.rank}
                    </span>
                    <h3 className="truncate font-display text-h3 text-text-primary">
                      {spotlight.name}
                      {spotlight.isMe ? <span className="ml-1.5 text-body-sm font-normal text-text-secondary">(you)</span> : null}
                    </h3>
                  </div>
                  <p className="truncate text-body-sm text-text-secondary">
                    {spotlight.username ? `@${spotlight.username}` : "Student"}
                    {spotlight.university ? ` · ${spotlight.university}` : ""}
                  </p>
                  <div className="flex flex-wrap items-center gap-2 pt-0.5">
                    {spotlight.tier ? <TierBadge tier={spotlight.tier} size="md" /> : null}
                    {(() => {
                      const change = weeklyChangeLabel(spotlight.weeklyChange);
                      return (
                        <span
                          className={cn(
                            "inline-flex items-center rounded-full border px-2.5 py-0.5 text-caption font-semibold tabular-nums",
                            changePillClasses(spotlight.weeklyChange),
                          )}
                        >
                          <span aria-hidden>{change.text}</span>
                          <span className="sr-only">{change.sr}</span>
                        </span>
                      );
                    })()}
                  </div>
                </div>
              </div>
              {spotlight.username ? (
                <Button asChild size="sm">
                  <Link href={`/profile/${spotlight.username}` as Route}>
                    View profile <ArrowUpRight aria-hidden className="size-4" weight="bold" />
                  </Link>
                </Button>
              ) : null}
            </div>
          </section>
        ) : null}

        {podiumRows.length === 3 ? (
          <div className="grid shrink-0 grid-cols-1 gap-2.5 sm:grid-cols-3" data-testid="leaderboard-podium">
            {podiumRows.map((r, index) => {
              const style = PODIUM_STYLES[index] ?? PODIUM_STYLES[2];
              const Icon = style.icon;
              const change = weeklyChangeLabel(r.weeklyChange);
              const isSelected = spotlight?.position === r.position;
              return (
                <button
                  key={r.position}
                  type="button"
                  onClick={() => setInspectedRow(r)}
                  className={cn(
                    "glass-interactive flex min-w-0 cursor-pointer flex-col gap-2 rounded-xl border p-3 text-left transition-all",
                    r.isMe || isSelected
                      ? "border-[var(--selected-border)] bg-[image:var(--selected-bg)]"
                      : cn("bg-[var(--glass-bg-subtle)]", style.ring),
                  )}
                >
                  <span className="flex items-center justify-between gap-2">
                    <span className={cn("inline-flex items-center gap-1 rounded-full border px-2 py-0.5 text-[0.72rem] font-bold tabular-nums", style.badge)}>
                      <Icon aria-hidden className="size-3.5" weight="duotone" />#{r.rank}
                    </span>
                    <span className={cn("text-caption font-semibold tabular-nums", changeTone(r.weeklyChange))}>
                      <span aria-hidden>{change.text}</span>
                      <span className="sr-only">{change.sr}</span>
                    </span>
                  </span>
                  <span className="flex min-w-0 items-center gap-2.5">
                    <Avatar decorative name={r.name} src={r.avatarUrl} tier={r.tier} size="sm" />
                    <span className="min-w-0 flex-1">
                      <span className="block truncate text-body-sm font-semibold text-text-primary">
                        {r.name}
                        {r.isMe ? <span className="ml-1 font-normal text-text-secondary">(you)</span> : null}
                      </span>
                      {r.tier ? (
                        <span className="mt-0.5 inline-flex">
                          <TierBadge tier={r.tier} size="sm" />
                        </span>
                      ) : null}
                    </span>
                  </span>
                </button>
              );
            })}
          </div>
        ) : null}

        {smallBoard ? (
          <div className="rounded-xl border border-[var(--glass-border)] bg-[var(--glass-bg-subtle)] p-5 text-body-sm text-text-secondary">
            <p className="font-semibold text-text-primary">Building this board</p>
            <p className="mt-1">
              {me.size > 0
                ? `${me.size} of ${MIN_RANKED_FOR_BOARD} students ranked so far. Rankings open once at least ${MIN_RANKED_FOR_BOARD} students are ranked.`
                : `Students appear once a teammate confirms one of their contributions and the nightly run scores them.`}
            </p>
            {me.tier ? (
              <div className="mt-3 flex flex-wrap items-center gap-2">
                <span className="text-caption text-text-secondary">Your current tier:</span>
                <TierBadge tier={me.tier} />
              </div>
            ) : null}
          </div>
        ) : rows.length > 0 ? (
          <div
            tabIndex={0}
            aria-label="Expanded leaderboard rankings"
            className="min-h-0 flex-1 overflow-y-auto rounded-xl border border-[var(--glass-border)] bg-[var(--glass-bg-subtle)] focus-visible:outline-2 focus-visible:outline-offset-[-2px] focus-visible:outline-focus-ring"
          >
            <table className="w-full text-left text-body-sm" data-testid="leaderboard-modal-table">
              <caption className="sr-only">{title}</caption>
              <thead className="sticky top-0 z-10 border-b border-[var(--glass-border)] bg-[var(--glass-bg-elevated)] text-caption text-text-secondary backdrop-blur-md">
                <tr>
                  <th scope="col" className="w-16 px-3 py-2.5 font-semibold">
                    Rank
                  </th>
                  <th scope="col" className="px-3 py-2.5 font-semibold">
                    Student
                  </th>
                  <th scope="col" className="w-24 px-3 py-2.5 text-right font-semibold">
                    This week
                  </th>
                </tr>
              </thead>
              <tbody className="divide-y divide-[var(--glass-border)]">
                {rows.map((r) => {
                  const change = weeklyChangeLabel(r.weeklyChange);
                  const isSpotlit = spotlight?.position === r.position;
                  return (
                    <tr
                      key={r.position}
                      onClick={() => setInspectedRow(r)}
                      className={cn(
                        "cursor-pointer transition-colors hover:bg-[var(--glass-bg)]",
                        r.isMe && "border-l-2 border-[var(--selected-border)] bg-[image:var(--selected-bg)]",
                        isSpotlit && !r.isMe && "bg-[var(--glass-bg)]",
                      )}
                    >
                      <td className="px-3 py-2.5 align-middle font-display text-h4 tabular-nums">#{r.rank}</td>
                      <td className="px-3 py-2.5 align-middle">
                        <div className="flex min-w-0 items-center gap-3">
                          <Avatar name={r.name} src={r.avatarUrl} tier={r.tier} size="sm" />
                          <div className="min-w-0">
                            <p className="flex flex-wrap items-center gap-x-2 gap-y-1">
                              {r.username ? (
                                <Link
                                  href={`/profile/${r.username}` as Route}
                                  onClick={(e) => e.stopPropagation()}
                                  className="font-semibold break-words underline-offset-4 hover:underline"
                                >
                                  {r.name}
                                </Link>
                              ) : (
                                <span className="font-semibold break-words">{r.name}</span>
                              )}
                              {r.isMe ? <span className="text-caption font-semibold text-text-secondary">(you)</span> : null}
                              {r.tier ? <TierBadge tier={r.tier} /> : null}
                            </p>
                            <p className="truncate text-caption text-text-secondary">
                              {r.username ? `@${r.username}` : ""}
                              {r.university ? `${r.username ? " · " : ""}${r.university}` : ""}
                            </p>
                          </div>
                        </div>
                      </td>
                      <td className={cn("px-3 py-2.5 text-right align-middle font-semibold tabular-nums", changeTone(r.weeklyChange))}>
                        <span aria-hidden>{change.text}</span>
                        <span className="sr-only">{change.sr}</span>
                      </td>
                    </tr>
                  );
                })}
              </tbody>
            </table>
          </div>
        ) : (
          <p className="rounded-xl border border-[var(--glass-border)] bg-[var(--glass-bg-subtle)] p-5 text-body-sm text-text-secondary">
            No one on this board yet. Students appear once a teammate confirms one of their contributions and the nightly run scores them.
          </p>
        )}

        <div className="flex shrink-0 flex-wrap items-center justify-between gap-3 border-t border-[var(--glass-border)] pt-3">
          <p className="text-caption text-text-secondary">
            {!smallBoard && me.ranked && me.rank ? (
              <>
                Your place: <strong className="font-semibold text-text-primary tabular-nums">#{me.rank}</strong> of{" "}
                <span className="tabular-nums">{me.size}</span>
              </>
            ) : me.optedOut ? (
              "You are currently opted out of leaderboards."
            ) : (
              "Click any student to spotlight their profile."
            )}
          </p>
          {showFullLink ? (
            <Button asChild size="sm" variant="secondary">
              <Link href="/leaderboard">
                Open full leaderboard <ArrowUpRight aria-hidden className="size-4" weight="bold" />
              </Link>
            </Button>
          ) : null}
        </div>
      </DialogContent>
    </Dialog>
  );
}

export interface LeaderboardInteractiveBoardProps {
  rows: BoardRow[];
  me: BoardMe;
  scopeLabel: string;
  universityName?: string | null;
  caption: string;
}

export function LeaderboardInteractiveBoard({
  rows,
  me,
  scopeLabel,
  universityName,
  caption,
}: LeaderboardInteractiveBoardProps) {
  const [open, setOpen] = useState(false);
  const [selectedRow, setSelectedRow] = useState<BoardRow | null>(null);

  function openEnlarged() {
    setSelectedRow(null);
    setOpen(true);
  }

  function openStudent(row: BoardRow) {
    setSelectedRow(row);
    setOpen(true);
  }

  function handleOpenChange(nextOpen: boolean) {
    setOpen(nextOpen);
    if (!nextOpen) setSelectedRow(null);
  }

  return (
    <div className="glass-panel max-w-full overflow-hidden">
      <div className="flex flex-wrap items-center justify-between gap-3 border-b border-[var(--glass-border)] px-3 py-2.5 sm:px-4">
        <p className="text-caption text-text-secondary">
          Showing <span className="font-semibold text-text-primary tabular-nums">{rows.length}</span>{" "}
          {rows.length === 1 ? "student" : "students"} · Click any row to inspect
        </p>
        <button
          type="button"
          onClick={openEnlarged}
          className="glass-pill-unselected inline-flex min-h-9 cursor-pointer items-center gap-1.5 rounded-full px-3.5 py-1 text-caption font-semibold transition-all hover:border-[var(--glass-border-hover)]"
        >
          <ArrowsOutSimple aria-hidden className="size-3.5" weight="bold" />
          Enlarge board
        </button>
      </div>

      <div className="max-w-full overflow-x-auto">
        <table className="w-full text-left text-body-sm" data-testid="leaderboard">
          <caption className="sr-only">{caption}</caption>
          <thead className="border-b border-[var(--glass-border)] bg-[var(--glass-bg-subtle)] text-caption text-text-secondary">
            <tr>
              <th scope="col" className="w-12 px-2 py-2.5 font-semibold sm:w-16 sm:px-3">
                Rank
              </th>
              <th scope="col" className="px-2 py-2.5 font-semibold sm:px-3">
                Student
              </th>
              <th scope="col" className="w-24 px-2 py-2.5 text-right font-semibold sm:w-28 sm:px-3">
                This week
              </th>
            </tr>
          </thead>
          <tbody className="divide-y divide-[var(--glass-border)]">
            {rows.map((r) => {
              const change = weeklyChangeLabel(r.weeklyChange);
              return (
                <tr
                  key={r.position}
                  data-testid="leaderboard-row"
                  onClick={() => openStudent(r)}
                  className={cn(
                    "cursor-pointer transition-colors hover:bg-[var(--glass-bg-subtle)]",
                    r.isMe && "bg-[image:var(--selected-bg)]",
                  )}
                >
                  <td className="px-2 py-2.5 align-middle text-h4 tabular-nums sm:px-3">{r.rank}</td>
                  <td className="px-2 py-2.5 align-middle sm:px-3">
                    <div className="flex min-w-0 items-center gap-2 sm:gap-3">
                      <Avatar name={r.name} src={r.avatarUrl} tier={r.tier} size="sm" />
                      <div className="min-w-0">
                        <p className="flex flex-wrap items-center gap-x-2 gap-y-1">
                          {r.username ? (
                            <Link
                              href={`/profile/${r.username}` as Route}
                              onClick={(e) => e.stopPropagation()}
                              className="font-semibold break-words underline-offset-4 hover:underline"
                            >
                              {r.name}
                            </Link>
                          ) : (
                            <span className="font-semibold break-words">{r.name}</span>
                          )}
                          {r.isMe ? <span className="text-text-secondary">(you)</span> : null}
                          {r.tier ? <TierBadge tier={r.tier} /> : null}
                        </p>
                        <p className="truncate text-caption text-text-secondary">
                          {r.username ? `@${r.username}` : ""}
                          {r.university ? `${r.username ? " · " : ""}${r.university}` : ""}
                        </p>
                      </div>
                    </div>
                  </td>
                  <td className="px-2 py-2.5 text-right align-middle tabular-nums sm:px-3">
                    <div className="inline-flex items-center justify-end gap-2">
                      <span className={cn("font-medium", changeTone(r.weeklyChange))}>
                        <span aria-hidden>{change.text}</span>
                        <span className="sr-only">{change.sr}</span>
                      </span>
                      <button
                        type="button"
                        onClick={(e) => {
                          e.stopPropagation();
                          openStudent(r);
                        }}
                        aria-label={`Inspect ${r.name}`}
                        className="inline-flex size-7 shrink-0 cursor-pointer items-center justify-center rounded-full border border-[var(--glass-border)] bg-[var(--glass-bg-subtle)] text-text-secondary transition-colors hover:border-[var(--glass-border-hover)] hover:text-text-primary"
                      >
                        <ArrowsOutSimple aria-hidden className="size-3.5" weight="bold" />
                      </button>
                    </div>
                  </td>
                </tr>
              );
            })}
          </tbody>
        </table>
      </div>

      <LeaderboardModal
        open={open}
        onOpenChange={handleOpenChange}
        rows={rows}
        me={me}
        scopeLabel={scopeLabel}
        universityName={universityName}
        selectedRow={selectedRow}
        showFullLink={false}
      />
    </div>
  );
}
