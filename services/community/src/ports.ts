import type { CallOptions } from "@connectrpc/connect";
import { BillingService } from "@skilient/contracts/billing/v1/billing_pb";
import { ContentService } from "@skilient/contracts/content/v1/content_pb";
import { IdentityService, StaffRole } from "@skilient/contracts/identity/v1/identity_pb";
import { MediaService } from "@skilient/contracts/media/v1/media_pb";
import { PeopleService } from "@skilient/contracts/people/v1/people_pb";
import { RankingService } from "@skilient/contracts/ranking/v1/ranking_pb";
import { headers, startCall, type ClientFactory } from "@skilient/platform";
import { wanted, fill as fillDoc, type PersonFacts } from "./domain/people";
import type { Role } from "./identity";
import type { ResolvedEmail } from "./store/checkin";
import type { Files } from "./store/societies";

/** Society proofs, society images and receipts in media (W9): stored files only (CheckFiles). */
export function mediaFiles(clients: ClientFactory): Files {
  return {
    async exists(bucket, path) {
      const r = await clients.client(MediaService).checkFiles({ bucket, paths: [path] }, startCall() as CallOptions);
      return r.files.some((f) => f.path === path && f.stored);
    },
    async links(bucket, paths, ttlSeconds, call) {
      if (paths.length === 0) return new Map();
      const r = await clients.client(MediaService).downloadLinks({ bucket, paths: [...paths], ttlSeconds }, call as CallOptions);
      return new Map(r.links.map((l) => [l.path, l.url]));
    },
  };
}

/**
 * Community's calls to other services: one batch call each, never one per person (CLAUDE.md, "Never"); `call`
 * carries the request on (call depth 2). Tests pass the real services or fakes.
 */
export interface Ports {
  /** Staff roles (identity's StaffRolesOf). */
  staffRoles(userId: string, call: unknown): Promise<Role[]>;
  /** Fills a document's people and university placeholders (people's ProfileCards and ListUniversities). */
  fill<T>(doc: T, call: unknown): Promise<T>;
  /** User ids for usernames (people's ResolveUsernames). */
  resolve(usernames: readonly string[], call: unknown): Promise<Map<string, string>>;
  /** Of these people, those whose name contains the query or username starts with it, by name (people's FilterByName). */
  filterByName(userIds: string[], query: string, limit: number, call: unknown): Promise<string[]>;
  /** The confirmed account holding an address and the universities owning its domain (identity's ResolveEmails). */
  resolveEmail(email: string, call: unknown): Promise<ResolvedEmail>;
  /** Emails a 6-digit code to a guest's address (identity's SendAddressCode); the challenge to check it against. */
  sendGuestCode(email: string, eventTitle: string, call: unknown): Promise<string>;
  /** Checks a guest's code (identity's CheckAddressCode): ok, wrong (a try counted) or expired. */
  checkGuestCode(challengeId: string, email: string, code: string, call: unknown): Promise<"ok" | "wrong" | "expired">;
  /** Confirmed addresses of accounts (identity's EmailsOf), for linking guests who sign up. */
  confirmedEmails(userIds: readonly string[], call: unknown): Promise<Map<string, string>>;
  /** Published tiers (ranking's TiersOf), for member and attendee lists. */
  tiers(userIds: readonly string[], call: unknown): Promise<Record<string, string>>;
  /**
   * The event's post (content's CreatePost, as the host; idempotent per event). A society event posts as the society to its university; a student host's
   * event posts as them, to their university or, for an event open beyond it, to the Global feed.
   */
  eventPost(
    e: { eventId: string; societyId: string | null; audience: "university" | "global"; body: string; startsAt: Date; place: string | null; url: string | null },
    call: unknown,
  ): Promise<string>;
  /** Paid tickets via billing (December 2026 rework, part 3b): optional so existing fakes keep working without changes. */
  billing?: {
    hostPayoutReady(hostType: "user" | "society" | "org", hostId: string, call: unknown): Promise<boolean>;
    createTicketCheckout(
      req: {
        registrationId: string;
        eventId: string;
        hostType: "user" | "society" | "org";
        hostId: string;
        hostVerified: boolean;
        buyerUserId: string;
        buyerEmailHash: string;
        pricePkr: number;
        feeBearer: string;
        eventEndsAt: string;
        origin: string;
      },
      call: unknown,
    ): Promise<{ checkoutId: string; redirectUrl: string; totalPkr: number; skilientFeePkr: number; gatewayFeePkr: number; netHostPkr: number; expiresAt: string }>;
    refundTicketsBatch(
      req: { eventId: string; registrationIds: string[]; cancelledBy: "host" | "buyer"; reason: string },
      call: unknown,
    ): Promise<{ refundedCount: number; totalRefundedPkr: number }>;
  };
}

const ROLE: Partial<Record<StaffRole, Role>> = {
  [StaffRole.MODERATOR]: "moderator",
  [StaffRole.TRUST_REVIEWER]: "trust_reviewer",
  [StaffRole.ACCOUNTS]: "accounts",
  [StaffRole.SUPER_ADMIN]: "super_admin",
};

/** University names change rarely: held for ten minutes. */
let universities: { at: number; names: Map<string, string> } | undefined;

