import type { CallOptions } from "@connectrpc/connect";
import { CommunityService } from "@skilient/contracts/community/v1/community_pb";
import { ContentService } from "@skilient/contracts/content/v1/content_pb";
import { CredentialsService } from "@skilient/contracts/credentials/v1/credentials_pb";
import { IdentityService, StaffRole } from "@skilient/contracts/identity/v1/identity_pb";
import { MediaService } from "@skilient/contracts/media/v1/media_pb";
import { MessagingService } from "@skilient/contracts/messaging/v1/messaging_pb";
import { NotifyService } from "@skilient/contracts/notify/v1/notify_pb";
import { PeopleService } from "@skilient/contracts/people/v1/people_pb";
import { RankingService } from "@skilient/contracts/ranking/v1/ranking_pb";
import { TrustService } from "@skilient/contracts/trust/v1/trust_pb";
import { WorkService } from "@skilient/contracts/work/v1/work_pb";
import { refusalReason, type ClientFactory } from "@skilient/platform";
import { BillingService } from "@skilient/contracts/billing/v1/billing_pb";
import { refused } from "./refusals";
import type { Role } from "./authorize";
import type { Item } from "./store/openings";

/** What people's ProfileCards says about someone (names and text never travel in events). */
export interface Card {
  name: string;
  username: string;
  avatarPath: string;
  department: string;
  graduationYear: number | null;
  universityId: string;
  role: string;
  status: string;
  onboardingComplete: boolean;
}
export interface Account {
  email: string;
  confirmed: boolean;
  banned: boolean;
  twoFactor: boolean;
}
export interface Uni {
  id: string;
  name: string;
  slug: string;
  live: boolean;
}
export interface UniFacts extends Uni {
  city: string | null;
  finalYearBatch: number | null;
  domains: { domain: string; kind: string; source: string }[];
  departments: { id: string; name: string; students: number; programmes: { id: string; name: string }[] }[];
  unassigned: number;
  students: number;
}
export interface Tier {
  tier: string;
  ranked: boolean;
  percentile: number | null;
}
export interface SkillRow {
  skill: string;
  level: number;
  checked: boolean;
  ai: boolean;
}
export interface RecruiterCv {
  cv: Record<string, unknown> | null;
  latestCode: string | null;
  shared: boolean;
  record: Record<string, unknown> | null;
  userId: string | null;
}
export interface HideFacts {
  inFeed: boolean;
  alreadyHidden: boolean;
  authorId: string | null;
  postId: string | null;
  snapshot: Record<string, unknown>;
}

/**
 * Market's calls to other services: one batch call each, never one per item (CLAUDE.md, "Never"); `call` carries a
 * request on (depth 2) or is a root call from a consumer or a job. A decoration that fails never fails a write, an
 * audit row or a forwarded event: callers settle it to an empty answer.
 */
