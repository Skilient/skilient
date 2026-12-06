import Link from "next/link";
import { Ladder, TierBadge, TIERS, tierLabel, type LadderStep, type Tier } from "@/components/ui";
import type { BoardMe } from "@/lib/data/ranking";
import { points, weeklyChangeLabel, type Scope } from "@/lib/ranking/labels";

/** UX-107: Minimum ranked students required on a board before showing numeric ranks (#1 of N). */
export const MIN_RANKED_FOR_BOARD = 5;

export function tierLadderSteps(current: Tier | null): LadderStep[] {
  const at = current ? TIERS.indexOf(current) : -1;
  const nextIndex = at + 1;
  return TIERS.map((t, i) => ({
    key: t,
    label: tierLabel[t],
    state: i < at ? "done" : i === at ? "current" : i === nextIndex ? "next" : "later",
    meta: i === at ? "you are here" : i === nextIndex ? "next tier" : undefined,
  }));
}

export function smallBoardMessage(scope: Scope, universityName: string | null, hasFilters: boolean): string {
  if (scope === "global") {
    return `Rankings open once at least ${MIN_RANKED_FOR_BOARD} students on Skilient are ranked.`;
  }
  const where = universityName ? `at ${universityName}` : "at your university";
  if (hasFilters) {
    return `Rankings open once at least ${MIN_RANKED_FOR_BOARD} students ${where} match these filters.`;
  }
  return `Rankings open once at least ${MIN_RANKED_FOR_BOARD} students ${where} are ranked.`;
}

export function LeaderboardPlace({
  me,
  scope,
  universityName,
  hasFilters,
}: {
  me: BoardMe;
  scope: Scope;
  universityName: string | null;
  hasFilters: boolean;
}) {
  if (me.size < MIN_RANKED_FOR_BOARD) {
    return (
      <section
        aria-labelledby="small-board-h"
        className="neu-tile flex flex-col gap-4 p-5"
        data-testid="small-board-ladder"
      >
        <div className="flex flex-wrap items-start justify-between gap-3">
          <div className="flex flex-col gap-1">
            <div className="flex flex-wrap items-center gap-2">
              <h2 id="small-board-h" className="text-h3">
                Your tier ladder
              </h2>
              {me.tier ? <TierBadge tier={me.tier} /> : null}
            </div>
            <p className="text-body-sm text-text-secondary" data-testid="small-board-note">
              {smallBoardMessage(scope, universityName, hasFilters)}
              {me.size > 0 ? ` ${me.size} of ${MIN_RANKED_FOR_BOARD} ranked so far.` : ""}
            </p>
          </div>
          <Link href="/me/score" className="text-body-sm font-semibold underline underline-offset-4">
            {me.ranked ? `${points(me.total)} points: see how` : "See your score"}
          </Link>
        </div>

        {me.optedOut ? (
          <p className="rounded-md border border-border-default bg-bg-surface px-3 py-2 text-body-sm text-text-secondary">
            You&rsquo;ve left the leaderboards. Your tier still shows on your profile.{" "}
            <Link href="/settings/privacy" className="font-semibold text-text-primary underline underline-offset-4">
              Show me again
            </Link>
          </p>
        ) : !me.ranked ? (
          <p className="rounded-md border border-border-default bg-bg-surface px-3 py-2 text-body-sm text-text-secondary">
            <span className="font-semibold text-text-primary">Not ranked yet.</span> Log a contribution on a venture and ask a teammate to confirm
            it; you&rsquo;re ranked from the next nightly run.
          </p>
        ) : null}

        <Ladder label="tiers reached" includeCurrent steps={tierLadderSteps(me.tier)} />
      </section>
    );
  }

  if (me.optedOut) {
    return (
      <p className="rounded-lg border border-border-default bg-bg-surface px-4 py-3 text-body-sm" data-testid="my-place">
        You&rsquo;ve left the leaderboards. Your tier still shows on your profile.{" "}
        <Link href="/settings/privacy" className="font-semibold underline underline-offset-4">
          Show me again
        </Link>
      </p>
    );
  }
  if (!me.ranked) {
    return (
      <p className="rounded-lg border border-border-default bg-bg-surface px-4 py-3 text-body-sm" data-testid="my-place">
        <span className="font-semibold">Not ranked yet.</span> Log a contribution on a venture and ask a teammate to confirm it; you&rsquo;re
        ranked from the next nightly run.{" "}
        <Link href="/me/score" className="underline underline-offset-4">
          Your score
        </Link>
      </p>
    );
  }
  const change = weeklyChangeLabel(me.weeklyChange);
  return (
    <section
      aria-label="Your place"
      className="flex flex-wrap items-center justify-between gap-3 rounded-lg border border-border-strong bg-bg-surface px-4 py-3"
      data-testid="my-place"
    >
      <div className="flex flex-wrap items-center gap-3">
        <p className="text-h3 tabular-nums">{me.rank ? `#${me.rank}` : "–"}</p>
        <p className="text-body-sm text-text-secondary">of {me.size} on this board</p>
        {me.tier ? <TierBadge tier={me.tier} /> : null}
        <p className="text-body-sm tabular-nums">
          <span aria-hidden>{change.text}</span>
          <span className="sr-only">{change.sr}</span>
        </p>
      </div>
      <Link href="/me/score" className="text-body-sm font-semibold underline underline-offset-4">
        {points(me.total)} points: see how
      </Link>
    </section>
  );
}
