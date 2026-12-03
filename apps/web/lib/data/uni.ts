import "server-only";

import { cache } from "react";
import { billing } from "@/lib/services/billing";
import { doc } from "@/lib/services/doc";
import { market, marketDoc } from "@/lib/services/market";
import type { ModuleKey, UniRole } from "@/lib/uni/constants";

/**
 * University-portal reads (PRD 5.23). One SQL function per read; each checks the admin's role,
 * two-factor and the plan itself (supabase/migrations/20261017..21_uni_*.sql).
 */

export interface MyUni {
  university_id: string;
  name: string;
  slug: string;
  role: UniRole;
  department_id: string | null;
  department: string | null;
  is_owner: boolean;
  plan: string;
  entitlements: Record<string, boolean>;
  limits: Record<string, number | null>;
}
export const getMyUni = cache(async (): Promise<MyUni | null> => {
  const uni = await marketDoc<MyUni | null>((m) => m.myUni({}));
  if (!uni) return null;
  if (uni.plan) return { ...uni, limits: uni.limits ?? {} };
  const ov = await (await billing()).billingOverview({ subject: "university" }).then((r) => doc<{ subscription?: { tier?: string } | null }>(r.json)).catch(() => null);
  return { ...uni, plan: ov?.subscription?.tier || "free", limits: uni.limits ?? {} };
});

export interface ClaimState {
  university_id: string;
  university: string;
  claimed: boolean;
  is_admin: boolean;
  open_claim_by_other: boolean;
  claims: { id: string; status: string; title: string; review_reason: string | null; created_at: string }[];
}
export const getClaimState = () => marketDoc<ClaimState>((m) => m.myUniClaim({}));
export const getMyUniInvites = () =>
  marketDoc<{ id: string; university: string; role: UniRole; department: string | null; expires_at: string }[]>((m) => m.myUniInvites({}));
export const getUniInvitePreview = (tokenHash: string) =>
  marketDoc<{ university: string; email: string; role: UniRole } | null>((m) => m.uniInvitePreview({ tokenHash: tokenHash }));

export interface UniHome {
  numbers: { students?: number | null; active_30d?: number | null };
  todos: Record<string, number | boolean | null>;
}
export const getUniHome = () => marketDoc<UniHome>((m) => m.uniHome({}));

export interface AdminsList {
  seats_limit: number | null;
  seats_used: number;
  admins: { user_id: string; name: string; email: string; role: UniRole; department_id: string | null; department: string | null; since: string }[];
  invites: { id: string; email: string; role: UniRole; department: string | null; expires_at: string; state: string }[];
}
export const getAdmins = () => marketDoc<AdminsList>((m) => m.uniAdminsList({}));
export const getAuditLog = () => marketDoc<{ action: string; target_type: string; actor: string | null; detail: unknown; at: string }[]>((m) => m.uniAuditList({}));

export interface Structure {
  departments: { id: string; name: string; students: number; programmes: { id: string; name: string }[] }[];
  unassigned: number;
}
export const getStructure = () => marketDoc<Structure>((m) => m.uniStructure({}));
export const getDomains = () =>
  marketDoc<{ domains: { domain: string; kind: string; source: string }[]; requests: { id: string; domain: string; kind: string; status: string; review_reason: string | null; created_at: string }[] }>((m) => m.uniDomains({}));

export interface UniTeacher {
  user_id: string;
  name: string;
  email: string;
  department: string;
  title: string;
  status: string;
  requested_at: string;
  on_csv: boolean;
}
/** The faculty portal is not open yet (decision 2026-11-22): no teacher seats to list. */
/** Faculty portal (deferred, decision 11 of 2026-11-22): no teacher seats yet. */
export const getUniTeachers = async (status: "pending" | "approved" | "revoked"): Promise<UniTeacher[]> => (void status, []);

