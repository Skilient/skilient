"use server";

import { fail as closedFail } from "@/lib/actions/result";

/** The faculty portal waits (decision 11 of 2026-11-22): no service owns its data in this phase (W13). */
const FACULTY_CLOSED = closedFail("not_now", "The faculty portal isn't open yet.");

import { z } from "zod";
import { actionContext } from "@/lib/actions/context";
import { fail, type ActionResult } from "@/lib/actions/result";

/**
 * Teacher verification in /ops (PRD 5.21, 5.26): accounts staff approve or remove teachers and
 * import faculty CSVs; trust reviewers decide endorsement-concentration flags. Each SQL function
 * re-checks the role and the two-factor session and writes its ops_audit_log row.
 */

const uuid = z.uuid();
const reason = z.string().trim().min(3, "Give a reason.").max(2000, "Keep the reason under 2,000 characters.");

export async function approveTeacher(...args: unknown[]): Promise<ActionResult> {
  void args;
  return FACULTY_CLOSED;
}

export async function revokeTeacher(...args: unknown[]): Promise<ActionResult> {
  void args;
  return FACULTY_CLOSED;
}

/** One email per line, optionally "email,department,title". */
function parseCsv(text: string): { email: string; department?: string; title?: string }[] {
  return text
    .split(/\r?\n/)
    .map((line) => line.trim())
    .filter((line) => line && !/^email\b/i.test(line))
    .map((line) => {
      const [email, department, title] = line.split(",").map((c) => c.trim().replace(/^"|"$/g, ""));
      return { email: email.toLowerCase(), ...(department ? { department } : {}), ...(title ? { title } : {}) };
    });
}

export async function importFacultyCsv(...args: unknown[]): Promise<ActionResult<{ count: number }>> {
  void args;
  return FACULTY_CLOSED;
}

export async function reviewTeacherFlag(...args: unknown[]): Promise<ActionResult> {
  void args;
  return FACULTY_CLOSED;
}
