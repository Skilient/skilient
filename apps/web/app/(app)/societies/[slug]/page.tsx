import { ArrowUpRight, CheckCircle, Circle, UsersThree } from "@phosphor-icons/react/dist/ssr";
import type { Metadata, Route } from "next";
import Link from "next/link";
import { notFound } from "next/navigation";
import { EventCard } from "@/components/events/event-card";
import { ResubmitForm } from "@/components/societies/resubmit-form";
import { SocietyHeaderActions } from "@/components/societies/society-header-actions";
import { Avatar, Badge, buttonClass, EmptyState } from "@/components/ui";
import { getSocietyChatId } from "@/lib/data/chat";
import { getSocietyEventList } from "@/lib/data/events";
import { isRefusal } from "@/lib/data/service-errors";
import { getSocietyPage, type SocietyPage } from "@/lib/data/societies";
import { categoryLabel, MEMBERSHIP_MODES, SOCIETY_STATUS } from "@/lib/societies/constants";

export async function generateMetadata({ params }: PageProps<"/societies/[slug]">): Promise<Metadata> {
  const { slug } = await params;
  if (!/^[a-z0-9-]{1,80}$/.test(slug)) return { title: "Society" };
  try {
    const s = await getSocietyPage(slug);
    return { title: s.name };
  } catch {
    return { title: "Society" };
  }
}

const TABS = [
  { key: "about", label: "About" },
  { key: "events", label: "Events" },
  { key: "inductions", label: "Inductions" },
] as const;

/**
 * A society (PRD 5.31, screen spec 3.14): cover and logo, follow and join (by its membership mode),
 * the officers' roll call with former officers, its events and open induction rounds. Officers see
 * the setup checklist and Manage. Signed-in only; a pending society is visible to its requester.
 */