export interface Ecosphere {
  modules: Record<ModuleKey, boolean>;
  branding: { primary?: { light: string; dark: string }; accent?: { light: string; dark: string }; logo_path?: string; cover_path?: string };
  welcome: string | null;
  batch_labels: Record<string, string>;
  announcement_categories: string[];
  slug: string;
  slug_changed_at: string | null;
  pages: { id: string; slug: string; title: string; published: boolean; position: number; blocks: PageBlock[]; updated_at: string }[];
}
export type PageBlock =
  | { type: "text"; text: string }
  | { type: "image"; path: string; caption?: string }
  | { type: "links"; items: { label: string; url: string }[] }
  | { type: "announcements"; count: number }
  | { type: "events"; count: number }
  | { type: "ventures"; ids: string[]; items?: { id: string; title: string; type: string; status: string }[] }
  | { type: "faculty"; ids: string[]; items?: { name: string; title: string; department: string }[] };
export const getEcosphere = () => marketDoc<Ecosphere>((m) => m.uniEcosphere({}));
/** The ventures and faculty a page can feature: each is another service's list (work, the faculty portal); none is offered yet. */
export const getFeatureOptions = async (): Promise<{ ventures: { id: string; title: string }[]; faculty: { id: string; name: string; title: string; department: string }[] }> => ({
  ventures: [],
  faculty: [],
});

export interface UniQuestion {
  id: string;
  prompt: string;
  options: string[];
  removed: boolean;
  removed_by_staff: boolean;
  removed_reason: string | null;
  answers: number;
  counts: (number | null)[];
}
export const getUniQuestions = () => marketDoc<UniQuestion[]>((m) => m.uniQuestions({}));

export interface Badge {
  id: string;
  name: string;
  description: string | null;
  icon: string;
  archived: boolean;
  awards: { id: string; student: string; username: string | null; department: string | null; awarded_at: string; note: string | null }[];
}
export const getBadges = () => marketDoc<Badge[]>((m) => m.uniBadges({}));

export const getCalendar = () =>
  marketDoc<{ semesters: { id: string; name: string; starts_on: string; ends_on: string }[]; exam_periods: { id: string; starts_on: string; ends_on: string; reason: string }[] }>((m) => m.uniCalendar({}));

export interface AnnouncementList {
  posted_today: number;
  daily_limit: number;
  categories: string[];
  departments: { id: string; name: string }[];
  items: { id: string; body: string; category: string | null; created_at: string; expires_at: string; pinned_until: string | null; author: string | null; departments: string[] | null; batches: number[] | null }[];
}
export const getAnnouncements = () => marketDoc<AnnouncementList>((m) => m.uniAnnouncements({}));

export interface UniEvent {
  id: string;
  type: string;
  scope: "university" | "global";
  title: string;
  description: string | null;
  starts_at: string;
  ends_at: string;
  location: string | null;
  link: string | null;
  capacity: number | null;
  cancelled: boolean;
  going: number;
  checked_in?: number;
}
export const getUniEvents = () => marketDoc<{ module_on: boolean; can_edit: boolean; items: UniEvent[] }>((m) => m.uniEvents({}));

export interface ModerationView {
  hides: { id: string; target_type: string; reason: string; status: string; hidden_by: string | null; created_at: string; excerpt: string }[];
  cases: { id: string; target_type: string; status: string; reports: number; opened_at: string; excerpt: string; category: string | null }[];
}
export const getModeration = () => marketDoc<ModerationView>((m) => m.uniModeration({}));

export type Dashboard = { locked: boolean; plan: string; full?: boolean; exports?: boolean; computed_at?: string } & Record<string, unknown>;
export const getDashboard = (area: string) => marketDoc<Dashboard>((m) => m.uniDashboard({ area: area }));

export interface StudentRow { id: string; name: string; username: string | null; department: string | null; batch: number | null; status: string; tier: string | null }
export const getStudents = (q: string | null, department: string | null, batch: number | null, offset: number) =>
  marketDoc<{ items: StudentRow[] }>((m) => m.uniStudents({ query: q ?? "", departmentId: department ?? "", batch: batch ?? 0, offset: offset }));
/** Logged by the database on every call (one row per opening). */
export const getStudentRecord = (id: string) => marketDoc<StudentRecord>((m) => m.universityStudentRecord({ studentId: id }));
export interface StudentRecord {
  profile: { id: string; name: string; username: string | null; department: string | null; programme: string | null; batch: number | null; status: string; joined_at: string };
  skills: { name: string; level: number }[];
  ventures: { title: string; type: string; status: string; role: string; entries: number; faculty_reviewed: boolean }[];
  endorsements: { skill: string; by: string; kind: string; at: string }[];
  credentials: { title: string; issuer: string; issued_on: string }[];
  ranking: { tier: string | null; ranked: boolean; top_percent: number | null } | null;
  ranking_history: { week: string; tier: string | null }[];
  events: { title: string; starts_at: string; checked_in: boolean }[];
  cv: { code: string; version: number; issued_at: string } | null;
  fair_outcomes: { fair: string; company: string; talked: boolean; interview: boolean; hired: boolean }[];
  awards: { name: string; awarded_at: string }[];
}

