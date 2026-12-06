import { Newspaper } from "@phosphor-icons/react/dist/ssr";
import type { Metadata, Route } from "next";
import Link from "next/link";
import { redirect } from "next/navigation";
import { ProgressCard } from "@/components/home/progress-card";
import { ProgressChip } from "@/components/home/progress-chip";
import { Composer } from "@/components/posts/composer";
import { getMyOfficerSocieties } from "@/lib/data/societies";
import { FeedList } from "@/components/posts/feed-list";
import { FollowedUpdates } from "@/components/posts/followed-updates";
import { NewPostsPill } from "@/components/posts/new-posts-pill";
import { PostCard } from "@/components/posts/post-card";
import { Button, EmptyState } from "@/components/ui";
import { getCurrentUser } from "@/lib/auth/current-user";
import { getProgressCard } from "@/lib/data/portal";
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

const TABS: { key: FeedScope; label: string }[] = [
  { key: "university", label: "University Feed" },
  { key: "global", label: "Global Feed" },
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

/**
 * Home (screen spec 3.13): University Feed / Global Feed, filter chips, composer, the pinned
 * announcement, the ranked feed (PRD 5.28), then updates from ventures you follow. "Your progress"
 * is a column on the right (a chip that opens a sheet on narrow screens), not part of the feed.
 */
export default async function FeedPage({ searchParams }: PageProps<"/feed">) {
  const user = await getCurrentUser();
  if (!user) redirect("/signin");
  const sp = await searchParams;
  // The university may turn its University Feed off (PRD 5.23): then only Global shows.
  const eco = await getMyEcosphere().catch(() => null);
  const feedOn = eco?.modules.feed !== false;
  const tab: FeedScope = sp.tab === "global" || !feedOn ? "global" : "university";
  const filter: FeedFilter = FEED_FILTERS.includes(sp.filter as FeedFilter) ? (sp.filter as FeedFilter) : "all";

  const [page, pinned, updates, ventures, staff, card, uniPinned, questions, questionsDismissed, societies] = await Promise.all([
    getFeed(tab, filter),
    filter === "all" || filter === "announcements" ? getPinnedAnnouncement() : Promise.resolve(null),
    filter === "all" ? getFollowedUpdates() : Promise.resolve([]),
    getInvitableVentures(user.id),
    isStaff(),
    getProgressCard(user.id),
    filter === "all" || filter === "announcements" ? getPinnedUniversityAnnouncement() : Promise.resolve(null),
    getMyUniQuestions().catch(() => []),
    // The reader's own dismissal of the university's questions card (people's learning state).
    (await people())
      .learnState({ tour: "student" })
      .then((s) => s.ui.some((u) => u.key === "uni_questions_dismissed" && u.valueJson === "true"))
      .catch(() => false),
    getMyOfficerSocieties(),
  ]);
  const unanswered = questions.some((q) => q.answer === null);
  const showProgress = !card.dismissed;

  return (
    // "Your progress" is a column beside the feed from 1244 px (960 px of page once the sidebar
    // has taken its 284), and a chip above the feed below that (2026-11-15).
    <div className="mx-auto flex w-full max-w-[1112px] justify-center gap-8 px-[var(--page-gutter)]">
      <main id="main-content" tabIndex={-1} className="flex w-full max-w-[680px] min-w-0 flex-col gap-5 py-8">
        <h1 className="sr-only">Home</h1>
        <nav aria-label="Feeds" data-tour="feed-tabs">
          <div className="neu-track">
            {TABS.filter((t) => feedOn || t.key !== "university").map((t) => (
              <Link key={t.key} href={href(t.key, "all")} aria-current={tab === t.key ? "page" : undefined}>
                {t.label}
              </Link>
            ))}
          </div>
          <p className="mt-1.5 text-caption text-text-secondary" data-testid="feed-audience-note">
            {feedAudienceNote(tab)}
          </p>
        </nav>

        {/* No room for the column: one row that opens the same card in a sheet. */}
        {showProgress ? (
          <div className="min-[1244px]:hidden">
            <ProgressChip tier={card.tier} next={card.action.title} todo={card.todo.total}>
              <ProgressCard card={card} variant="sheet" />
            </ProgressChip>
          </div>
        ) : null}

        {questions.length > 0 && unanswered && !questionsDismissed ? <QuestionsCard university={eco?.name ?? "Your university"} questions={questions} /> : null}

        <Composer
          userId={user.id}
          defaultAudience={user.status === "graduate" ? "global" : tab}
          ventures={ventures}
          isStaff={staff}
          graduate={user.status === "graduate"}
          societies={societies.map((x) => ({ id: x.id, name: x.name, slug: x.slug }))}
        />

        <nav aria-label="Filter posts">
          <ul className="-mx-2 flex gap-2 overflow-x-auto px-2 pt-1 pb-2">
            {FEED_FILTERS.map((f) => (
              <li key={f}>
                <Link
                  href={href(tab, f)}
                  aria-current={filter === f ? "true" : undefined}
                  className={cn(
                    "inline-flex h-10 items-center rounded-full px-4 text-body-sm font-semibold whitespace-nowrap transition-shadow duration-[140ms] ease-out",
                    filter === f ? "bg-bg-surface text-text-primary shadow-[var(--pressed-s)]" : "text-text-secondary shadow-[var(--raised-s)] hover:text-text-primary",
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
                className="inline-flex min-h-7 items-center rounded-full border border-border-default bg-bg-surface px-2.5 font-semibold text-text-primary hover:border-border-strong"
                data-testid="clear-filter-pill"
              >
                Clear filter
              </Link>
            </div>
          ) : null}
        </nav>

        <NewPostsPill userId={user.id} scope={tab} universityId={user.universityId} />

        {uniPinned ? <PostCard post={uniPinned} /> : null}
        {pinned ? <PostCard post={pinned} /> : null}

        {(() => {
          const emptyCopy = feedEmptyState(tab, filter);
          return (
            <FeedList
              key={`${tab}-${filter}`}
              initial={page.posts}
              cursor={page.cursor}
              scope={tab}
              filter={filter}
              footer={<FollowedUpdates updates={updates} />}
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
          );
        })()}
      </main>
      {showProgress ? (
        <aside
          aria-label="Your progress"
          className="sticky top-0 -mx-3 hidden max-h-dvh w-[344px] shrink-0 self-start overflow-y-auto px-3 py-8 min-[1244px]:block"
        >
          <ProgressCard card={card} />
        </aside>
      ) : null}
    </div>
  );
}
