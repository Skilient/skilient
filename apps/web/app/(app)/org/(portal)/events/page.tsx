import { Plus } from "@phosphor-icons/react/dist/ssr";
import type { Metadata, Route } from "next";
import Link from "next/link";
import { redirect } from "next/navigation";
import { buttonClass, EmptyState } from "@/components/ui";
import { getOrgEvents } from "@/lib/data/events";
import { getMyOrg } from "@/lib/features/organizations/data";

export const metadata: Metadata = { title: "Events" };

/** /org/events (December 2026 rework, part 3.4; scope section 4.3.1): organiser's drafts, upcoming and past events. */
export default async function OrgEventsPage() {
  const org = await getMyOrg();
  if (!org || org.member_status !== "active") redirect("/org/join");
  const { drafts, upcoming, past } = await getOrgEvents(org.id).catch(() => ({ drafts: [], upcoming: [], past: [] }));
  const empty = !drafts.length && !upcoming.length && !past.length;
  return (
    <main className="flex flex-col gap-6" data-testid="org-events">
      <div className="flex flex-wrap items-center justify-between gap-3">
        <div>
          <h1 className="text-h1">Events</h1>
          <p className="mt-1 text-body text-text-secondary">
            {org.status === "verified"
              ? "Create and publish events for students across Pakistan, and issue verified attendance certificates."
              : "Draft events while Skilient reviews your organisation. Publishing unlocks as soon as you're verified."}
          </p>
        </div>
        <Link href="/org/events/new" className={buttonClass("primary", "md")} data-testid="org-create-event">
          <Plus aria-hidden weight="bold" className="size-4" />
          Create event
        </Link>
      </div>

      {empty ? (
        <EmptyState
          title="No events yet"
          description="Draft your first workshop, talk or hackathon in under five minutes."
          action={
            <Link href="/org/events/new" className={buttonClass("primary", "md")}>
              Create event
            </Link>
          }
        />
      ) : (
        <div className="flex flex-col gap-6">
          {[
            { id: "drafts", title: "Drafts", items: drafts },
            { id: "upcoming", title: "Upcoming", items: upcoming },
            { id: "past", title: "Past", items: past },
          ]
            .filter((g) => g.items.length > 0)
            .map((g) => (
              <section key={g.id} aria-labelledby={`org-${g.id}`} className="flex flex-col gap-3">
                <h2 id={`org-${g.id}`} className="text-h3">
                  {g.title} ({g.items.length})
                </h2>
                <ul className="grid gap-3 sm:grid-cols-2">
                  {g.items.map((e) => (
                    <li key={e.id} className="neu-tile flex flex-col justify-between gap-3 p-4">
                      <div>
                        <p className="text-caption text-text-secondary">{e.startsLabel}</p>
                        <p className="mt-1 text-h4">{e.title}</p>
                        {e.location ? <p className="mt-1 text-body-sm text-text-secondary">{e.location}</p> : null}
                      </div>
                      <div className="flex flex-wrap items-center gap-3 text-body-sm">
                        <Link href={`/events/${e.id}/manage` as Route} className="font-semibold underline underline-offset-4">
                          Manage
                        </Link>
                        {e.status === "draft" ? (
                          <Link href={`/org/events/new?edit=${e.id}` as Route} className="underline underline-offset-4">
                            Edit draft
                          </Link>
                        ) : (
                          <Link href={`/events/${e.id}` as Route} className="underline underline-offset-4">
                            View page
                          </Link>
                        )}
                      </div>
                    </li>
                  ))}
                </ul>
              </section>
            ))}
        </div>
      )}
    </main>
  );
}
