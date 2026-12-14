import "server-only";

import { cardsFor } from "@/lib/data/person-cards";
import { clockTime, dayLabel } from "@/lib/format/time";
import type { PathStepState, SessionStatus, SwapStatus, TaskStatus } from "@/lib/growth/constants";
import { work } from "@/lib/services/work";

/**
 * Paths, proof tasks and the skill swap (PRD 5.32). Work returns raw JSON with user ids; names, usernames,
 * avatars and universities come from people's ProfileCards in one batched call per page. Dates are formatted
 * here on the server and passed to client components as labels.
 */

/** One work read that answers with a JSON document. */
const J = async <T,>(f: (s: Awaited<ReturnType<typeof work>>) => Promise<{ json: string }>): Promise<T> => JSON.parse((await f(await work())).json) as T;

const when = (iso: string | null | undefined) => (iso ? `${dayLabel(iso)}, ${clockTime(iso)}` : null);
const firstName = (name: string | null | undefined) => (name ?? "").trim().split(/\s+/)[0] || "A student";

// ---------------------------------------------------------------------------
// Paths
// ---------------------------------------------------------------------------

export interface PathCard {
  role: string;
  name: string;
  pictogram: string;
  source: "data" | "starter";
  seniors: number | null;
  following: boolean;
  total: number;
  proved: number;
  nextSkill: string | null;
  nextName: string | null;
}

export interface OpenTask {
  id: string;
  title: string;
  skill: string;
  status: TaskStatus;
  startedLabel: string;
}

export interface ReviewOffer {
  id: string;
  status: "offered" | "accepted";
  title: string;
  skill: string;
  student: string;
  offeredLabel: string;
}

export interface MyPaths {
  maxFollows: number;
  minSeniors: number;
  githubConnected: boolean;
  roles: PathCard[];
  tasks: OpenTask[];
  reviews: ReviewOffer[];
  reviewsLeft: number;
}

interface RawPaths {
  maxFollows: number;
  minSeniors: number;
  githubConnected: boolean;
  roles: { role: string; name: string; pictogram: string; source: "data" | "starter"; seniors: number | null; following: boolean; total: number; proved: number; next_skill: string | null; next_name: string | null }[];
  tasks: { id: string; title: string; skill: string; status: TaskStatus; started_at: string }[];
  reviews: { id: string; status: "offered" | "accepted"; title: string; skill: string; student_id: string; offered_at: string }[];
  reviewsLeft: number;
}

export async function getMyPaths(): Promise<MyPaths> {
  const r = await J<RawPaths>((s) => s.myPaths({}));
  const cards = await cardsFor(r.reviews.map((v) => v.student_id));
  return {
    maxFollows: r.maxFollows,
    minSeniors: r.minSeniors,
    githubConnected: r.githubConnected,
    roles: r.roles.map((p) => ({
      role: p.role, name: p.name, pictogram: p.pictogram, source: p.source, seniors: p.seniors, following: p.following,
      total: p.total, proved: p.proved, nextSkill: p.next_skill, nextName: p.next_name,
    })),
    tasks: r.tasks.map((t) => ({ id: t.id, title: t.title, skill: t.skill, status: t.status, startedLabel: dayLabel(t.started_at) })),
    reviews: r.reviews.map((v) => ({
      id: v.id, status: v.status, title: v.title, skill: v.skill, student: firstName(cards.get(v.student_id)?.name), offeredLabel: dayLabel(v.offered_at),
    })),
    reviewsLeft: r.reviewsLeft,
  };
}

export interface PathStep {
  skillId: string;
  name: string;
  position: number;
  state: PathStepState;
  level: number;
  provedOn: string | null;
  attemptId: string | null;
  attemptStatus: TaskStatus | null;
}

export interface PathView {
  role: string;
  name: string;
  pictogram: string;
  source: "data" | "starter";
  seniors: number | null;
  following: boolean;
  total: number;
  proved: number;
  next: { skillId: string; name: string } | null;
  steps: PathStep[];
}

interface RawPathView {
  role: string;
  name: string;
  pictogram: string;
  source: "data" | "starter";
  seniors: number | null;
  following: boolean;
  steps: { skill_id: string; name: string; pos: number; state: PathStepState; level: number; proved_at: string | null; attempt_id: string | null; attempt_status: TaskStatus | null }[];
}

