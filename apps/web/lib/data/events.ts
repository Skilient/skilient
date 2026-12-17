import "server-only";

import { dayLabel, eventTime, futureTime, shortTime } from "@/lib/format/time";
import { isRefusal } from "@/lib/data/service-errors";
import { community } from "@/lib/services/community";
import { people } from "@/lib/services/people";
import { publicImageUrl } from "@/lib/storage";

/**
 * Events (PRD 5.31; December rework part 3: a society or a student hosts). Community decides who sees what; this
 * shapes its documents and formats dates on the server.
 */

type Raw = Record<string, unknown>;
const json = <T,>(text: string): T => JSON.parse(text || "null") as T;
const str = (v: unknown) => (v == null ? null : String(v));
const num = (v: unknown) => Number(v ?? 0);

export interface EventCardData {
  id: string;
  title: string;
  type: string;
  status: string;
  startsAt: string;
  startsLabel: string;
  endsAt: string;
  location: string | null;
  link: string | null;
  coverUrl: string | null;
  society: { id: string; name: string; slug: string; logoUrl: string | null } | null;
  /** The student who hosts the event as themself; null for a society's event. */
  hostUser: { id: string; name: string; username: string; avatarUrl: string | null } | null;
  university: string;
  ownUniversity: boolean;
  seatsLeft: number;
  paid: boolean;
  friendsGoing: number;
  myStatus: string | null;
  registrationOpensAt?: string | null;
  registrationClosesAt?: string | null;
  eligibility?: { scope: string; departments?: string[]; batches?: number[] } | null;
  blockReason?: string | null;
}

export function mapEventCard(r: Raw): EventCardData {
  const s = r.society as Raw | null;
  const host = r.host as Raw | null;
  return {
    id: String(r.id),
    title: String(r.title),
    type: String(r.type),
    status: String(r.status),
    startsAt: String(r.starts_at),
    startsLabel: eventTime(String(r.starts_at)),
    endsAt: String(r.ends_at),
    location: str(r.location),
    link: str(r.link),
    coverUrl: publicImageUrl("society-media", str(r.cover_path)),
    society: s ? { id: String(s.id), name: String(s.name), slug: String(s.slug), logoUrl: publicImageUrl("society-media", str(s.logo_path)) } : null,
    hostUser:
      host?.type === "user"
        ? { id: String(host.id), name: String(host.name ?? "A student"), username: String(host.username ?? ""), avatarUrl: publicImageUrl("avatars", str(host.avatar)) }
        : null,
    university: String(r.university ?? ""),
    ownUniversity: Boolean(r.own_university),
    seatsLeft: num(r.seats_left),
    paid: Boolean(r.paid),
    friendsGoing: num(r.friends_going),
    myStatus: str(r.my_status),
    registrationOpensAt: str(r.registration_opens_at),
    registrationClosesAt: str(r.registration_closes_at),
    eligibility: (r.eligibility as EventCardData["eligibility"]) ?? null,
    blockReason: str(r.block_reason),
  };
}

export async function getSocietyEvents(when: "upcoming" | "past" | "mine", type: string | null): Promise<EventCardData[]> {
  return (json<Raw[]>((await (await community()).societyEvents({ when, type: type ?? "" })).json)).map(mapEventCard);
}

export async function getSocietyEventList(societyId: string): Promise<EventCardData[]> {
  return (json<Raw[]>((await (await community()).societyEventList({ societyId })).json)).map(mapEventCard);
}

export interface Session {
  id: string;
  title: string | null;
  startsAt: string;
  label: string;
}

const mapSessions = (rows: unknown): Session[] =>
  ((rows ?? []) as Raw[]).map((x) => ({ id: String(x.id), title: str(x.title), startsAt: String(x.starts_at), label: eventTime(String(x.starts_at)) }));

