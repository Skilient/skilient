import "server-only";

import { cache } from "react";
import { getSnippet } from "@/lib/data/code-checks";
import { ageLabel, dayLabel } from "@/lib/format/time";
import type { Audience, Difficulty, ReviewRequestStatus, SupervisionStatus, TeacherStatus } from "@/lib/teach/constants";

/**
 * Teacher-portal reads (PRD 5.21). The faculty portal waits (decision 11 of 2026-11-22): no service owns its data
 * in this phase, so every read answers empty and the portal shows its empty states (W13). The types stay for the
 * pages, which come back with the faculty portal.
 */

const day = (iso: string | null | undefined) => (iso ? dayLabel(iso) : null);

export interface TeacherState {
  status: TeacherStatus;
  department: string;
  title: string;
  universityId: string;
  university: string;
}

/** The signed-in account's teacher row, or null when they never asked. */
export const getTeacherState = cache(async (...args: unknown[]): Promise<TeacherState | null> => {
  void args;
  return null;
});

export interface TeacherHome {
  department: string;
  title: string;
  invites: number;
  reviewRequests: number;
  supervising: number;
  superviseCap: number;
  ideasOpen: number;
  checksAvailable: number;
  checksMine: number;
  gradingOptIn: boolean;
  gradingUsed: number;
  gradingCap: number;
  endorsementsMonth: number;
  endorsementsLimit: number;
}

export async function getTeacherHome(...args: unknown[]): Promise<TeacherHome> {
  void args;
  return { department: "", title: "", invites: 0, reviewRequests: 0, supervising: 0, superviseCap: 0, ideasOpen: 0, checksAvailable: 0, checksMine: 0, gradingOptIn: false, gradingUsed: 0, gradingCap: 0, endorsementsMonth: 0, endorsementsLimit: 0 };
}

export interface TeacherSettings {
  gradingOptIn: boolean;
  weeklyCap: number;
  digest: boolean;
  skills: { id: string; name: string }[];
}

export async function getTeacherSettings(...args: unknown[]): Promise<TeacherSettings> {
  void args;
  return { gradingOptIn: false, weeklyCap: 0, digest: false, skills: [] };
}

// ---------------------------------------------------------------------------
// Ideas
// ---------------------------------------------------------------------------
interface IdeaRaw {
  id: string;
  teacher_id: string;
  teacher_name: string;
  teacher_department: string;
  teacher_title: string;
  former_faculty: boolean;
  university: string;
  title: string;
  brief: string;
  difficulty: Difficulty;
  team_size: number;
  duration_weeks: number;
  deliverables: string;
  max_teams: number;
  deadline: string | null;
  course_label: string | null;
  audience: Audience;
  status: "open" | "closed";
  teams: number;
  is_open: boolean;
  created_at: string;
  skills: { id: string; name: string }[];
  ventures?: { id: string; title: string; status: string; members: number }[];
}

export interface Idea {
  id: string;
  teacherId: string;
  teacherName: string;
  teacherLine: string;
  formerFaculty: boolean;
  university: string;
  title: string;
  brief: string;
  difficulty: Difficulty;
  teamSize: number;
  durationWeeks: number;
  deliverables: string;
  maxTeams: number;
  deadline: string | null;
  deadlineLabel: string | null;
  courseLabel: string | null;
  audience: Audience;
  status: "open" | "closed";
  teams: number;
  isOpen: boolean;
  skills: { id: string; name: string }[];
  ventures: { id: string; title: string; status: string; members: number }[] | null;
}

function idea(i: IdeaRaw): Idea {
  return {
    id: i.id,
    teacherId: i.teacher_id,
    teacherName: i.teacher_name,
    teacherLine: `${i.teacher_title}, ${i.teacher_department}`,
    formerFaculty: i.former_faculty,
    university: i.university,
    title: i.title,
    brief: i.brief,
    difficulty: i.difficulty,
    teamSize: i.team_size,
    durationWeeks: i.duration_weeks,
    deliverables: i.deliverables,
    maxTeams: i.max_teams,
    deadline: i.deadline,
    deadlineLabel: day(i.deadline),
    courseLabel: i.course_label,
    audience: i.audience,
    status: i.status,
    teams: i.teams,
    isOpen: i.is_open,
    skills: i.skills,
    ventures: i.ventures ?? null,
  };
}

export async function getIdeas(...args: unknown[]): Promise<Idea[]> {
  void args;
  return [];
}

export async function getIdea(...args: unknown[]): Promise<Idea | null> {
  void args;
  return null;
}

// ---------------------------------------------------------------------------
// Supervision, ventures, reviews
// ---------------------------------------------------------------------------
export interface TeacherVentureRow {
  id: string;
  title: string;
  status: string;
  relation: "supervising" | "invited" | "reviewed" | "ended";
  members: number;
  sinceLabel: string | null;
}

export async function getTeacherVentures(...args: unknown[]): Promise<TeacherVentureRow[]> {
  void args;
  return [];
}

export interface TeacherVenture {
  id: string;
  title: string;
  description: string;
  status: string;
  supervision: SupervisionStatus | null;
  iSupervise: boolean;
  openRequest: string | null;
  reviewed: boolean;
  canRead: boolean;
  canEndorse: boolean;
  skills: { id: string; name: string }[];
  idea: { id: string; title: string } | null;
  members: { userId: string; name: string; role: string }[];
}

export async function getTeacherVenture(...args: unknown[]): Promise<TeacherVenture | null> {
  void args;
  return null;
}

export interface TeacherContribution {
  id: string;
  author: string;
  kind: string;
  description: string;
  evidenceUrl: string | null;
  hours: number | null;
  github: boolean;
  peerVerified: boolean;
  facultyConfirmed: boolean;
  dateLabel: string;
}

