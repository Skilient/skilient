"use server";

import { fail, type ActionResult } from "@/lib/actions/result";
import type { Audience, Difficulty } from "@/lib/teach/constants";

/**
 * Teacher portal actions (PRD 5.21). The faculty portal waits (decision 11 of 2026-11-22):
 * no service owns its data in this phase (W13). Exported types stay for the dormant pages.
 */
const FACULTY_CLOSED = fail("not_now", "The faculty portal isn't open yet.");

export async function requestTeacherRole(...args: unknown[]): Promise<ActionResult<{ status: string }>> {
  void args;
  return FACULTY_CLOSED;
}

export async function saveTeacherSettings(...args: unknown[]): Promise<ActionResult> {
  void args;
  return FACULTY_CLOSED;
}

export interface IdeaInput {
  title: string;
  brief: string;
  skills: string[];
  difficulty: Difficulty;
  teamSize: number;
  durationWeeks: number;
  deliverables: string;
  maxTeams: number;
  deadline: string;
  courseLabel: string;
  audience: Audience;
}

export async function saveIdea(...args: unknown[]): Promise<ActionResult<{ id: string }>> {
  void args;
  return FACULTY_CLOSED;
}

export async function setIdeaOpen(...args: unknown[]): Promise<ActionResult> {
  void args;
  return FACULTY_CLOSED;
}

export async function startVentureFromIdea(...args: unknown[]): Promise<ActionResult<{ id: string }>> {
  void args;
  return FACULTY_CLOSED;
}

export async function inviteSupervisor(...args: unknown[]): Promise<ActionResult> {
  void args;
  return FACULTY_CLOSED;
}

export async function respondSupervision(...args: unknown[]): Promise<ActionResult> {
  void args;
  return FACULTY_CLOSED;
}

export async function endSupervision(...args: unknown[]): Promise<ActionResult> {
  void args;
  return FACULTY_CLOSED;
}

export async function postSupervisorComment(...args: unknown[]): Promise<ActionResult> {
  void args;
  return FACULTY_CLOSED;
}

export async function confirmAsSupervisor(...args: unknown[]): Promise<ActionResult> {
  void args;
  return FACULTY_CLOSED;
}

export async function requestReview(...args: unknown[]): Promise<ActionResult> {
  void args;
  return FACULTY_CLOSED;
}

export async function startReview(...args: unknown[]): Promise<ActionResult<{ id: string }>> {
  void args;
  return FACULTY_CLOSED;
}

export async function closeReviewRequest(...args: unknown[]): Promise<ActionResult> {
  void args;
  return FACULTY_CLOSED;
}

export interface ReviewInput {
  request: string;
  rubric: Record<string, { score: number; comment: string }>;
  comments: string;
}

export async function submitReview(...args: unknown[]): Promise<ActionResult> {
  void args;
  return FACULTY_CLOSED;
}

export interface TeacherEndorseInput {
  ventureId: string;
  endorseeId: string;
  items: { skillId: string; evidenceId: string | null }[];
  note?: string;
}

export async function teacherEndorse(...args: unknown[]): Promise<ActionResult<{ count: number }>> {
  void args;
  return FACULTY_CLOSED;
}

export async function claimTeacherCheck(...args: unknown[]): Promise<ActionResult> {
  void args;
  return FACULTY_CLOSED;
}

export async function gradeTeacherCheck(...args: unknown[]): Promise<ActionResult<{ passed: boolean }>> {
  void args;
  return FACULTY_CLOSED;
}
