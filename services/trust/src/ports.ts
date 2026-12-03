import type { CallOptions } from "@connectrpc/connect";
import { CommunityService } from "@skilient/contracts/community/v1/community_pb";
import { ContentService } from "@skilient/contracts/content/v1/content_pb";
import { CredentialsService } from "@skilient/contracts/credentials/v1/credentials_pb";
import { IdentityService, StaffRole } from "@skilient/contracts/identity/v1/identity_pb";
import { BillingService } from "@skilient/contracts/billing/v1/billing_pb";
import { MarketService } from "@skilient/contracts/market/v1/market_pb";
import { MediaService } from "@skilient/contracts/media/v1/media_pb";
import { MessagingService } from "@skilient/contracts/messaging/v1/messaging_pb";
import { NotifyService } from "@skilient/contracts/notify/v1/notify_pb";
import { PeopleService } from "@skilient/contracts/people/v1/people_pb";
import { RankingService } from "@skilient/contracts/ranking/v1/ranking_pb";
import { WorkService } from "@skilient/contracts/work/v1/work_pb";
import type { ClientFactory } from "@skilient/platform";
import type { Role } from "./authorize";

/** What people's ProfileCards says about someone. */
export interface Card {
  name: string;
  username: string;
  avatarPath: string;
  department: string;
  universityId: string;
  universityName: string;
  role: string;
  status: string;
  onboarded: boolean;
}

/** One reported thing as its owner describes it (the owners' ReportTargets). */
export interface TargetFact {
  type: string;
  id: string;
  reportable: boolean;
  ownerId: string | null;
  authorId: string | null;
  snapshot: Record<string, unknown>;
}
export interface ContextMessage {
  messageId: string;
  senderId: string;
  body: string;
  hadImage: boolean;
  sentAt: string;
  isReported: boolean;
}

/** A decision another service made that a user may appeal (work's and credentials' AppealSubjects). */
export interface Subject {
  type: string;
  id: string;
  ownerId: string;
  staffId: string | null;
  decidedAt: string;
  deciderRole: Role;
  summary: Record<string, unknown>;
}

/** One item from an owner's staff queue, for the inbox. */
export interface QueueItem {
  queue: string;
  id: string;
  title: string;
  detail: string | null;
  waitingSince: string;
  claimedBy: string | null;
  claimedByName: string | null;
  href: string;
}

const ROLE: Partial<Record<StaffRole, Role>> = {
  [StaffRole.MODERATOR]: "moderator",
  [StaffRole.TRUST_REVIEWER]: "trust_reviewer",
  [StaffRole.ACCOUNTS]: "accounts",
  [StaffRole.SUPER_ADMIN]: "super_admin",
};

/**
 * Trust's calls to other services: one batch call each, never one per item (CLAUDE.md, "Never"); `call` carries a
 * request on (depth 2) or is a root call from a consumer or a job. A decoration that fails never fails a case, an
 * audit row or a forwarded event: callers settle it to an empty answer.
 */
