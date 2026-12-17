import { Newspaper } from "@phosphor-icons/react/dist/ssr";
import type { Metadata, Route } from "next";
import Link from "next/link";
import { redirect } from "next/navigation";
import { Fragment, Suspense } from "react";
import { ProgressCard } from "@/components/home/progress-card";
import { ProgressChip } from "@/components/home/progress-chip";
import { Composer } from "@/components/posts/composer";
import { getMyOfficerSocieties } from "@/lib/data/societies";
import { FeedList } from "@/components/posts/feed-list";
import { FollowedUpdates } from "@/components/posts/followed-updates";
import { NewPostsPill } from "@/components/posts/new-posts-pill";
import { PostCard } from "@/components/posts/post-card";
import { LeaderboardPreviewCard } from "@/components/ranking/leaderboard-preview-card";
import { Button, EmptyState } from "@/components/ui";
import { getCurrentUser } from "@/lib/auth/current-user";
import { getProgressCard, type ProgressCard as ProgressCardData } from "@/lib/data/portal";
import { getLeaderboard, getLeaderboardMe, type BoardMe, type BoardRow } from "@/lib/data/ranking";
import { QuestionsCard } from "@/components/uni/questions-card";
import { getMyEcosphere, getMyUniQuestions } from "@/lib/data/uni";
import { FEED_FILTERS, getFeed, getFollowedUpdates, getInvitableVentures, getPinnedAnnouncement, getPinnedUniversityAnnouncement, type FeedFilter, type FeedScope } from "@/lib/data/posts";
import { feedAudienceNote, feedEmptyState } from "@/lib/posts/feed-empty";
import { identity } from "@/lib/services/identity";
import { people } from "@/lib/services/people";
import { viewerClaims } from "@/lib/services/server";
import { cn } from "@/lib/cn";

export const metadata: Metadata = { title: "Home" };

/** Staff on a two-factor session: only they see the announcement type in the composer (content decides on create). */
async function isStaff(): Promise<boolean> {
  const claims = await viewerClaims();
  if (!claims || claims.aal !== "aal2") return false;
  const r = await (await identity()).staffRolesOf({ userIds: [claims.sub] }).catch(() => null);
  return (r?.users[0]?.roles.length ?? 0) > 0;
}

const TABS: { key: FeedScope; shortLabel: string; srSuffix: string }[] = [
  { key: "university", shortLabel: "University", srSuffix: " Feed" },
  { key: "global", shortLabel: "Global", srSuffix: " Feed" },
];
const FILTER_LABELS: Record<FeedFilter, string> = {
  all: "All",
  ventures: "Ventures",
  events: "Events",
  societies: "Societies",
  announcements: "Announcements",
  shipped: "Shipped",
};

function href(tab: FeedScope, filter: FeedFilter): Route {
  const q = new URLSearchParams();
  if (tab !== "university") q.set("tab", tab);
  if (filter !== "all") q.set("filter", filter);
  const s = q.toString();
  return (s ? `/feed?${s}` : "/feed") as Route;
}

/** Streamed mobile progress bar: never blocks initial paint of feed posts (UX-152). */
async function FeedProgressChip({ cardPromise }: { cardPromise: Promise<ProgressCardData> }) {
  const card = await cardPromise;
  if (card.dismissed) return null;
  return (
    <div className="min-[1244px]:hidden">
      <ProgressChip tier={card.tier} next={card.action.title} todo={card.todo.total}>
        <ProgressCard card={card} variant="sheet" />
      </ProgressChip>
    </div>
  );
}

/** Streamed leaderboard preview inside the aside so ProgressCard never waits on ranking RPCs. */
async function FeedLeaderboardAside({
  leaderboardPromise,
  universityName,
}: {
  leaderboardPromise: Promise<{ rows: BoardRow[]; me: BoardMe } | null>;
  universityName: string | null;
}) {
  const leaderboard = await leaderboardPromise;
  if (!leaderboard) return null;
  return <LeaderboardPreviewCard rows={leaderboard.rows} me={leaderboard.me} universityName={universityName} />;
}

