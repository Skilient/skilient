import type { CallOptions } from "@connectrpc/connect";
import { IdentityService, StaffRole } from "@skilient/contracts/identity/v1/identity_pb";
import { MarketService } from "@skilient/contracts/market/v1/market_pb";
import { PeopleService } from "@skilient/contracts/people/v1/people_pb";
import { TrustService } from "@skilient/contracts/trust/v1/trust_pb";
import type { ClientFactory } from "@skilient/platform";
import type { Role } from "./authorize";

/** What people's ProfileCards says about someone (names never travel in events). */
export interface Card {
  name: string;
  username: string;
  role: string;
  status: string;
  universityId: string;
  graduationYear: number | null;
  onboardingComplete: boolean;
}
export interface UniFacts {
  name: string;
  city: string | null;
  finalYearBatch: number | null;
}
/** Market's facts about organisations and universities, and the caller's own seat (market's BillingSubjects). */
export interface OrgFacts {
  name: string;
  domain: string | null;
  city: string | null;
  status: string;
  /** Active admin and billing members (billing_readers). */
  readers: string[];
  /** Active recruiting seats and open non-billing invites (org_seat_count). */
  seats_used: number;
  live_posts: number;
}
export interface UniSeatFacts {
  /** Whether the university has an owner (claimed). */
  claimed: boolean;
  /** Its owners (billing_readers). */
  readers: string[];
  final_year_requests: unknown[];
}
export interface Seat {
  org: { org_id: string; role: string; status: string; verified: boolean } | null;
  university: { university_id: string; role: string } | null;
}
export interface SubjectFacts {
  orgs: Record<string, OrgFacts>;
  universities: Record<string, UniSeatFacts>;
  seat: Seat;
  /** Organisations whose name or domain matches the staff search. */
  matches: { id: string; name: string; domain: string | null }[];
}

/**
 * Billing's calls to other services: one batch call each, never one per item (CLAUDE.md, "Never"); `call` carries a
 * request on (depth 2) or is a root call from a consumer or a job. A decoration that fails never fails a write, an
 * audit row or a forwarded event: callers settle it to an empty answer.
 */
export interface Ports {
  staffRoles(userIds: readonly string[], call: unknown): Promise<Map<string, Role[]>>;
  cards(userIds: readonly string[], call: unknown): Promise<Map<string, Card>>;
  /** The ids among `userIds` whose name or username matches (people's FilterByName). */
  filterByName(userIds: readonly string[], query: string, call: unknown): Promise<string[]>;
  universityFacts(universityIds: readonly string[], call: unknown): Promise<Map<string, UniFacts>>;
  emails(userIds: readonly string[], call: unknown): Promise<Map<string, string>>;
  subjects(q: { orgIds?: readonly string[]; universityIds?: readonly string[]; userId?: string | null; query?: string }, call: unknown): Promise<SubjectFacts>;
  /** A payment webhook refused or failed, for trust's "Payments" alert (RecordServiceSignal). */
  signal(kind: "billing_webhook_rejected" | "billing_webhook_error", call: unknown): Promise<void>;
}

const ROLE: Partial<Record<StaffRole, Role>> = {
  [StaffRole.MODERATOR]: "moderator",
  [StaffRole.TRUST_REVIEWER]: "trust_reviewer",
  [StaffRole.ACCOUNTS]: "accounts",
  [StaffRole.SUPER_ADMIN]: "super_admin",
};
const opt = (call: unknown) => call as CallOptions;
const cap = (xs: Iterable<string>, n = 500) => [...new Set(xs)].slice(0, n);
export const emptySubjects = (): SubjectFacts => ({ orgs: {}, universities: {}, seat: { org: null, university: null }, matches: [] });

export function ports(clients: ClientFactory): Ports {
  const identity = () => clients.client(IdentityService);
  const people = () => clients.client(PeopleService);
  return {
    async staffRoles(userIds, call) {
      if (userIds.length === 0) return new Map();
      const r = await identity().staffRolesOf({ userIds: cap(userIds) }, opt(call));
      return new Map(r.users.map((u) => [u.userId, u.roles.map((x) => ROLE[x]).filter((x): x is Role => Boolean(x))]));
    },
    async cards(userIds, call) {
      if (userIds.length === 0) return new Map();
      const r = await people().profileCards({ userIds: cap(userIds) }, opt(call));
      return new Map(
        r.users.map((u) => [
          u.userId,
          { name: u.fullName, username: u.username, role: u.role, status: u.status, universityId: u.universityId, graduationYear: u.graduationYear || null, onboardingComplete: u.onboardingComplete },
        ]),
      );
    },
    async filterByName(userIds, query, call) {
      if (userIds.length === 0) return [];
      const r = await people().filterByName({ userIds: cap(userIds, 5000), query, limit: 0 }, opt(call));
      return r.userIds;
    },
    async universityFacts(universityIds, call) {
      if (universityIds.length === 0) return new Map();
      const r = await people().universityFacts({ universityIds: cap(universityIds) }, opt(call));
      return new Map(r.universities.map((u) => [u.id, { name: u.name, city: u.city || null, finalYearBatch: u.finalYearBatch || null }]));
    },
    async emails(userIds, call) {
      if (userIds.length === 0) return new Map();
      const r = await identity().emailsOf({ userIds: cap(userIds) }, opt(call));
      return new Map(r.users.map((u) => [u.userId, u.email]));
    },
    async subjects(q, call) {
      const r = await clients
        .client(MarketService)
        .billingSubjects({ orgIds: cap(q.orgIds ?? []), universityIds: cap(q.universityIds ?? []), userId: q.userId ?? "", query: q.query ?? "" }, opt(call));
      const v = JSON.parse(r.json || "{}") as Partial<SubjectFacts>;
      return { ...emptySubjects(), ...v, seat: { ...emptySubjects().seat, ...(v.seat ?? {}) } };
    },
    async signal(kind, call) {
      await clients.client(TrustService).recordServiceSignal({ kind, value: 1 }, opt(call));
    },
  };
}