export interface EventPageData extends EventCardData {
  description: string | null;
  eligibility: { scope: string; departments?: string[]; batches?: number[] };
  approvalMode: string;
  registrationOpensLabel: string | null;
  registrationClosesLabel: string | null;
  recordKinds: string[];
  completedMin: number | null;
  volunteerHours: boolean;
  team: { min: number; max: number } | null;
  refundPolicy: string;
  refundDays: number | null;
  cancelReason: string | null;
  officer: boolean;
  staff: boolean;
  blockReason: string | null;
  cohosts: { name: string; slug: string }[];
  cohostUsers: { name: string; username: string }[];
  /** The viewer was asked to co-host as themself. */
  myCohostInvite: boolean;
  /** Societies the viewer is an officer of that were asked to co-host. */
  cohostInvites: { societyId: string; name: string }[];
  sessions: Session[];
  ticketTypes: { id: string; name: string; capacity: number; pricePkr: number | null; left: number }[];
  questions: { position: number; label: string; kind: string; options: string[]; required: boolean }[];
  registration: {
    id: string;
    status: string;
    waitlistPosition: number | null;
    ticketTypeId: string | null;
    holdExpiresLabel: string | null;
    team: { name: string; code: string; members: number } | null;
  } | null;
  feedbackOpen: boolean;
}

export async function getEventPage(id: string): Promise<EventPageData> {
  const r = json<Raw>((await (await community()).eventPage({ eventId: id })).json);
  const reg = r.registration as Raw | null;
  const team = r.team as Raw | null;
  return {
    ...mapEventCard(r),
    description: str(r.description),
    eligibility: (r.eligibility ?? { scope: "university" }) as EventPageData["eligibility"],
    approvalMode: String(r.approval_mode),
    registrationOpensLabel: r.registration_opens_at ? eventTime(String(r.registration_opens_at)) : null,
    registrationClosesLabel: r.registration_closes_at ? eventTime(String(r.registration_closes_at)) : null,
    recordKinds: (r.record_kinds ?? []) as string[],
    completedMin: r.completed_min == null ? null : num(r.completed_min),
    volunteerHours: Boolean(r.volunteer_hours),
    team: team ? { min: num(team.min), max: num(team.max) } : null,
    refundPolicy: String(r.refund_policy ?? "none"),
    refundDays: r.refund_days == null ? null : num(r.refund_days),
    cancelReason: str(r.cancel_reason),
    officer: Boolean(r.officer),
    staff: Boolean(r.staff),
    blockReason: str(r.block_reason),
    cohosts: (r.cohosts ?? []) as { name: string; slug: string }[],
    cohostUsers: ((r.cohost_users ?? []) as Raw[]).map((c) => ({ name: String(c.name ?? ""), username: String(c.username ?? "") })),
    myCohostInvite: Boolean(r.my_cohost_invite),
    cohostInvites: ((r.cohost_invites ?? []) as Raw[]).map((c) => ({ societyId: String(c.society_id), name: String(c.name ?? "") })),
    sessions: mapSessions(r.sessions),
    ticketTypes: ((r.ticket_types ?? []) as Raw[]).map((t) => ({
      id: String(t.id),
      name: String(t.name),
      capacity: num(t.capacity),
      pricePkr: t.price_pkr == null ? null : num(t.price_pkr),
      left: num(t.left),
    })),
    questions: ((r.questions ?? []) as Raw[]).map((q) => ({
      position: num(q.position),
      label: String(q.label),
      kind: String(q.kind),
      options: (q.options ?? []) as string[],
      required: Boolean(q.required),
    })),
    registration: reg
      ? {
          id: String(reg.id),
          status: String(reg.status),
          waitlistPosition: reg.waitlist_position == null ? null : num(reg.waitlist_position),
          ticketTypeId: str(reg.ticket_type_id),
          holdExpiresLabel: reg.hold_expires_at ? futureTime(String(reg.hold_expires_at)) : null,
          team: reg.team ? { name: String((reg.team as Raw).name), code: String((reg.team as Raw).code), members: num((reg.team as Raw).members) } : null,
        }
      : null,
    feedbackOpen: Boolean(r.feedback_open),
  };
}

export interface TicketData extends EventCardData {
  registrationId: string;
  regStatus: string;
  eventStatus: string;
  cancelReason: string | null;
  waitlistPosition: number | null;
  holdExpiresLabel: string | null;
  ticketType: { name: string; pricePkr: number | null } | null;
  payload: string | null;
  code: string;
  name: string;
  refundPolicy: string;
  refundDays: number | null;
  canCancel: boolean;
  team: { name: string; code: string; isCaptain: boolean; otherMembers: number } | null;
  checkedIn: { sessionId: string; atLabel: string }[];
  sessions: Session[];
}

