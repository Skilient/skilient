import { ArrowUpRight, CalendarBlank, MapPin, Ticket as TicketIcon, UsersThree } from "@phosphor-icons/react/dist/ssr";
import type { Route } from "next";
import Link from "next/link";
import { Badge } from "@/components/ui";
import type { EventCardData } from "@/lib/data/events";
import { EVENT_STATUS, eventTypeLabel, REGISTRATION_STATUS } from "@/lib/societies/constants";

function cardAvailability(e: EventCardData): {
  badge: { label: string; tone: "neutral" | "info" | "warning" | "error" } | null;
  showSeats: boolean;
} {
  if (e.status === "cancelled" || e.status === "ended" || e.status === "draft") {
    return { badge: null, showSeats: false };
  }
  const reason = e.blockReason?.trim() ?? "";
  if (reason === "This event was cancelled.") return { badge: { label: "Cancelled", tone: "error" }, showSeats: false };
  if (reason === "This event has ended.") return { badge: { label: "Ended", tone: "neutral" }, showSeats: false };
  if (reason === "Registration has closed." || (e.registrationClosesAt && Date.parse(e.registrationClosesAt) <= Date.now())) {
    return { badge: { label: "Registration closed", tone: "neutral" }, showSeats: false };
  }
  if (reason.startsWith("Registration opens")) {
    return { badge: { label: reason.replace(/\.$/, ""), tone: "info" }, showSeats: false };
  }
  if (reason.startsWith("For ") || reason.startsWith("Only ")) {
    return { badge: { label: reason.replace(/\.$/, ""), tone: "warning" }, showSeats: false };
  }
  return { badge: null, showSeats: true };
}

/** One event in a list (screen spec 3.14 "Events", UX-065): the host, when, where, eligibility/status and your status. */
export function EventCard({ e, href }: { e: EventCardData; href?: string }) {
  const reg = e.status === "cancelled" ? null : e.myStatus ? REGISTRATION_STATUS[e.myStatus] : null;
  const status = e.status !== "published" && e.status !== "live" ? EVENT_STATUS[e.status] : null;
  const availability = cardAvailability(e);
  return (
    <article className="glass-panel glass-interactive group relative flex flex-col gap-3 p-5" data-testid="event-card">
      <div className="flex items-start justify-between gap-3">
        <p className="text-caption font-semibold text-text-secondary">
          {eventTypeLabel(e.type)}
          {e.society ? ` · ${e.society.name}` : e.hostUser ? ` · ${e.hostUser.name}` : ""}
          {!e.ownUniversity ? ` · ${e.university}` : ""}
        </p>
        <ArrowUpRight
          aria-hidden
          weight="bold"
          className="size-4 shrink-0 text-text-muted transition-all duration-[160ms] group-hover:translate-x-0.5 group-hover:-translate-y-0.5 group-hover:text-[var(--signal-ink)]"
        />
      </div>
      <h3 className="text-h4">
        <Link
          href={(href ?? `/events/${e.id}`) as Route}
          className="underline-offset-4 after:absolute after:inset-0 after:content-[''] hover:underline focus-visible:outline-none focus-visible:after:rounded-[var(--r-card)] focus-visible:after:outline-2 focus-visible:after:outline-offset-2 focus-visible:after:outline-focus-ring"
        >
          {e.title}
        </Link>
      </h3>
      <div className="flex flex-col gap-1.5">
        <p className="neu-mono flex items-center gap-1.5 text-text-secondary">
          <CalendarBlank aria-hidden weight="bold" className="size-4 shrink-0" />
          {e.startsLabel}
        </p>
        {e.location ? (
          <p className="flex items-center gap-1.5 text-body-sm text-text-secondary">
            <MapPin aria-hidden weight="bold" className="size-4 shrink-0" />
            {e.location}
          </p>
        ) : null}
      </div>
      <p className="mt-auto flex flex-wrap items-center gap-2 pt-1 text-caption text-text-secondary">
        {status ? <Badge tone={status.tone}>{status.label}</Badge> : null}
        {availability.badge ? <Badge tone={availability.badge.tone}>{availability.badge.label}</Badge> : null}
        {reg ? <Badge tone={reg.tone}>{reg.label}</Badge> : null}
        {availability.showSeats ? (
          <span className="neu-mono inline-flex items-center gap-1">
            <TicketIcon aria-hidden weight="bold" className="size-3.5" />
            {e.seatsLeft > 0 ? `${e.seatsLeft} ${e.seatsLeft === 1 ? "seat" : "seats"} left` : "Full: waitlist open"}
            {e.paid ? " · Paid" : " · Free"}
          </span>
        ) : null}
        {e.friendsGoing > 0 ? (
          <span className="inline-flex items-center gap-1">
            <UsersThree aria-hidden weight="bold" className="size-3.5" />
            {e.friendsGoing} {e.friendsGoing === 1 ? "friend" : "friends"} going
          </span>
        ) : null}
      </p>
    </article>
  );
}
