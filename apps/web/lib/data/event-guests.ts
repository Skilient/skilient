import "server-only";

import { cache } from "react";
import { eventTime } from "@/lib/format/time";
import { communityPublic } from "@/lib/services/community";
import { publicImageUrl } from "@/lib/storage";

/**
 * Events for people without an account (December 2026 rework, part 3.2): the public page a shared link opens, and the
 * guest's ticket page their email links to. Community decides what a visitor sees and who may register as a guest.
 */

type Raw = Record<string, unknown>;
const str = (v: unknown) => (v == null || v === "" ? null : String(v));
const UUID = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;

export interface PublicHost {
  type: "society" | "user" | string;
  name: string;
  logoUrl: string | null;
}

export interface PublicEventData {
  id: string;
  title: string;
  type: string;
  status: string;
  startsAt: string;
  startsLabel: string;
  endsAt: string;
  coverUrl: string | null;
  host: PublicHost;
  university: string;
  /** Anyone with the link sees the whole page; otherwise a teaser. */
  isPublic: boolean;
  online: boolean;
  cancelReason: string | null;
  description: string | null;
  location: string | null;
  sessions: { title: string | null; label: string }[];
  approvalMode: string;
  /** Who may register without an account: any address, any university's, these universities', or nobody. */
  guests: "any" | "any_university" | "universities" | "none";
  guestUniversities: string[];
  registrationOpen: boolean;
  blockReason: string | null;
  ticketTypes: { id: string; name: string; left: number }[];
  questions: { position: number; label: string; kind: string; options: string[]; required: boolean }[];
}

function host(h: Raw | null): PublicHost {
  if (h?.type === "society") return { type: "society", name: String(h.name ?? "A society"), logoUrl: publicImageUrl("society-media", str(h.logo_path)) };
  if (h?.type === "user") return { type: "user", name: String(h.name ?? "A student"), logoUrl: publicImageUrl("avatars", str(h.avatar)) };
  return { type: String(h?.type ?? ""), name: "", logoUrl: null };
}

/** The event as a signed-out visitor sees it, or null (draft, gone, or not an id). Deduplicated per request. */
export const getPublicEvent = cache(async (id: string): Promise<PublicEventData | null> => {
  if (!UUID.test(id)) return null;
  let r: Raw;
  try {
    r = JSON.parse((await (await communityPublic()).publicEvent({ eventId: id })).json) as Raw;
  } catch {
    return null;
  }
  return {
    id: String(r.id),
    title: String(r.title),
    type: String(r.type),
    status: String(r.status),
    startsAt: String(r.starts_at),
    startsLabel: eventTime(String(r.starts_at)),
    endsAt: String(r.ends_at),
    coverUrl: publicImageUrl("society-media", str(r.cover_path)),
    host: host(r.host as Raw | null),
    university: String(r.university ?? ""),
    isPublic: r.public === true,
    online: r.online === true,
    cancelReason: str(r.cancel_reason),
    description: str(r.description),
    location: str(r.location),
    sessions: ((r.sessions ?? []) as Raw[]).map((x) => ({ title: str(x.title), label: eventTime(String(x.starts_at)) })),
    approvalMode: String(r.approval_mode ?? "automatic"),
    guests: (["any", "any_university", "universities"].includes(String(r.guests)) ? String(r.guests) : "none") as PublicEventData["guests"],
    guestUniversities: ((r.guest_universities ?? []) as unknown[]).map(String),
    registrationOpen: r.registration_open === true,
    blockReason: str(r.block_reason),
    ticketTypes: ((r.ticket_types ?? []) as Raw[]).map((t) => ({ id: String(t.id), name: String(t.name), left: Number(t.left ?? 0) })),
    questions: ((r.questions ?? []) as Raw[]).map((q) => ({
      position: Number(q.position),
      label: String(q.label),
      kind: String(q.kind ?? "short"),
      options: ((q.options ?? []) as unknown[]).map(String),
      required: q.required === true,
    })),
  };
});

export interface GuestTicketData {
  eventId: string;
  title: string;
  status: string;
  eventStatus: string;
  startsAt: string;
  endsAt: string;
  startsLabel: string;
  coverUrl: string | null;
  host: PublicHost;
  location: string | null;
  link: string | null;
  cancelReason: string | null;
  sessions: { title: string | null; startsAt: string; endsAt: string; label: string }[];
  waitlistPosition: number | null;
  emailsOff: boolean;
  name: string;
  email: string;
  ticketType: string | null;
  linked: boolean;
  checkedIn: boolean;
  canCancel: boolean;
  /** The signed QR payload and its short code once confirmed. */
  payload: string | null;
  code: string | null;
}

const TOKEN = /^SKG1\.[0-9a-f-]{36}\.[0-9a-f]{32}$/;

/** A guest's ticket by the token in their email link, or null when the link is wrong, old or erased. */
export const getGuestTicket = cache(async (token: string): Promise<GuestTicketData | null> => {
  if (!TOKEN.test(token)) return null;
  let r: Raw;
  try {
    r = JSON.parse((await (await communityPublic()).guestTicket({ token })).json) as Raw;
  } catch {
    return null;
  }
  return {
    eventId: String(r.id),
    title: String(r.title),
    status: String(r.status),
    eventStatus: String(r.event_status),
    startsAt: String(r.starts_at),
    endsAt: String(r.ends_at),
    startsLabel: eventTime(String(r.starts_at)),
    coverUrl: publicImageUrl("society-media", str(r.cover_path)),
    host: host(r.host as Raw | null),
    location: str(r.location),
    link: str(r.link),
    cancelReason: str(r.cancel_reason),
    sessions: ((r.sessions ?? []) as Raw[]).map((x) => ({ title: str(x.title), startsAt: String(x.starts_at), endsAt: String(x.ends_at), label: eventTime(String(x.starts_at)) })),
    waitlistPosition: r.waitlist_position == null ? null : Number(r.waitlist_position),
    emailsOff: r.emails_off === true,
    name: String(r.name ?? ""),
    email: String(r.email ?? ""),
    ticketType: str(r.ticket_type),
    linked: r.linked === true,
    checkedIn: r.checked_in === true,
    canCancel: r.can_cancel === true,
    payload: str(r.payload),
    code: str(r.code),
  };
});