export async function getPathView(role: string): Promise<PathView> {
  const r = await J<RawPathView>((s) => s.pathView({ role }));
  const next = r.steps.find((s) => s.state === "next") ?? null;
  return {
    role: r.role, name: r.name, pictogram: r.pictogram, source: r.source, seniors: r.seniors, following: r.following,
    total: r.steps.length,
    proved: r.steps.filter((s) => s.state === "proved").length,
    next: next ? { skillId: next.skill_id, name: next.name } : null,
    steps: r.steps.map((s) => ({
      skillId: s.skill_id, name: s.name, position: s.pos, state: s.state, level: s.level,
      provedOn: s.proved_at ? dayLabel(s.proved_at) : null,
      attemptId: s.attempt_id, attemptStatus: s.attempt_status,
    })),
  };
}

// ---------------------------------------------------------------------------
// Proof tasks
// ---------------------------------------------------------------------------

export interface MyTask {
  id: string;
  status: TaskStatus;
  verifiedBy: "github" | "peer" | "code_check" | null;
  note: string | null;
  startedLabel: string;
  submittedLabel: string | null;
  doneLabel: string | null;
  repo: { id: number; fullName: string } | null;
  task: { id: string; title: string; brief: string; checklist: string[]; difficulty: "starter" | "core" | "stretch" };
  skill: { id: string; name: string };
  githubConnected: boolean;
  repos: { id: number; fullName: string }[];
  codeCheck: { blocker: string | null; id: string | null; status: string | null };
  peers: { offered: number; accepted: boolean; round: number };
  recordCode: string | null;
}

interface RawTask {
  id: string;
  status: TaskStatus;
  verified_by: MyTask["verifiedBy"];
  note: string | null;
  started_at: string;
  submitted_at: string | null;
  done_at: string | null;
  repo_id: string | null;
  repo_full_name: string | null;
  task_id: string;
  title: string;
  brief: string;
  checklist: string[];
  difficulty: "starter" | "core" | "stretch";
  skill_id: string;
  skill_name: string;
  code_check_id: string | null;
  code_check_status: string | null;
  round: number;
  offered: number;
  accepted: boolean;
  github_connected: boolean;
  repos: { repo_id: string; full_name: string }[];
  codeCheckBlocker: string | null;
}

export async function getMyTask(id: string): Promise<MyTask> {
  const r = await J<RawTask>((s) => s.myTask({ attemptId: id }));
  return {
    id: r.id, status: r.status, verifiedBy: r.verified_by, note: r.note,
    startedLabel: dayLabel(r.started_at), submittedLabel: when(r.submitted_at), doneLabel: r.done_at ? dayLabel(r.done_at) : null,
    repo: r.repo_id && r.repo_full_name ? { id: Number(r.repo_id), fullName: r.repo_full_name } : null,
    task: { id: r.task_id, title: r.title, brief: r.brief, checklist: r.checklist, difficulty: r.difficulty },
    skill: { id: r.skill_id, name: r.skill_name },
    githubConnected: r.github_connected,
    repos: r.repos.map((x) => ({ id: Number(x.repo_id), fullName: x.full_name })),
    codeCheck: { blocker: r.codeCheckBlocker, id: r.code_check_id, status: r.code_check_status },
    peers: { offered: r.offered, accepted: r.accepted, round: r.round },
    recordCode: null,
  };
}

export interface TaskReview {
  id: string;
  status: "offered" | "accepted" | "declined" | "expired" | "withdrawn" | "confirmed" | "needs_changes";
  note: string | null;
  student: string;
  university: string | null;
  skill: string;
  task: { title: string; brief: string; checklist: string[]; difficulty: string };
  repo: string | null;
  startedAt: string | null;
  startedLabel: string | null;
  submittedLabel: string | null;
  reviewsLeft: number;
}

export async function getTaskReview(id: string): Promise<TaskReview> {
  const r = await J<{
    id: string; status: TaskReview["status"]; note: string | null; student_id: string; skill: string;
    title: string; brief: string; checklist: string[]; difficulty: string; repo: string | null; started_at?: string | null; submitted_at: string | null; reviewsLeft: number;
  }>((s) => s.taskReviewPage({ reviewId: id }));
  const card = (await cardsFor([r.student_id])).get(r.student_id);
  return {
    id: r.id, status: r.status, note: r.note, student: firstName(card?.name), university: card?.university ?? null, skill: r.skill,
    task: { title: r.title, brief: r.brief, checklist: r.checklist, difficulty: r.difficulty },
    repo: r.repo, startedAt: r.started_at ?? null, startedLabel: r.started_at ? dayLabel(r.started_at) : null, submittedLabel: when(r.submitted_at), reviewsLeft: r.reviewsLeft,
  };
}

