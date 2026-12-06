/**
 * Pure filtering for /me/record's empty-state suggested event (UX-029):
 * only suggest upcoming, published events that are still open for registration.
 */

export interface UpcomingEventCandidate {
  id: string;
  title: string;
  status: string;
  starts_at: string;
  ends_at?: string | null;
  seats_left?: number | null;
  registration_opens_at?: string | null;
  registration_closes_at?: string | null;
  block_reason?: string | null;
  society: { name: string } | null;
}

function parseMs(iso: string | null | undefined): number | null {
  if (!iso) return null;
  const ms = Date.parse(iso);
  return Number.isNaN(ms) ? null : ms;
}

export function isEventOpenForRegistration(event: UpcomingEventCandidate, nowMs = Date.now()): boolean {
  if (event.status !== "published") return false;
  if (!event.society?.name) return false;
  if (event.block_reason) return false;

  const endsAt = parseMs(event.ends_at);
  if (endsAt !== null) {
    if (endsAt <= nowMs) return false;
  } else {
    const startsAt = parseMs(event.starts_at);
    if (startsAt === null || startsAt <= nowMs) return false;
  }

  if (event.seats_left !== undefined && event.seats_left !== null && event.seats_left <= 0) {
    return false;
  }

  const closesAt = parseMs(event.registration_closes_at);
  if (closesAt !== null && closesAt <= nowMs) return false;

  const opensAt = parseMs(event.registration_opens_at);
  if (opensAt !== null && opensAt > nowMs) return false;

  return true;
}

export function pickOpenUpcomingEvent(
  events: readonly UpcomingEventCandidate[] | null | undefined,
  nowMs = Date.now(),
): UpcomingEventCandidate | null {
  if (!events?.length) return null;
  return events.find((e) => isEventOpenForRegistration(e, nowMs)) ?? null;
}
