import { siteUrl } from "@/lib/cv/site";
import { getGuestTicket } from "@/lib/data/event-guests";
import { eventIcs } from "@/lib/events/ics";

/**
 * A guest's calendar file (December 2026 rework, part 3.2): opened from the ticket page by the token in their email
 * link. The file links to the event's page, never to the ticket, so a shared calendar doesn't share the ticket.
 */
export async function GET(req: Request, { params }: RouteContext<"/events/[id]/guest/calendar">) {
  const { id } = await params;
  const g = await getGuestTicket(new URL(req.url).searchParams.get("t") ?? "");
  if (!g || g.eventId !== id || g.eventStatus === "cancelled" || !["confirmed", "pending", "waitlisted"].includes(g.status)) {
    return new Response("Not found", { status: 404, headers: { "Cache-Control": "no-store" } });
  }
  const body = eventIcs({
    id: g.eventId,
    title: g.title,
    startsAt: g.startsAt,
    endsAt: g.endsAt,
    location: g.location ?? g.link,
    url: `${siteUrl()}/events/${g.eventId}`,
    sessions: g.sessions,
  });
  return new Response(body, {
    headers: {
      "Content-Type": "text/calendar; charset=utf-8",
      "Content-Disposition": 'attachment; filename="event.ics"',
      "Cache-Control": "private, no-store",
      "Referrer-Policy": "no-referrer",
    },
  });
}