export interface Ports {
  staffRoles(userIds: readonly string[], call: unknown): Promise<Map<string, Role[]>>;
  cards(userIds: readonly string[], call: unknown): Promise<Map<string, Card>>;
  usernames(names: readonly string[], call: unknown): Promise<Map<string, string>>;
  /** Students whose name contains the query or whose username starts with it (people's StudentsByName). */
  studentsByName(query: string, limit: number, call: unknown): Promise<string[]>;
  /** Confirmed accounts for addresses (identity's ResolveEmails). */
  accountsByEmail(emails: readonly string[], call: unknown): Promise<Map<string, string>>;
  /** Addresses of accounts (identity's EmailsOf). */
  emails(userIds: readonly string[], call: unknown): Promise<Map<string, string>>;
  sanctionIdentity(input: { userId: string; kind: string; until: string; reason: string; sanctionId: string }, call: unknown): Promise<void>;
  liftIdentity(input: { userId: string; sanctionId: string; reason: string }, call: unknown): Promise<void>;
  /** What was reported, from its owner (one call to the owner of `type`). */
  reportTargets(owner: string, viewerId: string, targets: { type: string; id: string }[], contextIds: string[], call: unknown): Promise<{ facts: TargetFact[]; messages: ContextMessage[] }>;
  appealSubjects(owner: "work" | "credentials", q: { userId: string; subjects: { type: string; id: string }[] }, call: unknown): Promise<Subject[]>;
  /** The evidence and society queues for the inbox, each owner's queue read once. */
  queues(which: { trustReviewer: boolean; accounts?: boolean }, call: unknown): Promise<QueueItem[]>;
  /** The organisations a user administers (market's AppealSubjects): their organisations' sanctions are theirs to appeal. */
  adminOf(userId: string, call: unknown): Promise<Map<string, string>>;
  queueOpsAlert(alert: { key: string; state: string; title: string; detail: string; since: string; recipients: string[] }, call: unknown): Promise<void>;
  /** Whether a feedback screenshot is stored and whose (media's CheckFiles). */
  checkFeedbackFile(path: string, call: unknown): Promise<{ stored: boolean; ownerId: string }>;
  feedbackLink(path: string, call: unknown): Promise<string | null>;
}