// ---------------------------------------------------------------------------
// The skill drawer
// ---------------------------------------------------------------------------

export interface SkillDrawer {
  skill: { id: string; name: string };
  level: number;
  state: PathStepState | null;
  why: { path: string; source: "data" | "starter"; seniors: number | null; position: number | null; prev: string | null; afterDays: number | null } | null;
  evidence: { kind: string; level: number; title: string; detail: string | null; url: string | null; on: string | null }[];
  commits: number;
  tasks: { id: string; title: string; difficulty: "starter" | "core" | "stretch"; attemptId: string | null; attemptStatus: TaskStatus | null }[];
  teachers: { username: string; name: string; avatarUrl: string | null; level: number; minutes: number }[];
  openings: { ventureId: string; title: string; role: string }[];
}

interface RawDrawer {
  skill: { id: string; name: string };
  level: number;
  state: PathStepState | null;
  why: { path: string; source: "data" | "starter"; seniors: number | null; position: number | null; prev: string | null; after_days: number | null } | null;
  evidence: { kind: string; level: number; title: string | null; detail: string | null; url: string | null; endorser_id: string | null; occurred_at: string | null }[];
  commits: number;
  tasks: { id: string; title: string; difficulty: "starter" | "core" | "stretch"; attempt_id: string | null; attempt_status: TaskStatus | null }[];
  teachers: { user_id: string; level: number; minutes: number }[];
  openings: { venture_id: string; title: string; role: string }[];
}

export async function shapeDrawer(r: RawDrawer): Promise<SkillDrawer> {
  const cards = await cardsFor([...r.teachers.map((t) => t.user_id), ...r.evidence.map((e) => e.endorser_id)]);
  return {
    skill: r.skill, level: r.level, state: r.state,
    why: r.why ? { path: r.why.path, source: r.why.source, seniors: r.why.seniors, position: r.why.position, prev: r.why.prev, afterDays: r.why.after_days } : null,
    evidence: r.evidence.map((e) => ({
      kind: e.kind, level: e.level,
      title: e.title ?? (e.endorser_id ? `Endorsed by ${cards.get(e.endorser_id)?.name ?? "a teammate"}` : "Proof"),
      detail: e.detail, url: e.url, on: e.occurred_at ? dayLabel(e.occurred_at) : null,
    })),
    commits: r.commits,
    tasks: r.tasks.map((t) => ({ id: t.id, title: t.title, difficulty: t.difficulty, attemptId: t.attempt_id, attemptStatus: t.attempt_status })),
    teachers: r.teachers.flatMap((t) => {
      const c = cards.get(t.user_id);
      return c?.username ? [{ username: c.username, name: c.name, avatarUrl: c.avatarUrl, level: t.level, minutes: t.minutes }] : [];
    }),
    openings: r.openings.map((o) => ({ ventureId: o.venture_id, title: o.title, role: o.role })),
  };
}

export type { RawDrawer };

// ---------------------------------------------------------------------------
// Skill swap
// ---------------------------------------------------------------------------

export interface Teacher {
  username: string;
  name: string;
  avatarUrl: string | null;
  level: number;
  note: string | null;
  minutes: number;
  notes: string[];
  open: boolean;
}

interface RawTeacher {
  user_id: string;
  level: number;
  note: string | null;
  minutes: number;
  notes: string[];
  open: boolean;
}

export interface SwapsPage {
  teachable: { skillId: string; name: string; level: number; offered: boolean; note: string | null; wantedBy: number }[];
  wants: { skillId: string; name: string; note: string | null; teachers: Teacher[] }[];
  requests: { id: string; skill: string; learner: string; username: string; avatarUrl: string | null; note: string | null; preferredTimes: string | null; offeredSkill: string | null; expiresLabel: string }[];
  swaps: { id: string; role: "teacher" | "learner"; status: SwapStatus; skill: string; other: string; username: string; avatarUrl: string | null; sessions: number; nextSessionLabel: string | null; requestedLabel: string }[];
  minutesTaught: number;
  notesPending: number;
}