export default async function SocietyPageRoute({ params, searchParams }: PageProps<"/societies/[slug]">) {
  const { slug } = await params;
  const sp = await searchParams;
  if (!/^[a-z0-9-]{1,80}$/.test(slug)) notFound();
  let s: SocietyPage;
  try {
    s = await getSocietyPage(slug);
  } catch (err) {
    if (isRefusal(err, "not_found", "forbidden")) notFound();
    throw err;
  }
  const tab = TABS.some((t) => t.key === sp.tab) ? (sp.tab as (typeof TABS)[number]["key"]) : "about";
  const verified = s.status === "verified";
  const [events, societyChatId] = await Promise.all([
    verified && tab === "events" ? getSocietyEventList(s.id) : Promise.resolve([]),
    verified && s.myRole ? getSocietyChatId(s.id).catch(() => null) : Promise.resolve(null),
  ]);
  const status = SOCIETY_STATUS[s.status];
  const mode = MEMBERSHIP_MODES.find((m) => m.value === s.membershipMode);

  return (
    <main className="mx-auto flex w-full max-w-page flex-col gap-5 px-[var(--page-gutter)] py-6" data-testid="society-page">
      <header className="glass-panel flex flex-col overflow-hidden">
        {/* No cover, no placeholder: an empty well read as a blank field (design gates 2026-11-04). */}
        {s.coverUrl ? (
          // eslint-disable-next-line @next/next/no-img-element -- society cover from the public bucket
          <img src={s.coverUrl} alt="" className="h-40 w-full object-cover sm:h-56" />
        ) : null}
        <div className="flex flex-col gap-4 p-5 sm:flex-row sm:items-end sm:justify-between">
          <div className="flex items-start gap-4">
            <Avatar name={s.name} src={s.logoUrl} size="xl" />
            <div className="flex flex-col gap-1">
              <h1 className="font-display text-h1">{s.name}</h1>
              <p className="text-body-sm text-text-secondary">
                {categoryLabel(s.category)} · {s.university}
              </p>
              <p className="flex flex-wrap items-center gap-2 text-caption text-text-secondary">
                {status ? <Badge tone={status.tone}>{status.label}</Badge> : null}
                <span className="neu-mono inline-flex items-center gap-1">
                  <UsersThree aria-hidden weight="bold" className="size-3.5" />
                  {s.members} {s.members === 1 ? "member" : "members"} · {s.followers} {s.followers === 1 ? "follower" : "followers"}
                </span>
              </p>
            </div>
          </div>
          {verified ? (
            <SocietyHeaderActions
              societyId={s.id}
              slug={s.slug}
              name={s.name}
              following={s.following}
              myRole={s.myRole}
              officer={s.officer}
              joinRequested={s.joinRequested}
              membershipMode={s.membershipMode}
              chatThreadId={societyChatId}
            />
          ) : null}
        </div>
      </header>

      {!verified && s.statusReason ? (
        <section className="glass-panel flex flex-col gap-4 p-5 sm:p-6" data-testid="status-reason">
          <h2 className="text-h4">{s.status === "more_info" ? "Skilient needs more information" : "Note from Skilient"}</h2>
          <p className="text-body-sm whitespace-pre-line">{s.statusReason}</p>
        </section>
      ) : null}
      {s.status === "more_info" ? (
        <section className="glass-panel flex flex-col gap-4 p-5 sm:p-6">
          <h2 className="text-h4">Answer and send it back</h2>
          <ResubmitForm societyId={s.id} about={s.about} />
        </section>
      ) : null}
      {s.status === "pending" ? (
        <p className="glass-panel p-5 text-body-sm text-text-secondary" data-testid="pending-note">
          Skilient is reviewing this request. Nobody else can see the society until it&apos;s verified.
        </p>
      ) : null}

      {verified && s.checklist ? (
        <section aria-labelledby="setup-h" className="glass-panel flex flex-col gap-4 p-5 sm:p-6" data-testid="setup-checklist">
          <h2 id="setup-h" className="text-h4">
            Set up your society
          </h2>
          <ul className="grid gap-3 sm:grid-cols-2">
            {(
              [
                ["logo", "Add a logo and cover", `/societies/${s.slug}/manage`],
                ["officers", "Invite your officers", `/societies/${s.slug}/manage#officers`],
                ["mode", "Choose how members join", `/societies/${s.slug}/manage#membership`],
                ["event", "Create your first event", `/societies/${s.slug}/events/new`],
              ] as const
            ).map(([key, label, href]) => (
              <li key={key} className="flex items-center gap-2 text-body-sm">
                {s.checklist![key] ? <CheckCircle aria-hidden weight="fill" className="size-5 text-success" /> : <Circle aria-hidden weight="bold" className="size-5 text-text-secondary" />}
                <Link href={href as Route} className="underline-offset-4 hover:underline">
                  {label}
                </Link>
                <span className="sr-only">{s.checklist![key] ? "(done)" : "(to do)"}</span>
              </li>
            ))}
          </ul>
        </section>
      ) : null}

      {verified ? (
        <>
          <nav aria-label="Society">
            <div className="neu-track">
              {TABS.map((t) => (
                <Link key={t.key} href={`/societies/${s.slug}${t.key === "about" ? "" : `?tab=${t.key}`}` as Route} aria-current={tab === t.key ? "page" : undefined}>
                  {t.label}
                  {t.key === "inductions" && s.openRounds > 0 ? ` (${s.openRounds})` : ""}
                </Link>
              ))}
            </div>
          </nav>

          {tab === "about" ? (
            <div className="grid gap-5 lg:grid-cols-[2fr_1fr]">
              <section aria-labelledby="about-h" className="glass-panel flex flex-col gap-4 p-5 sm:p-6">
                <h2 id="about-h" className="text-h3">
                  About
                </h2>
                <p className="text-body whitespace-pre-line">{s.about}</p>
                {mode ? (
                  <p className="rounded-[16px] border border-[var(--glass-border)] bg-[var(--glass-bg-subtle)] p-4 text-body-sm text-text-secondary">
                    Membership: <span className="font-semibold text-text-primary">{mode.label}</span>. {mode.hint}
                  </p>
                ) : null}
              </section>
              <section aria-labelledby="roll-h" className="glass-panel flex flex-col gap-4 p-5 sm:p-6" data-testid="roll-call">
                <h2 id="roll-h" className="text-h3">
                  Officers
                </h2>
                <ul className="flex flex-col gap-3">
                  {s.rollCall.map((m) => (
                    <li key={m.userId} className="flex items-center gap-3">
                      <Avatar name={m.name} src={m.avatarUrl} size="sm" />
                      <span className="flex flex-col">
                        {m.username ? (
                          <Link href={`/profile/${m.username}` as Route} className="text-body-sm font-semibold underline-offset-4 hover:underline">
                            {m.name}
                          </Link>
                        ) : (
                          <span className="text-body-sm font-semibold">{m.name}</span>
                        )}
                        <span className="text-caption text-text-secondary">{m.title}</span>
                      </span>
                    </li>
                  ))}
                </ul>
                {s.former.length ? (
                  <div className="flex flex-col gap-2 border-t border-[var(--glass-border)] pt-4">
                    <h3 className="text-h4">Former officers</h3>
                    <ul className="flex flex-col gap-1.5">
                      {s.former.map((f, i) => (
                        <li key={i} className="text-body-sm">
                          {f.name} <span className="text-text-secondary">· {f.title}</span> <span className="neu-mono text-text-secondary">{f.termLabel}</span>
                        </li>
                      ))}
                    </ul>
                  </div>
                ) : null}
              </section>
            </div>
          ) : null}

          {tab === "events" ? (
            <section aria-labelledby="society-events-h" className="glass-panel flex flex-col gap-4 p-5 sm:p-6">
              <h2 id="society-events-h" className="text-h3">
                Events
              </h2>
              {events.length ? (
                <div className="grid gap-4 md:grid-cols-2">
                  {events.map((e) => (
                    <EventCard key={e.id} e={e} href={s.officer && e.status === "draft" ? `/events/${e.id}/manage` : undefined} />
                  ))}
                </div>
              ) : (
                <EmptyState object="ticket" title="No events yet" description={s.officer ? "Create the society's first event." : "Follow the society to hear when it posts one."} />
              )}
            </section>
          ) : null}

          {tab === "inductions" ? (
            <section aria-labelledby="society-inductions-h" className="glass-panel flex flex-col gap-4 p-5 sm:p-6" data-testid="rounds">
              <div className="flex flex-wrap items-center justify-between gap-3">
                <h2 id="society-inductions-h" className="text-h3">
                  Inductions
                </h2>
                {s.officer ? (
                  <Link href={`/societies/${s.slug}/inductions/new` as Route} className={buttonClass("secondary", "sm")}>
                    New induction round
                  </Link>
                ) : null}
              </div>
              {s.rounds.length ? (
                <ul className="grid gap-4 md:grid-cols-2">
                  {s.rounds.map((r) => (
                    <li
                      key={r.id}
                      className="glass-interactive group relative flex flex-col gap-2 rounded-[16px] border border-[var(--glass-border)] bg-[var(--glass-bg-subtle)] p-4"
                    >
                      <div className="flex items-start justify-between gap-2">
                        <Link
                          href={`/societies/${s.slug}/inductions/${r.id}` as Route}
                          className="text-h4 underline-offset-4 after:absolute after:inset-0 after:content-[''] hover:underline focus-visible:outline-none focus-visible:after:rounded-[16px] focus-visible:after:outline-2 focus-visible:after:outline-offset-2 focus-visible:after:outline-focus-ring"
                        >
                          {r.title}
                        </Link>
                        <ArrowUpRight
                          aria-hidden
                          weight="bold"
                          className="size-4 shrink-0 text-text-muted transition-all duration-[160ms] group-hover:translate-x-0.5 group-hover:-translate-y-0.5 group-hover:text-[var(--signal-ink)]"
                        />
                      </div>
                      <p className="neu-mono text-text-secondary">Closes {r.deadlineLabel}</p>
                      <p className="flex items-center gap-2 text-caption text-text-secondary">
                        {r.status === "draft" ? <Badge tone="neutral">Draft</Badge> : <Badge tone="info">Open</Badge>}
                        {r.seats} {r.seats === 1 ? "seat" : "seats"} open
                      </p>
                    </li>
                  ))}
                </ul>
              ) : (
                <EmptyState object="letter" title="No open induction rounds" description="When the society opens a round, its roles and questions show up here." />
              )}
            </section>
          ) : null}
        </>
      ) : null}
    </main>
  );
}
