import { CalendarBlank, LockSimple, MapPin, Ticket as TicketIcon } from "@phosphor-icons/react/dist/ssr";
import type { Route } from "next";
import Link from "next/link";
import { GuestRegisterSheet } from "@/components/events/guest-register-sheet";
import { Avatar, Badge, Button } from "@/components/ui";
import type { PublicEventData } from "@/lib/data/event-guests";
import { EVENT_STATUS, eventTypeLabel } from "@/lib/societies/constants";

/**
 * An event for a signed-out visitor (December 2026 rework, part 3.2; scope section 5.1). A public event shows its
 * whole page; any other a teaser (title, cover, when, host, university). Where the visitor's email can register,
 * Register with your email opens the guest form; otherwise the way in is to sign up.
 */
export function PublicEvent({ e, siteKey }: { e: PublicEventData; siteKey: string | null }) {
  const next = encodeURIComponent(`/events/${e.id}`);
  const status = e.status !== "published" ? EVENT_STATUS[e.status] : null;
  const open = e.status === "published" || e.status === "live";
  const who =
    e.guests === "any"
      ? "Anyone can register, with or without an account."
      : e.guests === "any_university"
        ? "Open to students at any university. Register with your university email."
        : e.guests === "universities"
          ? `For students at ${e.guestUniversities.join(", ") || e.university}. Register with your university email.`
          : `For ${e.university ? `${e.university} students` : "students"} on Skilient. Sign up to register.`;

  return (
    <article className="neu-card flex flex-col overflow-hidden" data-testid="public-event">
      {e.coverUrl ? (
        // eslint-disable-next-line @next/next/no-img-element -- event cover from the public bucket
        <img src={e.coverUrl} alt="" className="h-44 w-full object-cover sm:h-64" />
      ) : null}
      <div className="flex flex-col gap-4 p-5">
        {e.host.name ? (
          <p className="flex flex-wrap items-center gap-2 text-body-sm" data-testid="event-host">
            <span className="text-text-secondary">Hosted by</span>
            <Avatar name={e.host.name} src={e.host.logoUrl} size="xs" />
            <span className="font-semibold">{e.host.name}</span>
          </p>
        ) : null}
        <div className="flex flex-col gap-1">
          <p className="text-caption font-semibold text-text-secondary">
            {eventTypeLabel(e.type)}
            {e.university ? ` · ${e.university}` : ""}
          </p>
          <h1 className="font-display text-h1">{e.title}</h1>
          {status ? (
            <p>
              <Badge tone={status.tone}>{status.label}</Badge>
            </p>
          ) : null}
        </div>
        {e.status === "cancelled" ? (
          <p className="text-body text-text-error" data-testid="cancelled-note">
            Cancelled{e.cancelReason ? `: ${e.cancelReason}` : "."}
          </p>
        ) : null}
        <div className="grid gap-4 md:grid-cols-2">
          <section aria-labelledby="when-h" className="flex flex-col gap-2">
            <h2 id="when-h" className="flex items-center gap-1.5 text-h4">
              <CalendarBlank aria-hidden weight="bold" className="size-5" />
              When
            </h2>
            {e.sessions.length ? (
              <ul className="neu-mono flex flex-col gap-1">
                {e.sessions.map((s, i) => (
                  <li key={i}>
                    {s.title ? `${s.title}: ` : ""}
                    {s.label}
                  </li>
                ))}
              </ul>
            ) : (
              <p className="neu-mono">{e.startsLabel}</p>
            )}
          </section>
          <section aria-labelledby="where-h" className="flex flex-col gap-2">
            <h2 id="where-h" className="flex items-center gap-1.5 text-h4">
              <MapPin aria-hidden weight="bold" className="size-5" />
              Where
            </h2>
            <p className="text-body">{e.location ?? (e.online ? "Online. The link is on your ticket." : e.isPublic ? "To be announced" : "On your ticket once you register")}</p>
          </section>
        </div>
        {e.description ? <p className="text-body whitespace-pre-line">{e.description}</p> : null}
        {!e.isPublic ? (
          <p className="neu-well flex items-start gap-2 p-3 text-body-sm text-text-secondary" data-testid="event-teaser-note">
            <LockSimple aria-hidden weight="bold" className="mt-0.5 size-4 shrink-0" />
            The details are for {e.university ? `${e.university} students` : "students"}. Sign in or register to see them.
          </p>
        ) : null}
        <section aria-labelledby="tickets-h" className="flex flex-col gap-2">
          <h2 id="tickets-h" className="flex items-center gap-1.5 text-h4">
            <TicketIcon aria-hidden weight="bold" className="size-5" />
            Who can come
          </h2>
          <p className="text-body-sm text-text-secondary">{who}</p>
        </section>
        <div className="flex flex-wrap items-center gap-3 border-t border-border-muted pt-4">
          {!open ? null : e.guests !== "none" && e.registrationOpen && e.ticketTypes.length ? (
            <GuestRegisterSheet
              eventId={e.id}
              title={e.title}
              host={e.host.name || "The host"}
              ticketTypes={e.ticketTypes}
              questions={e.questions}
              approvalMode={e.approvalMode}
              guests={e.guests}
              guestUniversities={e.guestUniversities}
              siteKey={siteKey}
            />
          ) : e.blockReason ? (
            <p className="text-body text-text-secondary" data-testid="block-reason">
              {e.blockReason}
            </p>
          ) : (
            <Button asChild size="lg">
              <Link href={`/signup?next=${next}` as Route} data-testid="signup-to-register">
                Sign up to register
              </Link>
            </Button>
          )}
          {open && e.guests !== "none" && e.registrationOpen ? (
            <Link href={`/signin?next=${next}` as Route} className="text-body-sm font-semibold underline underline-offset-4">
              On Skilient? Sign in
            </Link>
          ) : null}
        </div>
      </div>
    </article>
  );
}