export function ports(clients: ClientFactory): Ports {
  const people = () => clients.client(PeopleService);
  const universityNames = async (call: unknown) => {
    if (!universities || Date.now() - universities.at > 600_000) {
      const r = await people().listUniversities({ domain: "" }, call as CallOptions);
      universities = { at: Date.now(), names: new Map(r.universities.map((u) => [u.id, u.name])) };
    }
    return universities.names;
  };
  return {
    async staffRoles(userId, call) {
      const r = await clients.client(IdentityService).staffRolesOf({ userIds: [userId] }, call as CallOptions);
      return (r.users.find((u) => u.userId === userId)?.roles ?? []).map((x) => ROLE[x]).filter((x): x is Role => Boolean(x));
    },
    async fill(doc, call) {
      const w = wanted(doc);
      const [cards, names] = await Promise.all([
        w.users.length ? people().profileCards({ userIds: w.users.slice(0, 500) }, call as CallOptions) : Promise.resolve({ users: [] }),
        w.universities.length ? universityNames(call) : Promise.resolve(new Map<string, string>()),
      ]);
      const facts = new Map<string, PersonFacts>(
        cards.users.map((u) => [
          u.userId,
          { name: u.fullName || null, username: u.username || null, avatar_path: u.avatarPath || null, department: u.department || null, batch: u.graduationYear || null },
        ]),
      );
      return fillDoc(doc, { person: (id) => facts.get(id), university: (id) => names.get(id) });
    },
    async resolve(usernames, call) {
      if (usernames.length === 0) return new Map();
      const r = await people().resolveUsernames({ usernames: [...usernames] }, call as CallOptions);
      return new Map(r.users.map((u) => [u.username, u.userId]));
    },
    async filterByName(userIds, query, limit, call) {
      if (userIds.length === 0) return [];
      return (await people().filterByName({ userIds, query, limit }, call as CallOptions)).userIds;
    },
    async resolveEmail(email, call) {
      const r = await clients.client(IdentityService).resolveEmails({ emails: [email] }, call as CallOptions);
      const e = r.emails.find((x) => x.email === email);
      return { user_id: e?.userId || null, university_ids: e?.universityIds ?? [] };
    },
    async sendGuestCode(email, eventTitle, call) {
      const r = await clients.client(IdentityService).sendAddressCode({ email, purpose: "event_guest", about: eventTitle.slice(0, 300) }, call as CallOptions);
      return r.challengeId;
    },
    async checkGuestCode(challengeId, email, code, call) {
      const r = await clients.client(IdentityService).checkAddressCode({ challengeId, email, purpose: "event_guest", code }, call as CallOptions);
      return r.result === "ok" ? "ok" : r.result === "wrong" ? "wrong" : "expired";
    },
    async confirmedEmails(userIds, call) {
      if (userIds.length === 0) return new Map();
      const r = await clients.client(IdentityService).emailsOf({ userIds: [...userIds].slice(0, 500) }, call as CallOptions);
      return new Map(r.users.filter((u) => u.confirmed && !u.banned && u.email).map((u) => [u.userId, u.email.toLowerCase()]));
    },
    async tiers(userIds, call) {
      if (userIds.length === 0) return {};
      const r = await clients.client(RankingService).tiersOf({ userIds: [...userIds].slice(0, 500) }, call as CallOptions);
      return Object.fromEntries(r.tiers.filter((t) => t.tier).map((t) => [t.userId, t.tier]));
    },
    async eventPost(e, call) {
      const options = { ...(call as CallOptions), headers: { [headers.idempotencyKey]: `community-event-post-${e.eventId}` } };
      const r = await clients.client(ContentService).createPost(
        {
          type: "event",
          audience: e.audience,
          body: e.body,
          societyId: e.societyId ?? "",
          event: { startsAt: e.startsAt.toISOString(), place: e.place ?? "", url: e.url ?? "" },
          media: [],
          ventureId: "",
          pinDays: 0,
        },
        options,
      );
      return r.postId;
    },
    billing: {
      async hostPayoutReady(hostType, hostId, call) {
        const r = await clients.client(BillingService).hostPayoutAccount({ hostType, hostId }, call as CallOptions);
        return r.ready;
      },
      async createTicketCheckout(req, call) {
        const options = { ...(call as CallOptions), headers: { [headers.idempotencyKey]: `ticket-checkout-${req.registrationId}` } };
        const r = await clients.client(BillingService).createTicketCheckout(req, options);
        return {
          checkoutId: r.checkoutId,
          redirectUrl: r.redirectUrl,
          totalPkr: r.totalPkr,
          skilientFeePkr: r.skilientFeePkr,
          gatewayFeePkr: r.gatewayFeePkr,
          netHostPkr: r.netHostPkr,
          expiresAt: r.expiresAt,
        };
      },
      async refundTicketsBatch(req, call) {
        const options = { ...(call as CallOptions), headers: { [headers.idempotencyKey]: `ticket-refund-${req.eventId}-${req.registrationIds.length}` } };
        const r = await clients.client(BillingService).refundTicketsBatch(req, options);
        return { refundedCount: r.refundedCount, totalRefundedPkr: r.totalRefundedPkr };
      },
    },
  };
}
