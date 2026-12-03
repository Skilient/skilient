"use server";

import { fail, type ActionResult } from "@/lib/actions/result";

/**
 * Teacher verification in /ops (PRD 5.21, 5.26). The faculty portal waits
 * (decision 11 of 2026-11-22): no service owns its data in this phase (W13).
 */
const FACULTY_CLOSED = fail("not_now", "The faculty portal isn't open yet.");

export async function approveTeacher(...args: unknown[]): Promise<ActionResult> {
  void args;
  return FACULTY_CLOSED;
}

export async function revokeTeacher(...args: unknown[]): Promise<ActionResult> {
  void args;
  return FACULTY_CLOSED;
}

export async function importFacultyCsv(...args: unknown[]): Promise<ActionResult<{ count: number }>> {
  void args;
  return FACULTY_CLOSED;
}

export async function reviewTeacherFlag(...args: unknown[]): Promise<ActionResult> {
  void args;
  return FACULTY_CLOSED;
}