export async function getTicket(eventId: string): Promise<TicketData> {
  const r = json<Raw>((await (await community()).eventTicket({ eventId })).json);
  const tt = r.ticket_type as Raw | null;
  const tm = r.team as Raw | null;
  return {
    ...mapEventCard(r),
    registrationId: String(r.registration_id),
    regStatus: String(r.status),
    eventStatus: String(r.event_status ?? r.status),
    cancelReason: str(r.cancel_reason),
    waitlistPosition: r.waitlist_position == null ? null : num(r.waitlist_position),
    holdExpiresLabel: r.hold_expires_at ? futureTime(String(r.hold_expires_at)) : null,
    ticketType: tt ? { name: String(tt.name), pricePkr: tt.price_pkr == null ? null : num(tt.price_pkr) } : null,
    payload: str(r.payload),
    code: String(r.code),
    name: String(r.name ?? ""),
    refundPolicy: String(r.refund_policy ?? "none"),
    refundDays: r.refund_days == null ? null : num(r.refund_days),
    canCancel: Boolean(r.can_cancel),
    team: tm
      ? { name: String(tm.name), code: String(tm.code), isCaptain: Boolean(tm.is_captain), otherMembers: num(tm.other_members) }
      : null,
    checkedIn: ((r.checked_in ?? []) as Raw[]).map((c) => ({ sessionId: String(c.session_id), atLabel: futureTime(String(c.at)) })),
    sessions: mapSessions(r.sessions),
  };
}

export interface TicketPaymentData {
  paymentId: string;
  registrationId: string;
  amountPkr: number;
  referenceCode: string;
  status: string;
  rejectReason: string | null;
  uploadedLabel: string | null;
  holdExpiresLabel: string | null;
  registrationStatus: string;
  refundStatus: string | null;
  refundNote: string | null;
  hasReceipt: boolean;
  issueRaised: boolean;
  /** Under review: the student can chase the society; 72 hours without an answer opens a report case. */
  canRaise: boolean;
  society: { name: string; slug: string } | null;
  methods: { kind: string; bankName: string | null; accountTitle: string; accountNumber: string; updatedLabel: string }[];
}

export async function getTicketPayment(eventId: string): Promise<TicketPaymentData | null> {
  let r: Raw;
  try {
    r = json<Raw>((await (await community()).ticketPayment({ eventId })).json);
  } catch (error) {
    if (isRefusal(error, "not_found")) return null;
    throw error;
  }
  const uploaded = str(r.uploaded_at);
  return {
    paymentId: String(r.payment_id),
    registrationId: String(r.registration_id),
    amountPkr: num(r.amount_pkr),
    referenceCode: String(r.reference_code),
    status: String(r.status),
    rejectReason: str(r.reject_reason),
    uploadedLabel: uploaded ? futureTime(uploaded) : null,
    holdExpiresLabel: r.hold_expires_at ? futureTime(String(r.hold_expires_at)) : null,
    registrationStatus: String(r.registration_status),
    refundStatus: str(r.refund_status),
    refundNote: str(r.refund_note),
    hasReceipt: Boolean(r.has_receipt),
    issueRaised: r.issue_raised_at != null,
    canRaise: r.status === "under_review",
    society: (r.society as { name: string; slug: string } | null) ?? null,
    methods: ((r.methods ?? []) as Raw[]).map((m) => ({
      kind: String(m.kind),
      bankName: str(m.bank_name),
      accountTitle: String(m.account_title),
      accountNumber: String(m.account_number),
      updatedLabel: m.updated_at ? dayLabel(String(m.updated_at)) : "",
    })),
  };
}

export interface MyTickets {
  upcoming: (EventCardData & { registrationStatus: string; waitlistPosition: number | null })[];
  past: (EventCardData & { registrationStatus: string })[];
}

export async function getMyTickets(): Promise<MyTickets> {
  const r = json<{ upcoming: Raw[]; past: Raw[] }>((await (await community()).myTickets({})).json);
  return {
    upcoming: r.upcoming.map((x) => ({
      ...mapEventCard(x),
      registrationStatus: String(x.registration_status),
      waitlistPosition: x.waitlist_position == null ? null : num(x.waitlist_position),
    })),
    past: r.past.map((x) => ({ ...mapEventCard(x), registrationStatus: String(x.registration_status) })),
  };
}

