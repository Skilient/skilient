import "server-only";

import { cache } from "react";
import type { VentureSummary } from "@skilient/contracts/work/v1/work_pb";
import { cardsFor } from "@/lib/data/person-cards";
import { isRefusal, parseJson } from "@/lib/data/service-errors";
import { people } from "@/lib/services/people";
import { viewerId } from "@/lib/services/server";
import { work } from "@/lib/services/work";
import { publicImageUrl } from "@/lib/storage";

/**
 * Venture reads (PRD 5.7, 5.28), from work (W13). Work decides who sees what; these only shape its answers for
 * the screens, with names and faces from people's ProfileCards in one batch per read.
 */

export type VentureType = "project" | "startup";
export type VentureStatus = "recruiting" | "in_progress" | "completed" | "abandoned";
export type VentureVisibility = "public" | "university" | "unlisted";
export type VentureStage = "idea" | "prototype" | "launched" | "revenue";
export type TeamRole = "lead" | "developer" | "designer" | "researcher" | "other";
type ApplicationStatus = "pending" | "accepted" | "declined" | "withdrawn" | "closed";

export interface VentureRow {
  id: string;
  type: VentureType;
  title: string;
  summary: string;
  status: VentureStatus;
  visibility: VentureVisibility;
  stage: VentureStage | null;
  skills: { id: string; name: string }[];
  universityName: string;
  owner: { username: string | null; name: string };
  members: number;
  teamSize: number;
  openSlots: number;
  createdAt: string;
}

export async function skillNames(ids: string[]): Promise<Map<string, string>> {
  const unique = [...new Set(ids)];
  if (!unique.length) return new Map();
  const r = await (await work()).skillCatalogue({ skillIds: unique });
  return new Map(r.skills.map((s) => [s.id, s.name]));
}

export interface BrowseFilters {
  type: VentureType;
  status?: VentureStatus | null;
  openRoles?: boolean;
  myUniversity?: boolean;
  before?: string | null;
}

export const PAGE_SIZE = 20;

export async function browseVentures(f: BrowseFilters): Promise<VentureRow[]> {
  const r = await (await work()).browseVentures({
    type: f.type,
    status: f.status ?? "",
    openRoles: f.openRoles ?? false,
    myUniversity: f.myUniversity ?? false,
    before: f.before ?? "",
    limit: PAGE_SIZE,
  });
  return ventureRows(r.ventures);
}

/** Work's venture summaries as the cards the lists show: skill names, the owner's card and the university's name. */
export async function ventureRows(summaries: VentureSummary[]): Promise<VentureRow[]> {
  const [names, cards, universities] = await Promise.all([
    skillNames(summaries.flatMap((v) => v.skillIds)),
    cardsFor(summaries.map((v) => v.ownerId)),
    universityNames(summaries.map((v) => v.universityId)),
  ]);
  return summaries.map((v) => ({
    id: v.id,
    type: v.type as VentureType,
    title: v.title,
    summary: v.summary,
    status: v.status as VentureStatus,
    visibility: v.visibility as VentureVisibility,
    stage: (v.stage || null) as VentureStage | null,
    skills: v.skillIds.filter((id) => names.has(id)).map((id) => ({ id, name: names.get(id)! })),
    universityName: universities.get(v.universityId) ?? "",
    owner: { username: cards.get(v.ownerId)?.username ?? null, name: cards.get(v.ownerId)?.name ?? "A Skilient student" },
    members: v.members,
    teamSize: v.teamSize,
    openSlots: v.openSlots,
    createdAt: v.createdAt,
  }));
}

/** University names for a page of ventures: the owners' cards carry theirs, which is the venture's. */
async function universityNames(ids: string[]): Promise<Map<string, string>> {
  const unique = [...new Set(ids.filter(Boolean))];
  if (!unique.length) return new Map();
  const r = await (await people()).listUniversities({});
  const all = new Map(r.universities.map((u) => [u.id, u.name]));
  return new Map(unique.map((id) => [id, all.get(id) ?? ""]));
}

export interface TeamMember {
  userId: string;
  username: string | null;
  fullName: string;
  avatarUrl: string | null;
  teamRole: TeamRole;
  joinedAt: string;
  isOwner: boolean;
}

export interface VentureRole {
  id: string;
  title: string;
  skills: { id: string; name: string }[];
  slots: number;
  filled: number;
}

export const REAPPLY_COOLDOWN_DAYS = 7;
const REAPPLY_COOLDOWN_MS = REAPPLY_COOLDOWN_DAYS * 86_400_000;