/** Streamed desktop progress + leaderboard column: shares the same in-flight requests without blocking LCP (UX-152). */
async function FeedProgressAside({
  cardPromise,
  leaderboardPromise,
  universityName,
}: {
  cardPromise: Promise<ProgressCardData>;
  leaderboardPromise: Promise<{ rows: BoardRow[]; me: BoardMe } | null>;
  universityName: string | null;
}) {
  const card = await cardPromise;
  if (card.dismissed) {
    const leaderboard = await leaderboardPromise;
    if (!leaderboard) return null;
    return (
      <aside
        aria-label="Your progress"
        className="sticky top-0 -mx-3 hidden max-h-dvh w-[344px] shrink-0 self-start overflow-y-auto px-3 py-8 min-[1244px]:block"
      >
        <div className="flex flex-col gap-4">
          <LeaderboardPreviewCard rows={leaderboard.rows} me={leaderboard.me} universityName={universityName} />
        </div>
      </aside>
    );
  }
  return (
    <aside
      aria-label="Your progress"
      className="sticky top-0 -mx-3 hidden max-h-dvh w-[344px] shrink-0 self-start overflow-y-auto px-3 py-8 min-[1244px]:block"
    >
      <div className="flex flex-col gap-4">
        <ProgressCard card={card} />
        <Suspense fallback={null}>
          <FeedLeaderboardAside leaderboardPromise={leaderboardPromise} universityName={universityName} />
        </Suspense>
      </div>
    </aside>
  );
}

/** Streamed composer wrapper: keeps ventures, staff, and officer-society lookups off the feed LCP path (UX-152). */
async function FeedComposer({
  userId,
  defaultAudience,
  graduate,
  dataPromise,
}: {
  userId: string;
  defaultAudience: "university" | "global";
  graduate: boolean;
  dataPromise: Promise<
    [
      Awaited<ReturnType<typeof getInvitableVentures>>,
      boolean,
      Awaited<ReturnType<typeof getMyOfficerSocieties>>,
    ]
  >;
}) {
  const [ventures, staff, societies] = await dataPromise;
  return (
    <Composer
      userId={userId}
      defaultAudience={defaultAudience}
      ventures={ventures}
      isStaff={staff}
      graduate={graduate}
      societies={societies.map((x) => ({ id: x.id, name: x.name, slug: x.slug }))}
    />
  );
}

/** Streamed university questions card: non-blocking secondary banner (UX-152). */
async function FeedQuestions({
  university,
  questionsPromise,
}: {
  university: string;
  questionsPromise: Promise<[Awaited<ReturnType<typeof getMyUniQuestions>>, boolean]>;
}) {
  const [questions, dismissed] = await questionsPromise;
  const unanswered = questions.some((q) => q.answer === null);
  if (questions.length === 0 || !unanswered || dismissed) return null;
  return <QuestionsCard university={university} questions={questions} />;
}

/** Streamed followed-venture updates footer (UX-152). */
async function FeedFollowedUpdates({ updatesPromise }: { updatesPromise: Promise<Awaited<ReturnType<typeof getFollowedUpdates>>> }) {
  const updates = await updatesPromise;
  return <FollowedUpdates updates={updates} />;
}

/**
 * Home (screen spec 3.13, UX-087, UX-152): University Feed / Global Feed, filter chips, composer,
 * the pinned announcement, the ranked feed (PRD 5.28), then updates from ventures you follow.
 * Non-critical panels (progress card, composer options, university questions, followed updates)
 * stream inside Suspense boundaries so feed posts paint immediately.
 */
