import type { Metadata, Route } from "next";
import Link from "next/link";
import { IdeaCard } from "@/components/ideas/idea-card";
import { PostIdeaForm } from "@/components/ideas/post-idea-form";
import { EmptyState } from "@/components/ui";
import { getCurrentUser } from "@/lib/auth/current-user";
import { getIdeas, type IdeaSort } from "@/lib/data/ideas";
import { listTaxonomy } from "@/lib/data/skills";
import { viewerId } from "@/lib/services/server";
import { cn } from "@/lib/cn";

export const metadata: Metadata = { title: "Project ideas", robots: { index: false, follow: false } };

const SORTS: { value: IdeaSort; label: string }[] = [
  { value: "top_week", label: "Top this week" },
  { value: "top_all", label: "Top all time" },
  { value: "new", label: "New" },
];

/** /ideas (December 2026 rework, part 4; scope section 6): global student project ideas, signed-in only. */
export default async function IdeasPage({ searchParams }: PageProps<"/ideas">) {
  const sp = await searchParams;
  const sort: IdeaSort = SORTS.some((s) => s.value === sp.sort) ? (sp.sort as IdeaSort) : "top_week";
  const [ideas, skills, user, me] = await Promise.all([
    getIdeas({ sort }),
    listTaxonomy(),
    getCurrentUser(),
    viewerId(),
  ]);
  const student = user?.role === "student";

  return (
    <main className="mx-auto flex w-full max-w-[760px] flex-col gap-6 px-[var(--page-gutter)] py-8" data-testid="ideas-page">
      <div className="flex flex-wrap items-start justify-between gap-4">
        <div>
          <h1 className="font-display text-h1">Project ideas</h1>
          <p className="mt-1 text-body text-text-secondary">
            Global ideas from students across every university on Skilient. Vote on what&apos;s worth building, or start a venture from any open idea.
          </p>
        </div>
        {student ? <PostIdeaForm skills={skills.map((s) => ({ id: s.id, name: s.name }))} /> : null}
      </div>

      <nav aria-label="Sort project ideas" className="border-b border-border-default">
        <ul className="-mb-px flex gap-1">
          {SORTS.map((s) => (
            <li key={s.value}>
              <Link
                href={(s.value === "top_week" ? "/ideas" : `/ideas?sort=${s.value}`) as Route}
                aria-current={sort === s.value ? "page" : undefined}
                className={cn(
                  "inline-flex min-h-[44px] items-center border-b-2 px-3 py-2 text-body font-semibold whitespace-nowrap",
                  sort === s.value ? "border-primary text-text-primary" : "border-transparent text-text-secondary hover:text-text-primary",
                )}
              >
                {s.label}
              </Link>
            </li>
          ))}
        </ul>
      </nav>

      {ideas.length === 0 ? (
        <EmptyState
          title="No project ideas yet"
          description="Post a problem worth solving and see who across Pakistan's universities wants to build it with you."
        />
      ) : (
        <ul className="flex flex-col gap-3" data-testid="ideas-list">
          {ideas.map((idea) => (
            <li key={idea.id}>
              <IdeaCard idea={idea} viewerId={me} />
            </li>
          ))}
        </ul>
      )}
    </main>
  );
}