export interface DeclinedApplication {
  roleId: string | null;
  roleTitle: string | null;
  decidedAt: string;
  cooldownUntil: string;
  inCooldown: boolean;
}

export interface VentureDetail {
  id: string;
  type: VentureType;
  title: string;
  description: string;
  status: VentureStatus;
  visibility: VentureVisibility;
  stage: VentureStage | null;
  pitchUrl: string | null;
  affiliation: string | null;
  skills: { id: string; name: string }[];
  teamSize: number;
  repoFullName: string | null;
  createdAt: string;
  completedAt: string | null;
  ownerId: string;
  team: TeamMember[];
  roles: VentureRole[];
  questions: { position: number; body: string }[];
  counts: { members: number; followers: number; deliverables: number; updates: number };
  viewer: {
    userId: string;
    isOwner: boolean;
    isMember: boolean;
    /** Opened by link only (Unlisted, not a member or invitee). */
    byLinkOnly: boolean;
    following: boolean;
    pendingApplicationId: string | null;
    inviteId: string | null;
    sameUniversity: boolean;
    declinedApplications?: DeclinedApplication[];
  };
}

/** One venture as the signed-in viewer may see it; null when it doesn't exist for them. */
export const getVenture = cache(async (id: string): Promise<VentureDetail | null> => {
  if (!/^[0-9a-f-]{36}$/i.test(id)) return null;
  const userId = await viewerId();
  if (!userId) return null;
  const r = await (await work()).getVenture({ ventureId: id }).catch((error: unknown) => {
    if (isRefusal(error, "not_found", "forbidden")) return null;
    throw error;
  });
  const v = r?.venture;
  if (!r || !v) return null;
  const roleSkillIds = r.roles.flatMap((x) => x.skillIds);
  const [names, cards] = await Promise.all([skillNames([...v.skillIds, ...roleSkillIds]), cardsFor(r.team.map((m) => m.userId))]);
  const toSkills = (ids: string[]) => ids.filter((s) => names.has(s)).map((s) => ({ id: s, name: names.get(s)! }));
  const team: TeamMember[] = r.team.map((m) => {
    const c = cards.get(m.userId);
    return {
      userId: m.userId,
      username: c?.username ?? null,
      fullName: c?.name ?? "A Skilient student",
      avatarUrl: m.profileVisible ? (c?.avatarUrl ?? null) : null,
      teamRole: m.teamRole as TeamRole,
      joinedAt: m.joinedAt,
      isOwner: m.isOwner,
    };
  });
  const openForApply = (v.status === "recruiting" || v.status === "in_progress") && !r.isOwner && !r.isMember && !r.byLinkOnly && !r.pendingApplicationId;
  const declinedApplications: DeclinedApplication[] = openForApply
    ? await (await work())
        .myRequests({})
        .then((req) => {
          const now = Date.now();
          const seen = new Set<string>();
          const out: DeclinedApplication[] = [];
          for (const a of req.applications) {
            if (!a.sent || a.ventureId !== id || a.status !== "declined") continue;
            const roleId = a.roleId || null;
            const key = roleId ?? "__any__";
            if (seen.has(key)) continue;
            seen.add(key);
            const decidedAt = a.decidedAt || a.createdAt;
            const decidedMs = Date.parse(decidedAt);
            const untilMs = Number.isNaN(decidedMs) ? now : decidedMs + REAPPLY_COOLDOWN_MS;
            out.push({
              roleId,
              roleTitle: a.roleTitle || null,
              decidedAt,
              cooldownUntil: new Date(untilMs).toISOString(),
              inCooldown: !Number.isNaN(decidedMs) && now < untilMs,
            });
          }
          return out;
        })
        .catch(() => [])
    : [];
  return {
    id: v.id,
    type: v.type as VentureType,
    title: v.title,
    description: v.description,
    status: v.status as VentureStatus,
    visibility: v.visibility as VentureVisibility,
    stage: (v.stage || null) as VentureStage | null,
    pitchUrl: v.pitchUrl || null,
    affiliation: v.affiliation || null,
    skills: toSkills(v.skillIds),
    teamSize: v.teamSize,
    repoFullName: v.repoFullName || null,
    createdAt: v.createdAt,
    completedAt: v.completedAt || null,
    ownerId: v.ownerId,
    team,
    roles: r.roles.map((x) => ({ id: x.id, title: x.title, skills: toSkills(x.skillIds), slots: x.slots, filled: x.filled })),
    questions: r.questions.map((q) => ({ position: q.position, body: q.body })),
    counts: { members: r.members || team.length, followers: r.followers, deliverables: r.deliverables, updates: r.updates },
    viewer: {
      userId,
      isOwner: r.isOwner,
      isMember: r.isMember,
      byLinkOnly: r.byLinkOnly,
      following: r.following,
      pendingApplicationId: r.pendingApplicationId || null,
      inviteId: r.pendingInviteId || null,
      sameUniversity: r.viewerUniversityId === v.universityId,
      declinedApplications,
    },
  };
});

