import { MagnifyingGlass } from "@phosphor-icons/react/dist/ssr";
import type { Metadata, Route } from "next";
import Link from "next/link";
import { Suspense } from "react";
import { AddFriendButton } from "@/components/explore/add-friend-button";
import { ExploreControls } from "@/components/explore/explore-controls";
import { PeopleYouMayKnow } from "@/components/friends/people-you-may-know";
import { VentureCard } from "@/components/ventures/venture-card";
import { Avatar, EmptyState, Skeleton, SkillChip, TierBadge } from "@/components/ui";
import { cn } from "@/lib/cn";
import { EXPLORE_PAGE, listUniversities, searchPeople, searchVentures, type ExploreFilters, type PersonResult } from "@/lib/data/explore";
import { getPeopleYouMayKnow } from "@/lib/data/friends";
import { listTaxonomy } from "@/lib/data/skills";
import { getIdeas } from "@/lib/data/teach";
import { DIFFICULTY_LABELS } from "@/lib/teach/constants";
import { exploreHref, type ExploreState } from "@/lib/explore/href";

export const metadata: Metadata = { title: "Explore" };

const TABS = [
  { value: "people", label: "People" },
  { value: "projects", label: "Projects" },
  { value: "startups", label: "Startups" },
  { value: "ideas", label: "Project ideas" },
] as const;

const FRIENDSHIP_LABELS = { friends: "Friends", request_sent: "Request sent", request_received: "Wants to be friends" } as const;

/** /explore (PRD 5.10, screen spec 3.3): one search over people, projects and startups; the URL is the state. */
export default async function ExplorePage({ searchParams }: PageProps<"/explore">) {
  const sp = await searchParams;
  const one = (k: string) => (typeof sp[k] === "string" ? (sp[k] as string) : "");
  const tab = TABS.some((t) => t.value === one("tab")) ? (one("tab") as ExploreState["tab"]) : "people";
  const state: ExploreState = {
    q: one("q").slice(0, 100),
    tab,
    department: tab === "people" ? one("department").slice(0, 80) : "",
    batch: tab === "people" && /^(19|20)\d\d$/.test(one("batch")) ? one("batch") : "",
    skill: /^[a-z0-9][a-z0-9-]{0,39}$/.test(one("skill")) ? one("skill") : "",
    university: /^[a-z0-9]+(-[a-z0-9]+)*$/.test(one("university")) ? one("university") : "",
  };
  const from = Math.min(Math.max(Number.parseInt(one("from"), 10) || 0, 0), 200);
  const [universities, skills] = await Promise.all([listUniversities(), listTaxonomy()]);

  const hasPeopleFilters = Boolean(state.department || state.batch || state.skill || state.university);
  return (
    <main className="mx-auto flex w-full max-w-[760px] min-w-0 flex-col gap-6 px-[var(--page-gutter)] py-8">
      <div>
        <h1 className="font-display text-h1">Explore</h1>
        <p className="mt-1 text-body text-text-secondary">Find students, projects and startups across Pakistan&apos;s universities.</p>
      </div>
      <ExploreControls state={state} universities={universities} skills={skills.map((s) => ({ id: s.id, name: s.name }))} />
      <nav aria-label="Result type" className="max-w-full border-b border-border-default">
        <ul className="-mb-px flex flex-wrap gap-1">
          {TABS.map((t) => (
            <li key={t.value}>
              <Link
                href={exploreHref(state, { tab: t.value })}
                aria-current={tab === t.value ? "page" : undefined}
                className={cn(
                  "inline-flex min-h-11 items-center border-b-2 px-3 py-2 text-body font-semibold whitespace-nowrap",
                  tab === t.value ? "border-primary text-text-primary" : "border-transparent text-text-secondary hover:text-text-primary",
                )}
              >
                {t.label}
              </Link>
            </li>
          ))}
        </ul>
      </nav>
      {tab === "people" && !state.q && !hasPeopleFilters && from === 0 ? (
        <Suspense fallback={<Skeleton className="h-32 w-full" />}>
          <Suggestions />
        </Suspense>
      ) : null}
      <Suspense key={JSON.stringify({ ...state, from })} fallback={<ResultsSkeleton />}>
        <Results state={state} filters={{ q: state.q, department: state.department || null, batch: state.batch ? Number(state.batch) : null, skill: state.skill || null, university: state.university || null, from }} />
      </Suspense>
    </main>
  );
}

/** People you may know (PRD 5.34) above the people results, before any search. */
async function Suggestions() {
  return <PeopleYouMayKnow initial={await getPeopleYouMayKnow(4)} />;
}

/** Project ideas from teachers (PRD 5.21): open ones at the viewer's university and global ones, newest first. */
async function IdeasResults({ state }: { state: ExploreState }) {
  const q = state.q.trim().toLowerCase();
  const all = await getIdeas({ skill: state.skill || undefined });
  const ideas = q ? all.filter((i) => `${i.title} ${i.brief} ${i.courseLabel ?? ""}`.toLowerCase().includes(q)) : all;
  if (!ideas.length) {
    return (
      <EmptyState
        icon={<MagnifyingGlass aria-hidden className="size-8" />}
        title="No project ideas"
        description="Teachers at your university post ideas here. Start a venture from one and its teacher is invited to supervise."
      />
    );
  }
  return (
    <ul className="flex flex-col gap-3" data-testid="idea-results">
      {ideas.map((i) => (
        <li key={i.id}>
          <Link href={`/ideas/${i.id}` as Route} className="flex flex-col gap-2 rounded-lg border border-border-default bg-bg-surface p-4 hover:bg-bg-subtle">
            <span className="text-h4">{i.title}</span>
            <span className="text-body-sm text-text-secondary">
              {i.teacherName} · {i.teacherLine}
              {i.formerFaculty ? " (former faculty)" : ""} · {DIFFICULTY_LABELS[i.difficulty]} · teams of {i.teamSize} · {i.durationWeeks} weeks
              {i.deadlineLabel ? ` · until ${i.deadlineLabel}` : ""}
            </span>
            <span className="flex flex-wrap gap-1">
              {i.skills.map((s) => (
                <SkillChip key={s.id} name={s.name} />
              ))}
            </span>
          </Link>
        </li>
      ))}
    </ul>
  );
}