export interface Ports {
  /** Spends n contact credits in billing (ConsumeQuota); billing's refusal comes through as market's wording. */
  spendCredits(orgId: string, n: number, call: unknown): Promise<void>;
  /** Gives back what a failed write spent (ReleaseQuota). */
  giveBackCredits(orgId: string, n: number, call: unknown): Promise<void>;
  staffRoles(userIds: readonly string[], call: unknown): Promise<Map<string, Role[]>>;
  cards(userIds: readonly string[], call: unknown): Promise<Map<string, Card>>;
  /** Username to id (people's ResolveUsernames). */
  usernames(names: readonly string[], call: unknown): Promise<Map<string, string>>;
  /** The ids among `userIds` whose name or username matches (people's FilterByName). */
  filterByName(userIds: readonly string[], query: string, call: unknown): Promise<string[]>;
  /** Whether `a` and `b` block each other (people's Relations). */
  blocked(a: string, b: string, call: unknown): Promise<boolean>;
  accounts(userIds: readonly string[], call: unknown): Promise<Map<string, Account>>;
  accountsByEmail(emails: readonly string[], call: unknown): Promise<Map<string, string>>;
  personalDomains(domains: readonly string[], call: unknown): Promise<Set<string>>;
  universities(call: unknown): Promise<Map<string, Uni>>;
  /** Universities that own an email domain (people's ListUniversities). */
  universitiesOfDomain(domain: string, call: unknown): Promise<string[]>;
  universityFacts(universityIds: readonly string[], call: unknown): Promise<Map<string, UniFacts>>;
  saveDepartment(input: { universityId: string; id: string; name: string }, call: unknown): Promise<string>;
  deleteDepartment(input: { universityId: string; id: string }, call: unknown): Promise<void>;
  saveProgramme(input: { universityId: string; id: string; departmentId: string; name: string }, call: unknown): Promise<string>;
  deleteProgramme(input: { universityId: string; id: string }, call: unknown): Promise<void>;
  /** People's staff methods, with the caller's staff token (accounts with two-factor). */
  addUniDomain(input: { universityId: string; domain: string; kind: string; reason: string }, call: unknown): Promise<void>;
  setFinalYearBatch(input: { universityId: string; year: number | null; reason: string }, call: unknown): Promise<void>;
  tiers(userIds: readonly string[], call: unknown): Promise<Map<string, Tier>>;
  examPeriods(universityId: string, call: unknown): Promise<{ id: string; starts_on: string; ends_on: string; reason: string }[]>;
  addExamPeriod(input: { universityId: string; actorId: string; startsOn: string; endsOn: string; reason: string }, call: unknown): Promise<string>;
  removeExamPeriod(input: { universityId: string; id: string; reason: string }, call: unknown): Promise<{ starts_on: string; ends_on: string }>;
  skills(userIds: readonly string[], call: unknown): Promise<Map<string, SkillRow[]>>;
  catalogue(call: unknown): Promise<{ id: string; name: string; category: string }[]>;
  cvFacts(userId: string, call: unknown): Promise<Record<string, unknown>>;
  ventureCards(viewerId: string, ventureIds: readonly string[], call: unknown): Promise<Map<string, Record<string, unknown>>>;
  /** Work's Openings items for a student (venture roles, paths, swaps, the week's new ventures). */
  openingItems(userId: string, categories: readonly string[], call: unknown): Promise<Map<string, Item[]>>;
  recruiterCv(q: { userId: string; code: string }, call: unknown): Promise<RecruiterCv>;
  openContactThread(input: { studentId: string; recruiterId: string; orgId: string; openingMessage: string; openingSentAt: string }, call: unknown): Promise<string>;
  closeThread(threadId: string, call: unknown): Promise<void>;
  postAnnouncement(input: { authorId: string; universityId: string; body: string; category: string; expiresDays: number; pinDays: number; departmentIds: string[]; batches: number[] }, call: unknown): Promise<string>;
  endAnnouncement(universityId: string, postId: string, call: unknown): Promise<void>;
  announcements(input: { universityId: string; postIds: string[] }, call: unknown): Promise<Record<string, unknown>[]>;
  hideTarget(input: { universityId: string; targetType: string; targetId: string }, call: unknown): Promise<HideFacts | null>;
  openUniversityCase(input: { targetType: string; targetId: string; ownerId: string; snapshot: Record<string, unknown>; universityId: string; reason: string }, call: unknown): Promise<string>;
  lastActive(userIds: readonly string[], call: unknown): Promise<Map<string, Date>>;
  /** Community's titles: events, induction rounds and their societies (NoticeFacts). */
  communityTitles(q: { eventIds: string[]; roundIds: string[]; societyIds: string[] }, call: unknown): Promise<{ events: Map<string, { title: string; startsAt: string; societyId: string }>; rounds: Map<string, { title: string; deadline: string }>; societies: Map<string, { name: string; slug: string }> }>;
  checkFiles(bucket: string, paths: readonly string[], call: unknown): Promise<Map<string, { stored: boolean; ownerId: string; bytes: number; mime: string }>>;
  downloadLinks(bucket: string, paths: readonly string[], call: unknown): Promise<Map<string, string>>;
}