export default async function FeedPage({ searchParams }: PageProps<"/feed">) {
  const user = await getCurrentUser();
  if (!user) redirect("/signin");
  const sp = await searchParams;
  const requestedTab: FeedScope = sp.tab === "global" ? "global" : "university";
  const filter: FeedFilter = FEED_FILTERS.includes(sp.filter as FeedFilter) ? (sp.filter as FeedFilter) : "all";

  // Start secondary reads in parallel without blocking the critical feed paint (UX-152).
  const cardPromise = getProgressCard(user.id);
  const leaderboardPromise: Promise<{ rows: BoardRow[]; me: BoardMe } | null> = Promise.all([
    getLeaderboard({ scope: "university", department: null, batch: null, after: 0 }).then((r) => r.slice(0, 5)),
    getLeaderboardMe({ scope: "university", department: null, batch: null, after: 0 }),
  ])
    .then(([rows, me]) => ({ rows, me }))
    .catch(() => null);
  const composerDataPromise = Promise.all([getInvitableVentures(user.id), isStaff(), getMyOfficerSocieties()]);
  const questionsPromise: Promise<[Awaited<ReturnType<typeof getMyUniQuestions>>, boolean]> = Promise.all([
    getMyUniQuestions().catch(() => []),
    people()
      .then((p) => p.learnState({ tour: "student" }))
      .then((s) => s.ui.some((u) => u.key === "uni_questions_dismissed" && u.valueJson === "true"))
      .catch(() => false),
  ]);
  const updatesPromise = filter === "all" ? getFollowedUpdates() : Promise.resolve([]);

  // Critical path: feed posts + ecosphere toggle + pinned announcements fetched in parallel.
  const [eco, initialPage, pinned, uniPinned] = await Promise.all([
    getMyEcosphere().catch(() => null),
    getFeed(requestedTab, filter),
    filter === "all" || filter === "announcements" ? getPinnedAnnouncement() : Promise.resolve(null),
    filter === "all" || filter === "announcements" ? getPinnedUniversityAnnouncement() : Promise.resolve(null),
  ]);
  const feedOn = eco?.modules.feed !== false;
  const tab: FeedScope = requestedTab === "global" || !feedOn ? "global" : "university";
  const page = tab === requestedTab ? initialPage : await getFeed(tab, filter);
  const emptyCopy = feedEmptyState(tab, filter);
  const visibleTabs = TABS.filter((t) => feedOn || t.key !== "university");

  return (
    // "Your progress" is a column beside the feed from 1244 px (960 px of page once the sidebar
    // has taken its width), and a compact chip above the feed below that (2026-11-15, UX-087).
    <div className="mx-auto flex w-full max-w-[1112px] min-w-0 justify-center gap-8 px-[var(--page-gutter)]">
      <main id="main-content" tabIndex={-1} className="flex w-full max-w-[680px] min-w-0 flex-col gap-3 py-3 md:gap-5 md:py-8">
        <h1 className="sr-only">Home</h1>
        <nav aria-label="Feeds" data-tour="feed-tabs" className="flex min-w-0 flex-col items-center gap-1">
          <div className="flex items-center justify-center gap-3">
            {visibleTabs.map((t, index) => {
              const active = tab === t.key;
              return (
                <Fragment key={t.key}>
                  {index > 0 ? (
                    <span aria-hidden="true" className="select-none text-text-muted/60">
                      ·
                    </span>
                  ) : null}
                  <Link
                    href={href(t.key, "all")}
                    aria-current={active ? "page" : undefined}
                    className={cn(
                      "relative inline-flex min-h-9 items-center px-1.5 py-1 text-body-sm transition-colors duration-150",
                      active ? "font-semibold text-text-primary" : "font-medium text-text-secondary hover:text-text-primary",
                    )}
                  >
                    <span>
                      {t.shortLabel}
                      <span className="sr-only">{t.srSuffix}</span>
                    </span>
                    {active ? (
                      <span
                        aria-hidden="true"
                        className="pointer-events-none absolute right-2 bottom-0 left-2 h-[2px] rounded-full bg-[var(--selected-solid)]"
                      />
                    ) : null}
                  </Link>
                </Fragment>
              );
            })}
          </div>
          <p className="text-center text-[0.75rem] text-text-secondary" data-testid="feed-audience-note">
            {feedAudienceNote(tab)}
          </p>
        </nav>

        {/* No room for the column: one compact row that opens the same card in a sheet. */}
        <Suspense fallback={null}>
          <FeedProgressChip cardPromise={cardPromise} />
        </Suspense>

        <Suspense fallback={null}>
          <FeedQuestions university={eco?.name ?? "Your university"} questionsPromise={questionsPromise} />
        </Suspense>

        <Suspense fallback={<div aria-hidden className="h-[58px] rounded-lg border border-border-default bg-bg-surface sm:h-[68px]" data-testid="composer-placeholder" />}>
          <FeedComposer
            userId={user.id}
            defaultAudience={user.status === "graduate" ? "global" : tab}
            graduate={user.status === "graduate"}
            dataPromise={composerDataPromise}
          />
        </Suspense>

        <nav aria-label="Filter posts" className="min-w-0">
          <ul className="-mx-2 flex gap-2 overflow-x-auto px-2 pt-0.5 pb-1 md:pt-1 md:pb-2">
            {FEED_FILTERS.map((f) => (
              <li key={f} className="shrink-0">
                <Link
                  href={href(tab, f)}
                  aria-current={filter === f ? "true" : undefined}
                  className={cn(
                    "inline-flex min-h-9 items-center rounded-full px-3.5 py-1 text-body-sm font-semibold whitespace-nowrap transition-all duration-[150ms] ease-out sm:min-h-10 sm:px-4 sm:py-1.5",
                    filter === f ? "glass-pill-selected" : "glass-pill-unselected",
                  )}
                >
                  {FILTER_LABELS[f]}
                </Link>
              </li>
            ))}
          </ul>
          {filter !== "all" ? (
            <div className="mt-1 flex flex-wrap items-center gap-2 text-caption text-text-secondary" data-testid="active-filter-bar">
              <span>
                Filtered by <strong className="font-semibold text-text-primary">{FILTER_LABELS[filter]}</strong> in {tab === "university" ? "University Feed" : "Global Feed"}
              </span>
              <Link
                href={href(tab, "all")}
                className="glass-pill-unselected inline-flex min-h-7 items-center rounded-full px-2.5 py-0.5 font-semibold"
                data-testid="clear-filter-pill"
              >
                Clear filter
              </Link>
            </div>
          ) : null}
        </nav>

        <NewPostsPill userId={user.id} scope={tab} universityId={user.universityId} />

        {uniPinned ? <PostCard post={uniPinned} priority /> : null}
        {pinned ? <PostCard post={pinned} priority={!uniPinned} /> : null}

        <FeedList
          key={`${tab}-${filter}`}
          initial={page.posts}
          cursor={page.cursor}
          scope={tab}
          filter={filter}
          footer={
            <Suspense fallback={null}>
              <FeedFollowedUpdates updatesPromise={updatesPromise} />
            </Suspense>
          }
          empty={
            <EmptyState
              object={filter === "all" ? "campus" : undefined}
              icon={<Newspaper aria-hidden className="size-8" />}
              title={emptyCopy.title}
              description={emptyCopy.description}
              action={
                <Button asChild variant="secondary">
                  <Link href={emptyCopy.ctaHref}>{emptyCopy.ctaLabel}</Link>
                </Button>
              }
            />
          }
        />
      </main>
      <Suspense fallback={null}>
        <FeedProgressAside
          cardPromise={cardPromise}
          leaderboardPromise={leaderboardPromise}
          universityName={user.universityName ?? eco?.name ?? null}
        />
      </Suspense>
    </div>
  );
}