export const getSponsorship = async () =>
  doc<{ plan: string; final_year: number; exception: number | null; eligible_final_year: number | null; eligible_all: number | null; active_grants: number | null; sponsored_level?: string | null; requests: { batch_year: number | null; status: string; review_reason: string | null; created_at: string }[] }>((await (await billing()).uniSponsorship({})).json);

export const getHackathons = () =>
  marketDoc<{ limit: number | null; used: number; teachers: { id: string; name: string; department: string }[]; items: { id: string; title: string; status: string; starts_at: string; ends_at: string; teams: number; judges: string[] | null }[] }>((m) => m.uniHackathons({}));

export const getFairs = () =>
  marketDoc<{ limit: number | null; used: number; items: { id: string; title: string; status: string; starts_at: string; ends_at: string; booths: number }[] }>((m) => m.uniFairs({}));
export interface UniFair {
  fair: { id: string; title: string; description: string | null; starts_at: string; ends_at: string; status: string };
  invites: { id: string; email: string; accepted: boolean; company: string | null; verified: boolean | null }[];
  booths: { company: string; verified: boolean; waiting: number; conversations: number; interviews_booked: number; interviews_held: number }[];
  report: { attendees: number; conversations: number; interviews_held: number; contacts: number; hires: number; by_department: { label: string; count: number | null }[] };
}
export const getFair = (id: string) => marketDoc<UniFair>((m) => m.uniFair({ fairId: id }));

// Ops
export const getOpsUniQueue = () =>
  marketDoc<{
    claims: { id: string; university: string; requester: string; email: string; title: string; created_at: string }[];
    domains: { id: string; university: string; domain: string; kind: string; reason: string; created_at: string }[];
    batches: { id: string; university: string; batch_year: number | null; current: number | null; reason: string; created_at: string }[];
    claimed: { id: string; name: string; owner: string | null; claimed_at: string; plan: string }[];
  }>((m) => m.opsUniQueue({ query: "" }));
export const getOpsClaim = async (id: string) => {
  const r = await (await market()).opsUniClaim({ claimId: id });
  return { ...doc<{ id: string; university: string; claimed: boolean; domains: string[]; requester: string; email: string; title: string; note: string | null; letter_path: string | null; letter_type: string; status: string; review_reason: string | null; created_at: string; has_two_factor: boolean }>(r.json), letter_url: r.letterUrl || null };
};
export const getOpsQuestions = () => marketDoc<{ id: string; university: string; prompt: string; options: string[]; created_at: string }[]>((m) => m.opsUniQuestions({}));
export const getOpsHides = () =>
  marketDoc<{ id: string; university: string; target_type: string; reason: string; status: string; hidden_by: string | null; case_id: string | null; created_at: string; decided_at: string | null; decision_reason: string | null }[]>((m) => m.opsUniversityHides({ caseId: "" }));

// Student side -------------------------------------------------------------------------------
export interface EventCard {
  id: string;
  type: string;
  scope: "university" | "global";
  title: string;
  description: string | null;
  starts_at: string;
  ends_at: string;
  location: string | null;
  link: string | null;
  capacity: number | null;
  going: number;
  cancelled: boolean;
  university: string;
  university_slug: string;
  my_status: "going" | "checked_in" | null;
  can_attend: boolean;
  can_organise: boolean;
}
export const getEvents = (when: "upcoming" | "past" | "mine") => marketDoc<EventCard[]>((m) => m.eventsList({ when: when }));
export const getEvent = (id: string) => marketDoc<EventCard>((m) => m.eventDetail({ eventId: id }));