const ROLE: Partial<Record<StaffRole, Role>> = {
  [StaffRole.MODERATOR]: "moderator",
  [StaffRole.TRUST_REVIEWER]: "trust_reviewer",
  [StaffRole.ACCOUNTS]: "accounts",
  [StaffRole.SUPER_ADMIN]: "super_admin",
};
const opt = (call: unknown) => call as CallOptions;
const cap = (xs: Iterable<string>, n = 500) => [...new Set(xs)].slice(0, n);
const parseObj = (s: string): Record<string, unknown> | null => {
  try {
    const v = JSON.parse(s || "null") as unknown;
    return v && typeof v === "object" && !Array.isArray(v) ? (v as Record<string, unknown>) : null;
  } catch {
    return null;
  }
};
const parseList = (s: string): Record<string, unknown>[] => {
  try {
    const v = JSON.parse(s || "[]") as unknown;
    return Array.isArray(v) ? (v as Record<string, unknown>[]) : [];
  } catch {
    return [];
  }
};

export function ports(clients: ClientFactory): Ports {
  const identity = () => clients.client(IdentityService);
  const people = () => clients.client(PeopleService);
  const ranking = () => clients.client(RankingService);
  const work = () => clients.client(WorkService);
  const content = () => clients.client(ContentService);
  const media = () => clients.client(MediaService);
  const billing = () => clients.client(BillingService);
  return {
    async spendCredits(orgId, n, call) {
      try {
        await billing().consumeQuota({ subjectId: orgId, key: "contact.credits", amount: n }, opt(call));
      } catch (e) {
        const reason = refusalReason(e);
        if (reason === "pay_the_overdue_hiring_fee_invoice_before_sendin") throw refused("pay_the_overdue_hiring_fee_invoice_before_sendin");
        if (reason === "you_ve_used_this_period_s_allowance") throw refused("quota_used_up");
        if (reason === "this_isn_t_included_in_your_plan") throw refused("upgrade_required");
        throw e;
      }
    },
    async giveBackCredits(orgId, n, call) {
      await billing().releaseQuota({ subjectId: orgId, key: "contact.credits", amount: n }, opt(call));
    },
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
          {
            name: u.fullName,
            username: u.username,
            avatarPath: u.avatarPath,
            department: u.department,
            graduationYear: u.graduationYear || null,
            universityId: u.universityId,
            role: u.role,
            status: u.status,
            onboardingComplete: u.onboardingComplete,
          },
        ]),
      );
    },
    async usernames(names, call) {
      if (names.length === 0) return new Map();
      const r = await people().resolveUsernames({ usernames: cap(names, 100) }, opt(call));
      return new Map(r.users.map((u) => [u.username, u.userId]));
    },
    async filterByName(userIds, query, call) {
      if (userIds.length === 0) return [];
      const r = await people().filterByName({ userIds: cap(userIds, 5000), query, limit: 0 }, opt(call));
      return r.userIds;
    },
    async blocked(a, b, call) {
      const r = await people().relations({ userId: a, otherIds: [b] }, opt(call));
      return r.others.some((x) => x.otherId === b && x.blocked);
    },
    async accounts(userIds, call) {
      if (userIds.length === 0) return new Map();
      const r = await identity().emailsOf({ userIds: cap(userIds) }, opt(call));
      return new Map(r.users.map((u) => [u.userId, { email: u.email, confirmed: u.confirmed, banned: u.banned, twoFactor: u.twoFactor }]));
    },
    async accountsByEmail(emails, call) {
      if (emails.length === 0) return new Map();
      const r = await identity().resolveEmails({ emails: cap(emails, 50) }, opt(call));
      return new Map(r.emails.filter((u) => u.userId).map((u) => [u.email, u.userId]));
    },
    async personalDomains(domains, call) {
      if (domains.length === 0) return new Set();
      const r = await identity().checkEmailDomains({ domains: cap(domains, 50) }, opt(call));
      return new Set(r.domains.filter((d) => d.personal).map((d) => d.domain));
    },
    async universities(call) {
      const r = await people().listUniversities({ domain: "" }, opt(call));
      return new Map(r.universities.map((u) => [u.id, { id: u.id, name: u.name, slug: u.slug, live: u.live }]));
    },
    async universitiesOfDomain(domain, call) {
      const r = await people().listUniversities({ domain }, opt(call));
      return r.universities.map((u) => u.id);
    },
    async universityFacts(universityIds, call) {
      if (universityIds.length === 0) return new Map();
      const r = await people().universityFacts({ universityIds: cap(universityIds) }, opt(call));
      return new Map(
        r.universities.map((u) => [
          u.id,
          {
            id: u.id,
            name: u.name,
            slug: u.slug,
            live: u.live,
            city: u.city || null,
            finalYearBatch: u.finalYearBatch || null,
            domains: u.domains.map((d) => ({ domain: d.domain, kind: d.kind, source: d.source })),
            departments: u.departments.map((d) => ({ id: d.id, name: d.name, students: d.students, programmes: d.programmes.map((p) => ({ id: p.id, name: p.name })) })),
            unassigned: u.unassigned,
            students: u.students,
          },
        ]),
      );
    },
    async saveDepartment(input, call) {
      return (await people().saveDepartment(input, opt(call))).id;
    },
    async deleteDepartment(input, call) {
      await people().deleteDepartment(input, opt(call));
    },
    async saveProgramme(input, call) {
      return (await people().saveProgramme(input, opt(call))).id;
    },
    async deleteProgramme(input, call) {
      await people().deleteProgramme(input, opt(call));
    },
    async addUniDomain(input, call) {
      await people().opsAddUniDomain(input, opt(call));
    },
    async setFinalYearBatch(input, call) {
      await people().opsSetFinalYearBatch({ universityId: input.universityId, batch: input.year ?? 0, reason: input.reason }, opt(call));
    },
    async tiers(userIds, call) {
      if (userIds.length === 0) return new Map();
      const r = await ranking().tiersOf({ userIds: cap(userIds) }, opt(call));
      return new Map(r.tiers.map((t) => [t.userId, { tier: t.tier, ranked: t.ranked, percentile: t.percentile ?? null }]));
    },
    async examPeriods(universityId, call) {
      const r = await ranking().uniExamPeriods({ universityId }, opt(call));
      return r.periods.map((p) => ({ id: p.id, starts_on: p.startsOn, ends_on: p.endsOn, reason: p.reason }));
    },
    async addExamPeriod(input, call) {
      return (await ranking().uniAddExamPeriod(input, opt(call))).id;
    },
    async removeExamPeriod(input, call) {
      const r = await ranking().uniRemoveExamPeriod(input, opt(call));
      return { starts_on: r.startsOn, ends_on: r.endsOn };
    },
    async skills(userIds, call) {
      if (userIds.length === 0) return new Map();
      const out = new Map<string, SkillRow[]>();
      for (let i = 0; i < userIds.length; i += 500) {
        const r = await work().skillsOf({ userIds: [...userIds].slice(i, i + 500) }, opt(call));
        for (const e of r.skills) out.set(e.userId, [...(out.get(e.userId) ?? []), { skill: e.skillId, level: e.level, checked: e.codeCheckPassed, ai: e.aiAssisted }]);
      }
      return out;
    },
    async catalogue(call) {
      const r = await work().skillCatalogue({}, opt(call));
      return r.skills.map((s) => ({ id: s.id, name: s.name, category: s.category }));
    },
    async cvFacts(userId, call) {
      return parseObj((await work().cvFacts({ userId }, opt(call))).json) ?? {};
    },
    async ventureCards(viewerId, ventureIds, call) {
      if (ventureIds.length === 0) return new Map();
      const r = await work().ventureCards({ viewerId, ventureIds: cap(ventureIds, 200) }, opt(call));
      return new Map(r.cards.map((v) => [v.id, { id: v.id, title: v.title, type: v.type, status: v.status }]));
    },
    async openingItems(userId, categories, call) {
      const r = await work().openingItems({ userId, categories: [...categories] }, opt(call));
      const out = new Map<string, Item[]>(categories.map((c) => [c, []]));
      for (const i of r.items)
        out.get(i.category)?.push({
          id: i.id || null,
          kind: i.kind,
          title: i.title,
          host: i.host || null,
          detail: i.detail || null,
          href: i.href,
          deadline: i.deadline || null,
          created_at: i.createdAt || null,
          matched: i.matched,
        });
      return out;
    },
    async recruiterCv(q, call) {
      const r = await clients.client(CredentialsService).recruiterCv(q, opt(call));
      return { cv: parseObj(r.cvJson), latestCode: r.latestCode || null, shared: r.shared, record: parseObj(r.recordJson), userId: r.userId || null };
    },
    async openContactThread(input, call) {
      return (await clients.client(MessagingService).openContactThread(input, opt(call))).threadId;
    },
    async closeThread(threadId, call) {
      await clients.client(MessagingService).closeThread({ threadId }, opt(call));
    },
    async postAnnouncement(input, call) {
      return (await content().postUniversityAnnouncement(input, opt(call))).postId;
    },
    async endAnnouncement(universityId, postId, call) {
      await content().endUniversityAnnouncement({ universityId, postId }, opt(call));
    },
    async announcements(input, call) {
      return parseList((await content().universityAnnouncements(input, opt(call))).json);
    },
    async hideTarget(input, call) {
      const r = await content().universityHideTarget(input, opt(call));
      if (!r.found) return null;
      return { inFeed: r.inFeed, alreadyHidden: r.alreadyHidden, authorId: r.authorId || null, postId: r.postId || null, snapshot: parseObj(r.snapshotJson) ?? {} };
    },
    async openUniversityCase(input, call) {
      const r = await clients.client(TrustService).openUniversityCase({ ...input, snapshotJson: JSON.stringify(input.snapshot) }, opt(call));
      return r.caseId;
    },
    async lastActive(userIds, call) {
      if (userIds.length === 0) return new Map();
      const out = new Map<string, Date>();
      for (let i = 0; i < userIds.length; i += 500) {
        const r = await clients.client(NotifyService).lastActive({ userIds: [...userIds].slice(i, i + 500) }, opt(call));
        for (const u of r.users) if (u.lastActiveAt) out.set(u.userId, new Date(u.lastActiveAt));
      }
      return out;
    },
    async communityTitles(q, call) {
      if (q.eventIds.length === 0 && q.roundIds.length === 0 && q.societyIds.length === 0) return { events: new Map(), rounds: new Map(), societies: new Map() };
      const r = await clients.client(CommunityService).noticeFacts({ eventIds: cap(q.eventIds), roundIds: cap(q.roundIds), societyIds: cap(q.societyIds) }, opt(call));
      return {
        events: new Map(r.events.map((e) => [e.id, { title: e.title, startsAt: e.startsAt, societyId: e.societyId }])),
        rounds: new Map(r.rounds.map((x) => [x.id, { title: x.title, deadline: x.deadline }])),
        societies: new Map(r.societies.map((s) => [s.id, { name: s.name, slug: s.slug }])),
      };
    },
    async checkFiles(bucket, paths, call) {
      if (paths.length === 0) return new Map();
      const r = await media().checkFiles({ bucket, paths: cap(paths) }, opt(call));
      return new Map(r.files.map((f) => [f.path, { stored: f.stored, ownerId: f.ownerId, bytes: Number(f.bytes), mime: f.mime }]));
    },
    async downloadLinks(bucket, paths, call) {
      if (paths.length === 0) return new Map();
      const r = await media().downloadLinks({ bucket, paths: cap(paths), ttlSeconds: 600 }, opt(call));
      return new Map(r.links.map((l) => [l.path, l.url]));
    },
  };
}
