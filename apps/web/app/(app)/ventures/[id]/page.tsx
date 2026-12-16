import { ArrowSquareOut } from "@phosphor-icons/react/dist/ssr";
import type { Route } from "next";
import Link from "next/link";
import { formatRoleAvailability } from "@/components/ventures/role-availability";
import { Badge, SkillChip } from "@/components/ui";
import { getIdea } from "@/lib/data/ideas";
import { getVenture } from "@/lib/data/ventures";

function Section({ title, children }: { title: string; children: React.ReactNode }) {
  return (
    <section className="glass-panel flex flex-col gap-4 p-5 sm:p-6">
      <h2 className="text-h4">{title}</h2>
      {children}
    </section>
  );
}

/** About tab (PRD 5.28): description, skills, open roles, startup details, applicant questions. */
export default async function VentureAboutPage({ params }: PageProps<"/ventures/[id]">) {
  const { id } = await params;
  const v = await getVenture(id);
  if (!v || v.viewer.byLinkOnly) return null;
  const open = v.status === "recruiting" || v.status === "in_progress";
  const sourceIdea = v.ideaId ? await getIdea(v.ideaId).catch(() => null) : null;

  return (
    <div className="flex flex-col gap-5">
      <section aria-labelledby="venture-overview" className="glass-panel flex flex-col gap-4 p-5 sm:p-6">
        <h2 id="venture-overview" className="text-h4">
          Overview
        </h2>
        {sourceIdea ? (
          <p className="text-body-sm text-text-secondary" data-testid="venture-idea-credit">
            Idea by{" "}
            <Link href={`/ideas/${sourceIdea.id}` as Route} className="font-semibold text-text-primary underline underline-offset-4">
              {sourceIdea.authorName}
            </Link>
          </p>
        ) : null}
        <p className="text-body whitespace-pre-line break-words">{v.description}</p>

        {v.type === "startup" && (v.pitchUrl || v.affiliation) ? (
          <dl className="grid gap-4 rounded-[16px] border border-[var(--glass-border)] bg-[var(--glass-bg-subtle)] p-4 sm:grid-cols-2">
            {v.pitchUrl ? (
              <div>
                <dt className="text-label text-text-secondary uppercase">Pitch deck</dt>
                <dd className="mt-1">
                  <a
                    href={v.pitchUrl}
                    target="_blank"
                    rel="noreferrer noopener"
                    className="inline-flex items-center gap-1.5 text-body font-semibold text-text-primary underline underline-offset-4 transition-colors hover:text-[var(--signal-ink)]"
                  >
                    Open pitch deck
                    <ArrowSquareOut aria-hidden weight="bold" className="size-4" />
                    <span className="sr-only">{" (opens in a new tab)"}</span>
                  </a>
                </dd>
              </div>
            ) : null}
            {v.affiliation ? (
              <div>
                <dt className="text-label text-text-secondary uppercase">Programme</dt>
                <dd className="mt-1 text-body">{v.affiliation}</dd>
              </div>
            ) : null}
          </dl>
        ) : null}
      </section>

      {v.skills.length ? (
        <Section title="Skills it needs">
          <ul className="flex flex-wrap gap-2">
            {v.skills.map((s) => (
              <li key={s.id}>
                <SkillChip name={s.name} />
              </li>
            ))}
          </ul>
        </Section>
      ) : null}

      <Section title="Roles">
        {v.roles.length ? (
          <ul className="grid gap-4 sm:grid-cols-2">
            {v.roles.map((r) => {
              const isOpen = open && Math.max(0, r.slots - r.filled) > 0;
              return (
                <li
                  key={r.id}
                  className="flex flex-col gap-3 rounded-[16px] border border-[var(--glass-border)] bg-[var(--glass-bg-subtle)] p-4"
                >
                  <div className="flex flex-wrap items-start justify-between gap-2">
                    <h3 className="text-body font-semibold text-text-primary">{r.title}</h3>
                    <Badge tone={isOpen ? "success" : "neutral"}>
                      {formatRoleAvailability(r.slots, r.filled, open)}
                    </Badge>
                  </div>
                  {r.skills.length ? (
                    <ul className="flex flex-wrap gap-2" aria-label={`Skills for ${r.title}`}>
                      {r.skills.map((s) => (
                        <li key={s.id}>
                          <SkillChip name={s.name} />
                        </li>
                      ))}
                    </ul>
                  ) : null}
                </li>
              );
            })}
          </ul>
        ) : (
          <p className="text-body text-text-secondary">No specific roles. Anyone with the skills above can apply.</p>
        )}
      </Section>

      {v.questions.length && open ? (
        <Section title="Questions for applicants">
          <ol className="flex list-decimal flex-col gap-2 pl-5 text-body">
            {v.questions.map((q) => (
              <li key={q.position}>{q.body}</li>
            ))}
          </ol>
        </Section>
      ) : null}

      <p className="px-1 text-body-sm text-text-secondary">
        Started {new Date(v.createdAt).toLocaleDateString("en-PK", { day: "numeric", month: "long", year: "numeric" })}
        {v.completedAt ? ` · completed ${new Date(v.completedAt).toLocaleDateString("en-PK", { day: "numeric", month: "long", year: "numeric" })}` : ""}
        {v.visibility === "public" ? ` · ${v.counts.followers} ${v.counts.followers === 1 ? "follower" : "followers"}` : ""}
      </p>
    </div>
  );
}