export interface EcosphereHome {
  university: { id: string; name: string; slug: string; city: string | null; claimed: boolean };
  branding: Ecosphere["branding"];
  welcome: string | null;
  modules: Record<ModuleKey, boolean>;
  is_member: boolean;
  pages: { slug: string; title: string }[];
  semesters: { name: string; starts_on: string; ends_on: string }[];
  teachers: { name: string; title: string; department: string }[] | null;
  jobs: { id: string; title: string; company: string; type: string; deadline: string }[] | null;
}
export const getEcosphereHome = (slug: string) => marketDoc<EcosphereHome>((m) => m.ecosphereHome({ slug: slug }));
export const getEcospherePage = (slug: string, page: string) =>
  marketDoc<{ university: { id: string; name: string; slug: string }; title: string; slug: string; blocks: PageBlock[]; is_member: boolean; branding: Ecosphere["branding"] }>((m) => m.ecospherePage({ slug: slug, page: page }));
export const getMyUniAnnouncements = async (limit = 5) =>
  marketDoc<{ id: string; body: string; category: string | null; created_at: string }[]>((m) => m.myUniAnnouncements({ limit }));
export const getMyEcosphere = cache(() =>
  marketDoc<{ slug: string; name: string; modules: Record<ModuleKey, boolean>; batch_labels: Record<string, string> } | null>((m) => m.myEcosphere({})));
export const getMyUniQuestions = () => marketDoc<{ id: string; prompt: string; options: string[]; answer: number | null }[]>((m) => m.myUniQuestions({}));
export const getMyRecordViewers = () => marketDoc<{ locked: boolean; items?: { name: string; role: UniRole; at: string }[] }>((m) => m.myRecordViewers({}));
export const getAwardsFor = async (userId: string) =>
  (await marketDoc<Record<string, { id: string; name: string; description: string | null; icon: string; university: string; awarded_at: string }[]>>((m) => m.awardsFor({ userIds: [userId] })))[userId] ?? [];;

export interface FairView {
  id: string;
  title: string;
  description: string | null;
  starts_at: string;
  ends_at: string;
  status: "upcoming" | "live" | "ended" | "cancelled";
  university: string;
  viewer: "student" | "recruiter" | "admin";
  my_booth: string | null;
  booths: {
    id: string;
    company: string;
    company_slug: string;
    roles: string[];
    about: string | null;
    waiting: number;
    open_slots: number;
    my_queue: { id: string; status: string; position: number; ahead: number; thread_id: string | null } | null;
    my_slot: { id: string; starts_at: string; ends_at: string } | null;
    slots: { id: string; starts_at: string; ends_at: string }[] | null;
  }[];
}
export const getFairView = (id: string) => marketDoc<FairView>((m) => m.fairView({ fairId: id }));
export interface BoothQueue {
  booth: { id: string; roles: string[]; about: string | null };
  queue: { id: string; position: number; status: string; joined_at: string; called_at: string | null; thread_id: string | null; student: FairStudent }[];
  slots: { id: string; starts_at: string; ends_at: string; held: boolean; student: FairStudent | null }[];
}
export interface FairStudent { name: string; department: string | null; batch: number | null; tier: string | null; skills: { name: string; level: number }[] }
export const getBoothQueue = (boothId: string) => marketDoc<BoothQueue>((m) => m.boothQueue({ boothId: boothId }));
export const getFairInvitePreview = (tokenHash: string) =>
  marketDoc<{ fair: string; university: string; starts_at: string; ends_at: string; email: string } | null>((m) => m.fairInvitePreview({ tokenHash: tokenHash }));
export const getMyJudging = () => marketDoc<{ id: string; title: string; status: string; ends_at: string }[]>((m) => m.myJudging({}));
export const getJudgeHackathon = (id: string) =>
  marketDoc<{ competition: { id: string; title: string; status: string; ends_at: string; rubric: { criterion: string; weight: string }[] }; teams: { id: string; name: string; repo_url: string; frozen_sha: string | null; my_scores: Record<string, number> | null; my_total: number | null; my_feedback: string | null }[] }>((m) => m.judgeHackathon({ competitionId: id }));
/** Recent posts and comments a moderator can hide: content's own list, which has no university method yet. */
export const getRecentFeed = async (): Promise<{ posts: { id: string; type: string; excerpt: string; author: string; created_at: string; hidden: boolean }[]; comments: { id: string; excerpt: string; author: string; created_at: string; hidden: boolean }[] }> => ({ posts: [], comments: [] });