export async function getTeacherContributions(...args: unknown[]): Promise<TeacherContribution[]> {
  void args;
  return [];
}

export async function getTeacherDeliverables(...args: unknown[]): Promise<{ id: string; label: string; url: string }[]> {
  void args;
  return [];
}

export interface ThreadComment {
  id: number;
  authorId: string;
  authorName: string;
  body: string;
  supervisor: boolean;
  dateLabel: string;
}
export interface SupervisorThread {
  supervisorId: string | null;
  me: string;
  comments: ThreadComment[];
}

export async function getSupervisorThread(...args: unknown[]): Promise<SupervisorThread | null> {
  void args;
  return null;
}

export interface ReviewRow {
  id: string;
  ventureId: string;
  ventureTitle: string;
  ventureStatus: string;
  requestedBy: string;
  startedByMe: boolean;
  status: ReviewRequestStatus;
  dueLabel: string;
  daysLeft: number;
  closedLabel: string | null;
}

export async function getReviewRequests(...args: unknown[]): Promise<ReviewRow[]> {
  void args;
  return [];
}

export interface ReviewRequestDetail {
  id: string;
  ventureId: string;
  ventureTitle: string;
  status: ReviewRequestStatus;
  dueLabel: string;
  requestedBy: string;
  review: { rubric: Record<string, { score: number; comment: string }>; comments: string | null; average: number; dateLabel: string } | null;
}

export async function getReviewRequest(...args: unknown[]): Promise<ReviewRequestDetail | null> {
  void args;
  return null;
}

export interface TeacherEndorseOptions {
  allowed: boolean;
  monthLeft: number;
  teammates: {
    userId: string;
    name: string;
    skills: { id: string; name: string }[];
    given: string[];
    evidence: { id: string; description: string; kind: string; skills: string[] }[];
  }[];
}

export async function getTeacherEndorseOptions(...args: unknown[]): Promise<TeacherEndorseOptions> {
  void args;
  return { allowed: false, monthLeft: 0, teammates: [] };
}

// ---------------------------------------------------------------------------
// What students see on a venture
// ---------------------------------------------------------------------------
export interface Supervision {
  teacherId: string;
  name: string;
  department: string;
  title: string;
  status: SupervisionStatus;
  startedLabel: string | null;
}

export async function getSupervision(...args: unknown[]): Promise<Supervision | null> {
  void args;
  return null;
}

export interface VentureReview {
  id: string;
  teacherName: string;
  teacherLine: string;
  formerFaculty: boolean;
  dateLabel: string;
  /** Null for people outside the team: they see that faculty reviewed, not the scores. */
  average: number | null;
  rubric: Record<string, { score: number; comment: string }> | null;
  comments: string | null;
}

export async function getVentureReviews(...args: unknown[]): Promise<VentureReview[]> {
  void args;
  return [];
}

export interface OwnReviewRequest {
  id: string;
  teacherName: string;
  status: ReviewRequestStatus;
  dueLabel: string;
}

export async function getOwnReviewRequests(...args: unknown[]): Promise<OwnReviewRequest[]> {
  void args;
  return [];
}

export interface TeacherOption {
  userId: string;
  name: string;
  department: string;
  title: string;
  full: boolean;
}

/** Approved teachers at the owner's university (empty for anyone else). */
export async function getTeachersForVenture(...args: unknown[]): Promise<TeacherOption[]> {
  void args;
  return [];
}

// ---------------------------------------------------------------------------
// Code-check grading
// ---------------------------------------------------------------------------
export interface TeacherCheckRow {
  id: string;
  student: string;
  skill: string;
  waiting: string;
  dueLabel: string | null;
  handOverLabel: string | null;
  claimedByMe: boolean;
  conflict: boolean;
  gradedLabel: string | null;
  status: string | null;
}

export async function getTeacherCodeChecks(...args: unknown[]): Promise<TeacherCheckRow[]> {
  void args;
  return [];
}

export interface TeacherCheckCase {
  id: string;
  status: "submitted" | "passed" | "failed" | string;
  skill: string;
  student: string;
  waiting: string | null;
  claimedByMe: boolean;
  claimed: boolean;
  conflict: boolean;
  prompt: string | null;
  answers: { what?: string; why?: string; change?: string } | null;
  rubric: Record<string, { pass: boolean; comment?: string }> | null;
  feedback: string | null;
}

export async function getTeacherCodeCheckCase(...args: unknown[]): Promise<TeacherCheckCase | null> {
  void args;
  return null;
}

/** The code, read from GitHub now, for the teacher who holds the check. */
export const getTeacherSnippet = getSnippet;

// ---------------------------------------------------------------------------
// /ops: approvals and concentration flags
// ---------------------------------------------------------------------------
export interface TeacherRequestRow {
  userId: string;
  name: string;
  email: string;
  universityId: string;
  university: string;
  department: string;
  title: string;
  status: TeacherStatus;
  requestedLabel: string;
  source: string | null;
  decidedLabel: string | null;
}

export async function getTeacherRequests(...args: unknown[]): Promise<TeacherRequestRow[]> {
  void args;
  return [];
}

export async function getOpsUniversities(...args: unknown[]): Promise<{ id: string; name: string }[]> {
  void args;
  return [];
}

export interface TeacherFlagRow {
  id: string;
  teacher: string;
  student: string;
  given: number;
  total: number;
  status: "open" | "cleared" | "upheld";
  age: string;
  reason: string | null;
}

export async function getTeacherFlags(...args: unknown[]): Promise<TeacherFlagRow[]> {
  void args;
  return [];
}