export interface VentureUpdate {
  id: string;
  body: string;
  createdAt: string;
  authorId: string;
  images: { url: string; width: number; height: number }[];
}

export async function getVentureUpdates(id: string): Promise<VentureUpdate[]> {
  const r = await (await work()).ventureUpdates({ ventureId: id });
  return r.updates.map((u) => ({
    id: u.id,
    body: u.body,
    createdAt: u.createdAt,
    authorId: u.authorId,
    images: u.media.map((m) => ({ url: publicImageUrl("post-media", m.path) ?? "", width: m.width, height: m.height })),
  }));
}

export interface Deliverable {
  id: string;
  label: string;
  url: string;
  addedBy: string | null;
  createdAt: string;
}

/** Members only; an outsider gets an empty list and sees the count instead. */
export async function getDeliverables(id: string): Promise<Deliverable[]> {
  const r = await (await work()).deliverables({ ventureId: id });
  return r.deliverables.map((d) => ({ id: d.id, label: d.label, url: d.url, addedBy: d.addedBy || null, createdAt: d.createdAt }));
}

export interface PendingInvite {
  id: string;
  username: string | null;
  name: string;
  createdAt: string;
}

/** The owner's pending invites for a venture. */
export async function getOwnerInvites(id: string): Promise<PendingInvite[]> {
  const r = await (await work()).ownerInvites({ ventureId: id });
  if (!r.invites.length) return [];
  const cards = await cardsFor(r.invites.map((i) => i.inviteeId));
  return r.invites.map((i) => ({
    id: i.id,
    username: cards.get(i.inviteeId)?.username ?? null,
    name: cards.get(i.inviteeId)?.name ?? "Invited student",
    createdAt: i.createdAt,
  }));
}

/** The signed-in owner's shared repositories, for "link a repository". */
// eslint-disable-next-line @typescript-eslint/no-unused-vars -- kept for the callers; the user comes from the token
export async function getOwnerRepos(_userId?: string): Promise<{ id: number; fullName: string }[]> {
  const r = await (await work()).ownerRepos({});
  return r.repos.map((x) => ({ id: Number(x.repoId), fullName: x.fullName })).sort((a, b) => a.fullName.localeCompare(b.fullName));
}

// ---------------------------------------------------------------------------
// Requests
// ---------------------------------------------------------------------------

export interface ApplicationItem {
  id: string;
  status: ApplicationStatus;
  message: string;
  answers: { position: number; question: string; answer: string }[];
  createdAt: string;
  venture: { id: string; title: string } | null;
  role: string | null;
  person: { username: string | null; name: string };
  messages: { id: number; mine: boolean; body: string; createdAt: string }[];
}

export interface InviteItem {
  id: string;
  createdAt: string;
  venture: { id: string; title: string; type: VentureType } | null;
}

export interface Requests {
  received: ApplicationItem[];
  sent: ApplicationItem[];
  invites: InviteItem[];
}

/** /requests: applications to my ventures, mine to others, and invites to me. */
export async function getRequests(userId: string): Promise<Requests> {
  const r = await (await work()).myRequests({});
  const cards = await cardsFor(r.applications.map((t) => (t.ownerId === userId ? t.candidateId : t.ownerId)));
  const toItem = (t: (typeof r.applications)[number]): ApplicationItem => {
    const other = t.ownerId === userId ? t.candidateId : t.ownerId;
    return {
      id: t.id,
      status: t.status as ApplicationStatus,
      message: t.message,
      answers: (parseJson<ApplicationItem["answers"]>(t.answersJson) ?? []) as ApplicationItem["answers"],
      createdAt: t.createdAt,
      venture: t.ventureId ? { id: t.ventureId, title: t.ventureTitle } : null,
      role: t.roleTitle || null,
      person: { username: cards.get(other)?.username ?? null, name: cards.get(other)?.name ?? "A Skilient student" },
      messages: t.messages.map((m) => ({ id: Number(m.id), mine: m.senderId === userId, body: m.body, createdAt: m.createdAt })),
    };
  };
  return {
    received: r.applications.filter((t) => t.ownerId === userId).map(toItem),
    sent: r.applications.filter((t) => t.candidateId === userId).map(toItem),
    invites: r.invites.map((i) => ({
      id: i.id,
      createdAt: i.createdAt,
      venture: i.ventureId ? { id: i.ventureId, title: i.ventureTitle, type: i.ventureType as VentureType } : null,
    })),
  };
}