export interface ManageData extends EventCardData {
  approvalMode: string;
  team: { min: number; max: number } | null;
  stats: { registered: number; pending: number; waitlist: number; capacity: number; checkedIn: number };
  paidSummary: { paidCount: number; refundsPkr: number; activeRegistrations: number };
  questions: string[];
  registrations: {
    /** Null for a guest, who registered with their email and no account (December 2026 rework, part 3.2). */
    userId: string | null;
    registrationId: string | null;
    guest: boolean;
    email: string | null;
    name: string;
    username: string | null;
    department: string | null;
    batch: number | null;
    status: string;
    ticket: string | null;
    answers: unknown[];
    waitlistPosition: number | null;
    team: string | null;
    registeredLabel: string;
  }[];
  staff: { userId: string; name: string; username: string | null }[];
  messages: { body: string; atLabel: string }[];
  feedback: { count: number; average?: number; ratings?: Record<string, number>; suppressed?: boolean };
}

export async function getEventManage(id: string): Promise<ManageData> {
  const r = json<Raw>((await (await community()).eventManage({ eventId: id })).json);
  const s = r.stats as Raw;
  const ps = (r.paid_summary ?? {}) as Raw;
  const team = r.team as Raw | null;
  const now = new Date();
  return {
    ...mapEventCard(r),
    approvalMode: String(r.approval_mode),
    team: team ? { min: num(team.min), max: num(team.max) } : null,
    stats: { registered: num(s.registered), pending: num(s.pending), waitlist: num(s.waitlist), capacity: num(s.capacity), checkedIn: num(s.checked_in) },
    paidSummary: {
      paidCount: num(ps.paid_count),
      refundsPkr: num(ps.refunds_pkr),
      activeRegistrations: num(ps.active_registrations),
    },
    questions: (r.questions ?? []) as string[],
    registrations: ((r.registrations ?? []) as Raw[]).map((x) => ({
      userId: str(x.user_id),
      registrationId: str(x.registration_id),
      guest: x.guest === true,
      email: str(x.email),
      name: String(x.name),
      username: str(x.username),
      department: str(x.department),
      batch: x.batch == null ? null : num(x.batch),
      status: String(x.status),
      ticket: str(x.ticket),
      answers: (x.answers ?? []) as unknown[],
      waitlistPosition: x.waitlist_position == null ? null : num(x.waitlist_position),
      team: str(x.team),
      registeredLabel: x.registered_at ? shortTime(String(x.registered_at), now) : "",
    })),
    staff: ((r.staff ?? []) as Raw[]).map((x) => ({ userId: String(x.user_id), name: String(x.name), username: str(x.username) })),
    messages: ((r.messages ?? []) as Raw[]).map((m) => ({ body: String(m.body), atLabel: shortTime(String(m.created_at), now) })),
    feedback: r.feedback as ManageData["feedback"],
  };
}

export interface PaymentRow {
  id: string;
  name: string;
  username: string | null;
  amountPkr: number;
  referenceCode: string;
  transactionId: string | null;
  status: string;
  uploadedLabel: string | null;
  receiptPath: string | null;
  receiptUrl: string | null;
  rejectReason: string | null;
  refundStatus: string | null;
  refundRequestedLabel: string | null;
  issueRaised: boolean;
  duplicates: { name: string; event: string; atLabel: string; why: string }[];
}

/** Officers' review list, with short-lived links to each receipt (private bucket; RLS lets the event's officers read). */
export async function getPaymentsReview(eventId: string): Promise<PaymentRow[]> {
  const rows = json<Raw[]>((await (await community()).paymentsReview({ eventId })).json);
  return rows.map((r) => ({
    id: String(r.id),
    name: String(r.name),
    username: str(r.username),
    amountPkr: num(r.amount_pkr),
    referenceCode: String(r.reference_code),
    transactionId: str(r.transaction_id),
    status: String(r.status),
    uploadedLabel: r.uploaded_at ? futureTime(String(r.uploaded_at)) : null,
    receiptPath: str(r.receipt_path),
    receiptUrl: str(r.receipt_url),
    rejectReason: str(r.reject_reason),
    refundStatus: str(r.refund_status),
    refundRequestedLabel: r.refund_requested_at ? futureTime(String(r.refund_requested_at)) : null,
    issueRaised: r.issue_raised_at != null,
    duplicates: ((r.duplicates ?? []) as Raw[]).map((d) => ({ name: String(d.name), event: String(d.event), atLabel: d.at ? futureTime(String(d.at)) : "", why: String(d.why) })),
  }));
}

