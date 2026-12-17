import { CalendarPlus } from "@phosphor-icons/react/dist/ssr";
import type { Metadata, Route } from "next";
import Link from "next/link";
import { ActionButton } from "@/components/societies/action-button";
import { Badge, EmptyState, Ticket, type TicketStatus, buttonClass } from "@/components/ui";
import { updateGuestRegistration } from "@/lib/actions/event-guests";
import { qrDataUri } from "@/lib/cv/qr";
import { getGuestTicket } from "@/lib/data/event-guests";
import { REGISTRATION_STATUS } from "@/lib/societies/constants";

/** The link in the email carries the guest's token: never indexed, never sent on as a referrer. */
export const metadata: Metadata = { title: "Your ticket", robots: { index: false, follow: false }, referrer: "no-referrer" };

/**
 * A guest's ticket (December 2026 rework, part 3.2; scope section 5.2): someone registered with their email and no
 * account opens it from the link in their email. The signed QR once confirmed, the calendar file, cancel, and
 * reminders and messages off or on. Signing up with the same address puts the ticket in their account too.
 */
export default async function GuestTicketPage({ params, searchParams }: PageProps<"/events/[id]/guest">) {
  const { id } = await params;
  const t = String((await searchParams).t ?? "");
  const g = await getGuestTicket(t);
  if (!g || g.eventId !== id) {
    return (
      <main id="main-content" tabIndex={-1} className="mx-auto flex w-full max-w-2xl flex-col gap-6 px-[var(--page-gutter)] py-10">
        <h1 className="sr-only">Your ticket</h1>
        <EmptyState
          title="We couldn't find that ticket"
          description="Open the link in your latest email about this event. Links stop working 180 days after the event."
          action={
            <Link href={`/events/${id}` as Route} className={buttonClass("secondary", "md")}>
              See the event
            </Link>
          }
        />
      </main>
    );
  }
  const cancelled = g.eventStatus === "cancelled";
  const qr = !cancelled && g.payload ? await qrDataUri(g.payload) : null;
  const status: TicketStatus | null = cancelled
    ? "cancelled"
    : g.status === "confirmed"
      ? g.checkedIn
        ? "checked_in"
        : "valid"
      : g.status === "waitlisted"
        ? "waitlisted"
        : ["cancelled", "declined"].includes(g.status)
          ? "cancelled"
          : null;
  const reg = REGISTRATION_STATUS[g.status];
  const host = g.host.name || "The host";
  const calendar = `/events/${g.eventId}/guest/calendar?t=${encodeURIComponent(t)}`;
  const signup = `/signup?email=${encodeURIComponent(g.email)}&next=${encodeURIComponent(`/events/${g.eventId}`)}`;

  return (
    <main id="main-content" tabIndex={-1} className="mx-auto flex w-full max-w-2xl flex-col gap-6 px-[var(--page-gutter)] py-6" data-testid="guest-ticket">
      <Link href={`/events/${g.eventId}` as Route} className="text-body-sm font-semibold underline-offset-4 hover:underline">
        {g.title}
      </Link>
      <div className="flex flex-col gap-1">
        <h1 className="font-display text-h2">Your ticket</h1>
        <p className="text-body-sm text-text-secondary">
          For {g.name} ({g.email})
        </p>
      </div>
      {cancelled ? (
        <div role="status" className="rounded-lg border border-error bg-bg-subtle p-4 text-body-sm" data-testid="event-cancelled-notice">
          <p className="font-semibold text-text-error">This event was cancelled by {host}.</p>
          {g.cancelReason ? <p className="mt-1 text-text-secondary">Reason: {g.cancelReason}</p> : null}
        </div>
      ) : null}
      {status ? (
        <Ticket
          title={g.title}
          host={host}
          when={g.startsLabel}
          where={g.location ?? (g.link ? "Online" : undefined)}
          type={g.ticketType ?? undefined}
          code={g.code ?? ""}
          status={status}
          qr={
            qr ? (
              // eslint-disable-next-line @next/next/no-img-element -- the signed ticket QR as a data URI
              <img src={qr} alt={`Ticket code ${g.code}`} className="size-full" data-testid="ticket-qr" />
            ) : undefined
          }
        />
      ) : (
        <section className="neu-card flex flex-col gap-2 p-5" data-testid="ticket-status">
          <p>{reg ? <Badge tone={reg.tone}>{reg.label}</Badge> : null}</p>
          <p className="text-body-sm text-text-secondary">{g.status === "pending" ? `${host} approves registrations. We'll email you when they decide.` : ""}</p>
        </section>
      )}
      {g.status === "waitlisted" && g.waitlistPosition ? (
        <p className="neu-mono text-text-secondary" data-testid="waitlist-position">
          Number {g.waitlistPosition} on the waitlist. If a seat frees up, you&apos;re moved in and we email you.
        </p>
      ) : null}
      {g.link && g.status === "confirmed" && !cancelled ? (
        <p className="text-body">
          Join online:{" "}
          <a href={g.link} target="_blank" rel="noopener noreferrer nofollow" className="break-all underline underline-offset-4">
            {g.link}
          </a>
        </p>
      ) : null}
      {!cancelled && ["confirmed", "pending", "waitlisted"].includes(g.status) ? (
        <div className="flex flex-wrap items-start gap-3">
          <a href={calendar} className={buttonClass("secondary", "md")} data-testid="add-to-calendar">
            <CalendarPlus aria-hidden weight="bold" className="size-5" />
            Add to calendar
          </a>
          <ActionButton
            action={updateGuestRegistration}
            args={{ token: t, action: g.emailsOff ? "emails_on" : "emails_off" }}
            done={g.emailsOff ? "Reminders and messages are on." : "Reminders and messages are off."}
            testId="guest-emails"
          >
            {g.emailsOff ? "Turn reminders and messages on" : "Turn reminders and messages off"}
          </ActionButton>
          {g.canCancel ? (
            <ActionButton
              action={updateGuestRegistration}
              args={{ token: t, action: "cancel" }}
              confirm={{ title: "Cancel your registration?", description: "Your seat goes to the next person on the waitlist.", confirmLabel: "Cancel registration", danger: true }}
              done="Your registration is cancelled."
              testId="guest-cancel"
            >
              Cancel registration
            </ActionButton>
          ) : null}
        </div>
      ) : null}
      {!g.linked ? (
        <section className="neu-well flex flex-col gap-2 p-4" data-testid="guest-signup">
          <p className="text-body-sm">
            Studying at a university? Sign up with this email to keep your tickets in one place and receive certificates from verified hosts.
          </p>
          <Link href={signup as Route} className="text-body-sm font-semibold underline underline-offset-4">
            Sign up to Skilient
          </Link>
        </section>
      ) : null}
      <p className="text-caption text-text-secondary">
        {host} sees your name and email. We use them only for this event and delete them 180 days after it. Keep this link private: it opens your ticket.
      </p>
    </main>
  );
}