export async function getSwapsPage(): Promise<SwapsPage> {
  const r = await J<{
    teachable: { skill_id: string; name: string; level: number; offered: boolean; note: string | null; wanted_by: number }[];
    wants: { skill_id: string; name: string; note: string | null; teachers: RawTeacher[] }[];
    requests: { id: string; skill: string; learner_id: string; note: string | null; preferred_times: string | null; offered_skill: string | null; expires_at: string }[];
    swaps: { id: string; role: "teacher" | "learner"; status: SwapStatus; skill: string; other_id: string; sessions: number; next_session: string | null; requested_at: string }[];
    minutesTaught: number;
    notesPending: number;
  }>((s) => s.swapsPage({}));
  const cards = await cardsFor([
    ...r.wants.flatMap((w) => w.teachers.map((t) => t.user_id)),
    ...r.requests.map((q) => q.learner_id),
    ...r.swaps.map((s) => s.other_id),
  ]);
  const toTeacher = (t: RawTeacher): Teacher[] => {
    const c = cards.get(t.user_id);
    return c?.username ? [{ username: c.username, name: c.name, avatarUrl: c.avatarUrl, level: t.level, note: t.note, minutes: t.minutes, notes: t.notes, open: t.open }] : [];
  };
  return {
    teachable: r.teachable.map((t) => ({ skillId: t.skill_id, name: t.name, level: t.level, offered: t.offered, note: t.note, wantedBy: t.wanted_by })),
    wants: r.wants.map((w) => ({ skillId: w.skill_id, name: w.name, note: w.note, teachers: w.teachers.flatMap(toTeacher) })),
    requests: r.requests.map((q) => {
      const c = cards.get(q.learner_id);
      return {
        id: q.id, skill: q.skill, learner: c?.name ?? "A student", username: c?.username ?? "", avatarUrl: c?.avatarUrl ?? null, note: q.note,
        preferredTimes: q.preferred_times, offeredSkill: q.offered_skill, expiresLabel: dayLabel(q.expires_at),
      };
    }),
    swaps: r.swaps.map((s) => {
      const c = cards.get(s.other_id);
      return {
        id: s.id, role: s.role, status: s.status, skill: s.skill, other: c?.name ?? "A student", username: c?.username ?? "", avatarUrl: c?.avatarUrl ?? null,
        sessions: s.sessions, nextSessionLabel: when(s.next_session), requestedLabel: dayLabel(s.requested_at),
      };
    }),
    minutesTaught: r.minutesTaught,
    notesPending: r.notesPending,
  };
}

export async function getSwapTeachers(skill: string): Promise<Teacher[]> {
  const rows = await J<RawTeacher[]>((s) => s.swapTeachers({ skillId: skill }));
  const cards = await cardsFor(rows.map((t) => t.user_id));
  return rows.flatMap((t) => {
    const c = cards.get(t.user_id);
    return c?.username ? [{ username: c.username, name: c.name, avatarUrl: c.avatarUrl, level: t.level, note: t.note, minutes: t.minutes, notes: t.notes, open: t.open }] : [];
  });
}

export interface SwapSession {
  id: string;
  startsAt: string;
  whenLabel: string;
  minutes: number;
  place: string;
  status: SessionStatus;
  proposedByMe: boolean;
  confirmedMinutes: number | null;
  noShowReason: string | null;
  started: boolean;
  note: { id: string; body: string; status: "pending" | "approved" | "declined" } | null;
}

export interface SwapView {
  id: string;
  role: "teacher" | "learner";
  status: SwapStatus;
  skill: { id: string; name: string };
  teacherLevel: number | null;
  other: { name: string; firstName: string; username: string | null; avatarUrl: string | null };
  note: string | null;
  preferredTimes: string | null;
  offeredSkill: string | null;
  mutual: { id: string; skill: string } | null;
  requestedLabel: string;
  expiresLabel: string;
  closedLabel: string | null;
  closeReason: "ended" | "inactive" | "blocked" | null;
  threadId: string | null;
  blocked: boolean;
  taughtCode: string | null;
  confirmed: { sessions: number; minutes: number };
  sessions: SwapSession[];
}