async function Results({ state, filters }: { state: ExploreState; filters: ExploreFilters }) {
  if (state.tab === "ideas") return <IdeasResults state={state} />;
  const filtered = Boolean(state.department || state.batch || state.skill || state.university);
  if (state.tab === "people" && filters.q.trim().length < 2 && !filtered) {
    return (
      <EmptyState
        icon={<MagnifyingGlass aria-hidden className="size-8" />}
        title="Search for someone"
        description="Type at least 2 letters of a name, or pick a department, batch, skill or university filter."
      />
    );
  }
  const outcome =
    state.tab === "people"
      ? { kind: "people" as const, ...(await searchPeople(filters)) }
      : { kind: "ventures" as const, ...(await searchVentures(state.tab === "startups" ? "startup" : "project", filters)) };
  if (!outcome.ok) {
    return (
      <p role="alert" className="rounded-md bg-bg-subtle px-4 py-3 text-body-sm">
        You&apos;re searching very fast. Wait a moment and try again.
      </p>
    );
  }
  if (!outcome.rows.length) {
    return (
      <EmptyState
        icon={<MagnifyingGlass aria-hidden className="size-8" />}
        title={filters.from ? "No more results" : "No results"}
        description={filtered ? "Try clearing the filters." : "Try other words, or part of a name."}
        action={
          filtered ? (
            <Link href={exploreHref(state, { department: "", batch: "", skill: "", university: "" })} className="text-body-sm font-semibold underline underline-offset-4">
              Clear filters
            </Link>
          ) : undefined
        }
      />
    );
  }
  const next = outcome.rows.length === EXPLORE_PAGE && filters.from + EXPLORE_PAGE <= 200;
  const nextHref = `${exploreHref(state)}${exploreHref(state).includes("?") ? "&" : "?"}from=${filters.from + EXPLORE_PAGE}` as Route;
  return (
    <div className="flex flex-col gap-4">
      {outcome.kind === "people" ? (
        <ul className="divide-y divide-border-muted overflow-hidden rounded-lg border border-border-default bg-bg-surface" data-testid="people-results">
          {outcome.rows.map((p) => (
            <PersonRow key={p.userId} person={p} />
          ))}
        </ul>
      ) : (
        <ul className="flex flex-col gap-3" data-testid="venture-results">
          {outcome.rows.map((v) => (
            <li key={v.id}>
              <VentureCard venture={v} />
            </li>
          ))}
        </ul>
      )}
      {next ? (
        <Link href={nextHref} className="self-center text-body-sm font-semibold underline underline-offset-4">
          Next {EXPLORE_PAGE}
        </Link>
      ) : null}
    </div>
  );
}

function PersonRow({ person: p }: { person: PersonResult }) {
  const meta = [p.department, p.batch ? `Batch of ${p.batch}` : null, p.university].filter(Boolean).join(" · ");
  return (
    <li className="flex flex-wrap items-center gap-3 px-4 py-3 sm:flex-nowrap" data-testid="person-result">
      <Avatar name={p.name} src={p.avatarUrl} size="md" />
      <div className="min-w-0 flex-1">
        <span className="flex flex-wrap items-center gap-x-2 gap-y-1">
          <Link href={`/profile/${p.username}` as Route} className="text-body font-semibold underline-offset-4 hover:underline">
            {p.name}
          </Link>
          {p.tier ? <TierBadge tier={p.tier} /> : null}
        </span>
        <p className="truncate text-caption text-text-secondary">
          @{p.username}
          {meta ? ` · ${meta}` : ""}
        </p>
        {p.skills.length ? (
          <ul className="mt-1 flex flex-wrap gap-1" aria-label="Skills">
            {p.skills.map((s) => (
              <li key={s}>
                <SkillChip name={s} />
              </li>
            ))}
          </ul>
        ) : null}
      </div>
      <div className="shrink-0" data-testid="friendship">
        {p.friendship === "none" ? (
          <AddFriendButton username={p.username} name={p.name} />
        ) : p.friendship === "request_received" ? (
          <Link href="/friends" className="text-caption font-semibold underline underline-offset-4">
            {FRIENDSHIP_LABELS.request_received}
          </Link>
        ) : (
          <span className="text-caption font-semibold text-text-secondary">{FRIENDSHIP_LABELS[p.friendship]}</span>
        )}
      </div>
    </li>
  );
}

function ResultsSkeleton() {
  return (
    <div className="flex flex-col gap-3" aria-busy="true" aria-label="Loading results">
      {Array.from({ length: 4 }, (_, i) => (
        <Skeleton key={i} className="h-16 w-full" />
      ))}
    </div>
  );
}