export interface ProfileVenture {
  id: string;
  type: VentureType;
  title: string;
  status: VentureStatus;
  teamRole: TeamRole;
  isOwner: boolean;
}

export async function getProfileVentures(userId: string): Promise<ProfileVenture[]> {
  const r = await (await work()).profileVentures({ userId });
  return r.ventures.map((v) => ({ id: v.id, type: v.type as VentureType, title: v.title, status: v.status as VentureStatus, teamRole: v.teamRole as TeamRole, isOwner: v.isOwner }));
}

// ---------------------------------------------------------------------------
// Contribution log (PRD 5.14)
// ---------------------------------------------------------------------------

export type ContributionKind = "code" | "design" | "research" | "docs" | "management" | "other";

export interface Contribution {
  /** The original entry's id: what corrections refer to. */
  id: string;
  /** The latest version's id (equals id unless corrected): what confirmations refer to (UX-100). */
  currentId: string;
  userId: string;
  kind: ContributionKind;
  description: string;
  evidenceUrl: string | null;
  hours: number | null;
  source: "manual" | "github";
  createdAt: string;
  correctedAt: string | null;
  confirmations: number;
  peerVerified: boolean;
  /** The venture's supervisor confirmed it (PRD 5.21): counts as peer-verified. The faculty portal is deferred. */
  facultyConfirmed: boolean;
  confirmedByMe: boolean;
  /** False once the author left or was removed: the entry stays but no longer counts. */
  byMember: boolean;
  /** A GitHub commit from before the venture was created: counts once a teammate confirms it. */
  beforeVenture: boolean;
  /** Skills the current version is tagged with (a teammate's confirmation makes them L3). */
  skillIds: string[];
  /** A GitHub commit an AI agent wrote in the author's own pull request (decisions 2026-10-03). */
  aiAgent: string | null;
}

/** The venture's timeline, newest first (whoever can see the venture). */
export async function getContributions(ventureId: string): Promise<Contribution[]> {
  const r = await (await work()).contributions({ ventureId });
  return r.contributions.map((c) => ({
    id: c.id,
    currentId: c.currentId || c.id,
    userId: c.userId,
    kind: c.kind as ContributionKind,
    description: c.description,
    evidenceUrl: c.evidenceUrl || null,
    hours: c.hours ? Number(c.hours) : null,
    source: c.source as "manual" | "github",
    createdAt: c.createdAt,
    correctedAt: c.correctedAt || null,
    confirmations: c.confirmations,
    peerVerified: c.verified,
    facultyConfirmed: false,
    confirmedByMe: c.confirmedByMe,
    byMember: c.byMember,
    beforeVenture: c.beforeVenture,
    skillIds: c.skillIds,
    aiAgent: c.aiAgent || null,
  }));
}

/** How many current members have a peer-verified contribution (completion needs 2). */
export async function getVerifiedContributors(ventureId: string): Promise<number> {
  return (await (await work()).verifiedContributors({ ventureId })).count;
}

/** Per-venture contribution counts for a profile (only ventures the viewer may see). */
export async function getContributionSummary(userId: string): Promise<Map<string, { entries: number; verified: number }>> {
  const r = await (await work()).contributionSummary({ userId });
  return new Map(r.ventures.map((v) => [v.ventureId, { entries: v.entries, verified: v.verified }]));
}

/**
 * Ventures a student left but keeps confirmed work in (decisions.md 2026-09-28): their
 * peer-verified contributions stay on their record. Only ventures the viewer may see.
 */
export async function getFormerVentures(
  _userId: string,
  currentIds: string[],
  summary: Map<string, { entries: number; verified: number }>,
): Promise<{ id: string; type: VentureType; title: string; status: VentureStatus; verified: number }[]> {
  const ids = [...summary.entries()].filter(([id, s]) => s.verified > 0 && !currentIds.includes(id)).map(([id]) => id);
  if (!ids.length) return [];
  const r = await (await work()).ventureCards({ viewerId: "", ventureIds: ids.slice(0, 100) });
  return r.cards
    .map((v) => ({ id: v.id, type: v.type as VentureType, title: v.title, status: v.status as VentureStatus, verified: summary.get(v.id)?.verified ?? 0 }))
    .sort((a, b) => a.title.localeCompare(b.title));
}