export async function getSwap(id: string): Promise<SwapView> {
  const r = await J<{
    id: string; role: "teacher" | "learner"; status: SwapStatus; skill_id: string; skill_name: string; teacher_level: number | null;
    other_id: string; note: string | null; preferred_times: string | null; offered_skill: string | null;
    mutual_id: string | null; mutual_skill: string | null; requested_at: string; expires_at: string; closed_at: string | null;
    close_reason: SwapView["closeReason"]; blocked: boolean; sessions_confirmed: number; minutes_confirmed: number;
    sessions: { id: string; starts_at: string; minutes: number; place: string; status: SessionStatus; proposed_by_me: boolean; confirmed_minutes: number | null; no_show_reason: string | null; note_id: string | null; note_body: string | null; note_status: "pending" | "approved" | "declined" | null }[];
  }>((s) => s.swapPage({ swapId: id }));
  const card = (await cardsFor([r.other_id])).get(r.other_id);
  const now = Date.now();
  return {
    id: r.id, role: r.role, status: r.status, skill: { id: r.skill_id, name: r.skill_name }, teacherLevel: r.teacher_level,
    other: { name: card?.name ?? "A student", firstName: firstName(card?.name), username: card?.username ?? null, avatarUrl: card?.avatarUrl ?? null },
    note: r.note, preferredTimes: r.preferred_times, offeredSkill: r.offered_skill,
    mutual: r.mutual_id && r.mutual_skill ? { id: r.mutual_id, skill: r.mutual_skill } : null,
    requestedLabel: dayLabel(r.requested_at), expiresLabel: dayLabel(r.expires_at), closedLabel: r.closed_at ? dayLabel(r.closed_at) : null,
    closeReason: r.close_reason, threadId: null, blocked: r.blocked, taughtCode: null,
    confirmed: { sessions: r.sessions_confirmed, minutes: r.minutes_confirmed },
    sessions: r.sessions.map((x) => ({
      id: x.id, startsAt: x.starts_at, whenLabel: when(x.starts_at) ?? "", minutes: x.minutes, place: x.place, status: x.status,
      proposedByMe: x.proposed_by_me, confirmedMinutes: x.confirmed_minutes, noShowReason: x.no_show_reason,
      started: Date.parse(x.starts_at) <= now,
      note: x.note_id && x.note_status ? { id: x.note_id, body: x.note_body ?? "", status: x.note_status } : null,
    })),
  };
}

export interface ThankYouNotes {
  minutes: number;
  notes: { body: string; author: string; skill: string; on: string }[];
}

export async function getSwapNotesFor(userId: string): Promise<ThankYouNotes> {
  const r = await J<{ minutes: number; notes: { body: string; author_id: string; skill: string; decided_at: string }[] }>((s) => s.swapNotesFor({ userId }));
  const cards = await cardsFor(r.notes.map((n) => n.author_id));
  return {
    minutes: r.minutes,
    notes: r.notes.map((n) => ({ body: n.body, author: firstName(cards.get(n.author_id)?.name), skill: n.skill, on: dayLabel(n.decided_at) })),
  };
}

// ---------------------------------------------------------------------------
// Ops: the proof-task bank
// ---------------------------------------------------------------------------

export interface BankTask {
  id: string;
  skillId: string;
  skill: string;
  title: string;
  difficulty: "starter" | "core" | "stretch";
  brief: string;
  checklist: string[];
  active: boolean;
  started: number;
  done: number;
}

export async function getProofTaskBank(): Promise<BankTask[]> {
  const r = await J<{ id: string; skill_id: string; skill: string; title: string; difficulty: BankTask["difficulty"]; brief: string; checklist: string[]; active: boolean; started: number; done: number }[]>((s) => s.opsProofTasks({}));
  return r.map((t) => ({ id: t.id, skillId: t.skill_id, skill: t.skill, title: t.title, difficulty: t.difficulty, brief: t.brief, checklist: t.checklist, active: t.active, started: t.started, done: t.done }));
}

/** Every live skill (the "I want to learn" picker). */
export async function getSkillOptions(): Promise<{ id: string; name: string }[]> {
  const r = await (await work()).skillCatalogue({ skillIds: [] });
  return r.skills.map((s) => ({ id: s.id, name: s.name })).sort((a, b) => a.name.localeCompare(b.name));
}