export interface CloseoutData extends EventCardData {
  open: boolean;
  closesLabel: string;
  recordKinds: string[];
  volunteerHours: boolean;
  activityHours: number | null;
  issued: { atLabel: string; auto: boolean; status: string } | null;
  counts: { attended: number; completed: number; results: number; volunteer: number; emails: number };
  attendees: { userId: string; name: string; username: string | null; sessions: number; teamId: string | null; place: number | null; hours: number | null }[];
  teams: { id: string; name: string; place: number | null }[];
  sessions: Session[];
  fixes: { name: string; added: boolean; reason: string | null; atLabel: string }[];
}

export async function getCloseout(id: string): Promise<CloseoutData> {
  const r = json<Raw>((await (await community()).closeoutPage({ eventId: id })).json);
  const issued = r.issued as Raw | null;
  const c = r.counts as Raw;
  return {
    ...mapEventCard(r),
    open: Boolean(r.open),
    closesLabel: futureTime(String(r.closes_at)),
    recordKinds: (r.record_kinds ?? []) as string[],
    volunteerHours: Boolean(r.volunteer_hours),
    activityHours: r.activity_hours == null ? null : num(r.activity_hours),
    issued: issued ? { atLabel: issued.at ? futureTime(String(issued.at)) : "", auto: Boolean(issued.auto), status: String(issued.status) } : null,
    counts: { attended: num(c.attended), completed: num(c.completed), results: num(c.results), volunteer: num(c.volunteer), emails: num(c.emails) },
    attendees: ((r.attendees ?? []) as Raw[]).map((a) => ({
      userId: String(a.user_id),
      name: String(a.name),
      username: str(a.username),
      sessions: num(a.sessions),
      teamId: str(a.team_id),
      place: a.place == null ? null : num(a.place),
      hours: a.hours == null ? null : num(a.hours),
    })),
    teams: ((r.teams ?? []) as Raw[]).map((t) => ({ id: String(t.id), name: String(t.name), place: t.place == null ? null : num(t.place) })),
    sessions: mapSessions(r.sessions),
    fixes: ((r.fixes ?? []) as Raw[]).map((f) => ({ name: String(f.name), added: Boolean(f.added), reason: str(f.reason), atLabel: f.at ? futureTime(String(f.at)) : "" })),
  };
}

export interface HeadcountData {
  sessionId: string;
  checkedIn: number;
  expected: number;
  sessions: Session[];
}

export async function getHeadcount(eventId: string, sessionId: string | null): Promise<HeadcountData> {
  const r = json<Raw>((await (await community()).eventHeadcount({ eventId, sessionId: sessionId ?? "" })).json);
  return { sessionId: String(r.session_id), checkedIn: num(r.checked_in), expected: num(r.expected), sessions: mapSessions(r.sessions) };
}

/** The stepper's saved values for editing (officers) or duplicating an event. */
/** The universities an event can be opened to: those live on Skilient, by name. */
export async function getEventUniversities(): Promise<{ id: string; name: string }[]> {
  const r = await (await people()).listUniversities({ domain: "" });
  return r.universities
    .filter((u) => u.live)
    .map((u) => ({ id: u.id, name: u.name }))
    .sort((a, b) => a.name.localeCompare(b.name));
}

export async function getEventEditPayload(id: string): Promise<Raw> {
  return json<Raw>((await (await community()).eventEditPayload({ eventId: id })).json);
}

export async function getAttendeeRows(id: string): Promise<Raw[]> {
  return json<Raw[]>((await (await community()).eventAttendeesRows({ eventId: id })).json);
}

export interface OrgEventsList {
  drafts: EventCardData[];
  upcoming: EventCardData[];
  past: EventCardData[];
}

export async function getOrgEvents(orgId: string): Promise<OrgEventsList> {
  const r = json<{ drafts: Raw[]; upcoming: Raw[]; past: Raw[] }>((await (await community()).orgEvents({ orgId })).json);
  return {
    drafts: (r.drafts ?? []).map(mapEventCard),
    upcoming: (r.upcoming ?? []).map(mapEventCard),
    past: (r.past ?? []).map(mapEventCard),
  };
}