const opt = (call: unknown) => call as CallOptions;
const cap = (xs: Iterable<string>, n = 500) => [...new Set(xs)].slice(0, n);
const orNull = (s: string) => (s === "" ? null : s);
const parseJson = (s: string): Record<string, unknown> => {
  try {
    const v = JSON.parse(s || "{}") as unknown;
    return v && typeof v === "object" && !Array.isArray(v) ? (v as Record<string, unknown>) : {};
  } catch {
    return {};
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
const str = (v: unknown) => (typeof v === "string" ? v : v == null ? null : String(v));

/** Which service owns each report target. */
export const TARGET_OWNER: Record<string, string> = {
  post: "content",
  comment: "content",
  message: "messaging",
  profile: "people",
  venture: "work",
  swap: "work",
  society: "community",
  event: "community",
  event_registration: "community",
  record_entry: "credentials",
};

export function ports(clients: ClientFactory): Ports {
  const identity = () => clients.client(IdentityService);
  return {
    async staffRoles(userIds, call) {
      if (userIds.length === 0) return new Map();
      const r = await identity().staffRolesOf({ userIds: cap(userIds) }, opt(call));
      return new Map(r.users.map((u) => [u.userId, u.roles.map((x) => ROLE[x]).filter((x): x is Role => Boolean(x))]));
    },
    async cards(userIds, call) {
      if (userIds.length === 0) return new Map();
      const r = await clients.client(PeopleService).profileCards({ userIds: cap(userIds) }, opt(call));
      return new Map(
        r.users.map((u) => [
          u.userId,
          {
            name: u.fullName,
            username: u.username,
            avatarPath: u.avatarPath,
            department: u.department,
            universityId: u.universityId,
            universityName: u.universityName,
            role: u.role,
            status: u.status,
            onboarded: u.onboardingComplete,
          },
        ]),
      );
    },
    async usernames(names, call) {
      if (names.length === 0) return new Map();
      const r = await clients.client(PeopleService).resolveUsernames({ usernames: cap(names) }, opt(call));
      return new Map(r.users.map((u) => [u.username, u.userId]));
    },
    async studentsByName(query, limit, call) {
      if (!query.trim()) return [];
      const r = await clients.client(PeopleService).studentsByName({ query, limit }, opt(call));
      return [...r.userIds];
    },
    async accountsByEmail(emails, call) {
      if (emails.length === 0) return new Map();
      const r = await identity().resolveEmails({ emails: cap(emails, 50) }, opt(call));
      return new Map(r.emails.filter((e) => e.userId).map((e) => [e.email, e.userId]));
    },
    async emails(userIds, call) {
      if (userIds.length === 0) return new Map();
      const r = await identity().emailsOf({ userIds: cap(userIds) }, opt(call));
      return new Map(r.users.filter((u) => u.email).map((u) => [u.userId, u.email]));
    },
    async sanctionIdentity(input, call) {
      await identity().sanctionUser({ userId: input.userId, kind: input.kind, until: input.until, reason: input.reason, sanctionId: input.sanctionId }, opt(call));
    },
    async liftIdentity(input, call) {
      await identity().liftSanction({ userId: input.userId, sanctionId: input.sanctionId, reason: input.reason }, opt(call));
    },
    async reportTargets(owner, viewerId, targets, contextIds, call) {
      const req = { viewerId, targets };
      const toFacts = (facts: { type: string; id: string; reportable: boolean; ownerId: string; authorId: string; snapshotJson: string }[]): TargetFact[] =>
        facts.map((f) => ({ type: f.type, id: f.id, reportable: f.reportable, ownerId: orNull(f.ownerId), authorId: orNull(f.authorId), snapshot: parseJson(f.snapshotJson) }));
      switch (owner) {
        case "content":
          return { facts: toFacts((await clients.client(ContentService).reportTargets(req, opt(call))).facts), messages: [] };
        case "people":
          return { facts: toFacts((await clients.client(PeopleService).reportTargets(req, opt(call))).facts), messages: [] };
        case "work":
          return { facts: toFacts((await clients.client(WorkService).reportTargets(req, opt(call))).facts), messages: [] };
        case "community":
          return { facts: toFacts((await clients.client(CommunityService).reportTargets(req, opt(call))).facts), messages: [] };
        case "credentials":
          return { facts: toFacts((await clients.client(CredentialsService).reportTargets(req, opt(call))).facts), messages: [] };
        case "messaging": {
          const r = await clients.client(MessagingService).reportTargets({ ...req, contextIds }, opt(call));
          return {
            facts: toFacts(r.facts),
            messages: r.messages.map((m) => ({ messageId: m.messageId, senderId: m.senderId, body: m.body, hadImage: m.hadImage, sentAt: m.sentAt, isReported: m.isReported })),
          };
        }
        default:
          return { facts: [], messages: [] };
      }
    },
    async appealSubjects(owner, q, call) {
      const client = owner === "work" ? clients.client(WorkService) : clients.client(CredentialsService);
      const r = await client.appealSubjects({ userId: q.userId, subjects: q.subjects }, opt(call));
      return r.subjects.map((s) => ({
        type: s.type,
        id: s.id,
        ownerId: s.ownerId,
        staffId: orNull(s.staffId),
        decidedAt: s.decidedAt,
        deciderRole: (s.deciderRole || "trust_reviewer") as Role,
        summary: parseJson(s.summaryJson),
      }));
    },
    async adminOf(userId, call) {
      const r = await clients.client(MarketService).appealSubjects({ userId, subjectsJson: "[]" }, opt(call));
      const v = parseJson(r.json)["admin_of"];
      return new Map((Array.isArray(v) ? (v as { org_id: string; name: string }[]) : []).map((o) => [o.org_id, o.name]));
    },
    async queues(which, call) {
      // Market's organisations, university claims and domains (accounts staff, W11).
      const market = which.accounts
        ? clients
            .client(MarketService)
            .opsInboxQueues({}, opt(call))
            .then((r) =>
              parseList(r.json).map((i) => ({
                queue: String(i["queue"]),
                id: String(i["id"]),
                title: str(i["title"]) ?? "",
                detail: str(i["detail"]),
                waitingSince: str(i["waiting_since"]) ?? "",
                claimedBy: null,
                claimedByName: null,
                href: String(i["href"]),
              })),
            )
            .catch(() => [] as QueueItem[])
        : Promise.resolve([] as QueueItem[]);
      // Billing's open tasks (accounts staff, W12).
      const billing = which.accounts
        ? clients
            .client(BillingService)
            .opsInboxQueues({}, opt(call))
            .then((r) =>
              parseList(r.json).map((i) => ({
                queue: String(i["queue"]),
                id: String(i["id"]),
                title: str(i["title"]) ?? "",
                detail: str(i["detail"]),
                waitingSince: str(i["waiting_since"]) ?? "",
                claimedBy: null,
                claimedByName: null,
                href: String(i["href"]),
              })),
            )
            .catch(() => [] as QueueItem[])
        : Promise.resolve([] as QueueItem[]);
      if (!which.trustReviewer) return [...(await market), ...(await billing)];
      const work = clients.client(WorkService);
      const settle = <T>(p: Promise<T>, fallback: T) => p.catch(() => fallback);
      const [creds, checks, flags, ranking, societies] = await Promise.all([
        settle(work.opsCredentialQueue({ status: "pending" }, opt(call)).then((r) => parseList(r.json)), []),
        settle(work.opsCodeCheckQueue({ status: "submitted" }, opt(call)).then((r) => parseList(r.json)), []),
        settle(work.opsReviewFlagQueue({ status: "open" }, opt(call)).then((r) => parseList(r.json)), []),
        settle(clients.client(RankingService).rankingFlagQueue({ status: "open" }, opt(call)).then((r) => r.flags), []),
        settle(clients.client(CommunityService).opsSocieties({ status: "open" }, opt(call)).then((r) => parseList(r.json)), []),
      ]);
      const out: QueueItem[] = [...(await market), ...(await billing)];
      for (const c of creds)
        out.push({ queue: "credentials", id: String(c["id"]), title: str(c["title"]) ?? "", detail: str(c["issuer"]), waitingSince: str(c["created_at"]) ?? "", claimedBy: str(c["claimed_by"]), claimedByName: null, href: `/ops/evidence/credentials/${String(c["id"])}` });
      for (const f of flags)
        out.push({ queue: "github_flags", id: String(f["id"]), title: str(f["kind"]) ?? "", detail: null, waitingSince: str(f["created_at"]) ?? "", claimedBy: str(f["claimed_by"]), claimedByName: null, href: `/ops/evidence/flags/${String(f["id"])}` });
      for (const c of checks)
        out.push({ queue: "code_checks", id: String(c["id"]), title: str(c["skill_name"]) ?? "", detail: null, waitingSince: str(c["submitted_at"]) ?? "", claimedBy: str(c["claimed_by"]), claimedByName: null, href: `/ops/evidence/code-checks/${String(c["id"])}` });
      for (const f of ranking)
        out.push({ queue: "ranking_flags", id: f.id, title: f.kind, detail: null, waitingSince: f.createdAt, claimedBy: orNull(f.claimedBy), claimedByName: null, href: `/ops/evidence/ranking/${f.id}` });
      for (const s of societies)
        out.push({
          queue: "societies",
          id: String(s["society_id"]),
          title: str(s["name"]) ?? "",
          detail: null,
          waitingSince: str(s["created_at"]) ?? "",
          claimedBy: s["mine"] === true ? "me" : s["claimed_by"] ? "other" : null,
          claimedByName: str(s["claimed_by"]),
          href: `/ops/societies/${String(s["society_id"])}`,
        });
      return out;
    },
    async queueOpsAlert(alert, call) {
      await clients.client(NotifyService).queueOpsAlert(alert, opt(call));
    },
    async checkFeedbackFile(path, call) {
      const r = await clients.client(MediaService).checkFiles({ bucket: "feedback", paths: [path] }, opt(call));
      const f = r.files.find((x) => x.path === path);
      return { stored: Boolean(f?.stored), ownerId: f?.ownerId ?? "" };
    },
    async feedbackLink(path, call) {
      const r = await clients.client(MediaService).downloadLinks({ bucket: "feedback", paths: [path], ttlSeconds: 600 }, opt(call));
      return r.links.find((l) => l.path === path)?.url ?? null;
    },
  };
}
