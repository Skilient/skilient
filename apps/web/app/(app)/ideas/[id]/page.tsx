import { ArrowSquareOut } from "@phosphor-icons/react/dist/ssr";
import type { Metadata, Route } from "next";
import Link from "next/link";
import { notFound } from "next/navigation";
import { IdeaComments } from "@/components/ideas/idea-comments";
import { IdeaStatusButton } from "@/components/ideas/idea-status-button";
import { IdeaVote } from "@/components/ideas/idea-vote";
import { ReportButton } from "@/components/reports/report-button";
import { Badge, Button, SkillChip } from "@/components/ui";
import { getCurrentUser } from "@/lib/auth/current-user";
import { getIdea } from "@/lib/data/ideas";
import { viewerId } from "@/lib/services/server";

export const metadata: Metadata = { title: "Project idea", robots: { index: false, follow: false } };

/** /ideas/[id] (December 2026 rework, part 4; scope section 6): global student idea detail, votes, teams & comments. */
export default async function IdeaPage({ params }: PageProps<"/ideas/[id]">) {
  const { id } = await params;
  const [idea, user, me] = await Promise.all([getIdea(id), getCurrentUser(), viewerId()]);
  if (!idea) notFound();
  const student = user?.role === "student";
  const isAuthor = me === idea.authorId;

  return (
    <main className="mx-auto flex max-w-[720px] flex-col gap-6 px-[var(--page-gutter)] py-8" data-testid="idea-detail">
      <div className="flex items-start gap-4">
        <IdeaVote ideaId={idea.id} initialScore={idea.score} initialVote={idea.myVote} isOwn={isAuthor} />
        <div className="flex min-w-0 flex-1 flex-col gap-2">
          <Link href="/ideas" className="text-body-sm text-text-secondary underline underline-offset-4">
            Project ideas
          </Link>
          <h1 className="font-display text-h1">{idea.title}</h1>
          <p className="text-body-sm text-text-secondary">
            Idea by{" "}
            {idea.authorUsername ? (
              <Link href={`/profile/${idea.authorUsername}` as Route} className="font-semibold text-text-primary underline-offset-4 hover:underline">
                {idea.authorName}
              </Link>
            ) : (
              <span className="font-semibold text-text-primary">{idea.authorName}</span>
            )}
            {idea.university ? ` · ${idea.university}` : ""}
            {idea.timeLabel ? ` · ${idea.timeLabel}` : ""}
          </p>
          <div className="flex flex-wrap items-center gap-2">
            <Badge tone={idea.isOpen ? "success" : "neutral"}>{idea.isOpen ? "Open" : "Closed"}</Badge>
            <Badge tone="neutral">Team of {idea.teamSize}</Badge>
            {idea.teams > 0 ? (
              <Badge tone="info">
                {idea.teams} {idea.teams === 1 ? "team" : "teams"} building this
              </Badge>
            ) : null}
          </div>
        </div>
      </div>

      <section className="neu-card flex flex-col gap-4 p-5">
        <p className="text-body whitespace-pre-line break-words">{idea.problem}</p>
        {idea.link ? (
          <a
            href={idea.link}
            target="_blank"
            rel="noopener noreferrer nofollow ugc"
            className="inline-flex items-center gap-1.5 text-body-sm font-semibold underline underline-offset-4"
          >
            Reference link
            <ArrowSquareOut aria-hidden weight="bold" className="size-4" />
          </a>
        ) : null}
        {idea.skills.length ? (
          <div className="flex flex-wrap gap-1.5">
            {idea.skills.map((s) => (
              <SkillChip key={s.id} name={s.name} />
            ))}
          </div>
        ) : null}
        <div className="flex flex-wrap items-center gap-3 border-t border-border-muted pt-4">
          {student && idea.isOpen ? (
            <Button asChild>
              <Link href={`/ventures/new?idea=${idea.id}` as Route} data-testid="start-venture-from-idea">
                Start a venture from this idea
              </Link>
            </Button>
          ) : student ? (
            <p className="text-body-sm text-text-secondary">This idea is closed.</p>
          ) : null}
          {isAuthor ? <IdeaStatusButton ideaId={idea.id} status={idea.status} /> : null}
          {!isAuthor ? <ReportButton targetType="idea" targetId={idea.id} compact className="ml-auto" /> : null}
        </div>
      </section>

      {idea.ventures.length ? (
        <section className="neu-card flex flex-col gap-3 p-5" aria-labelledby="idea-teams-h">
          <h2 id="idea-teams-h" className="text-h4">
            {idea.ventures.length} {idea.ventures.length === 1 ? "team" : "teams"} building this
          </h2>
          <ul className="flex flex-col gap-2">
            {idea.ventures.map((v) => (
              <li key={v.ventureId} className="flex items-center justify-between gap-2 text-body-sm">
                <Link href={`/ventures/${v.ventureId}` as Route} className="font-semibold underline-offset-4 hover:underline">
                  {v.title}
                </Link>
                <Badge tone="neutral">{v.status.replace("_", " ")}</Badge>
              </li>
            ))}
          </ul>
        </section>
      ) : null}

      <IdeaComments ideaId={idea.id} ideaAuthorId={idea.authorId} viewerId={me} comments={idea.comments} />
    </main>
  );
}
