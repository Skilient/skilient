import "server-only";

import type { CodeCheckStatus } from "@/lib/code-checks/constants";
import { cardsFor } from "@/lib/data/person-cards";
import { isRefusal, parseJson } from "@/lib/data/service-errors";
import { ageLabel, dayLabel } from "@/lib/format/time";
import { reasonOf } from "@/lib/services/refusals";
import { work } from "@/lib/services/work";

/**
 * Code-check reads (PRD 5.5), from work (W13). The student reads their own check through MyCodeCheck; graders
 * through OpsCodeCheckCase. The code itself comes from work's CodeCheckSnippet, which reads it from GitHub each
 * time and checks who is asking (never stored here either).
 */

export interface Snippet {
  path: string;
  startLine: number;
  lines: string[];
}

export type SnippetResult = { ok: true; snippet: Snippet } | { ok: false; reason: "gone" | "unavailable" };

export async function getSnippet(checkId: string): Promise<SnippetResult> {
  try {
    const r = await (await work()).codeCheckSnippet({ checkId });
    if (!r.lines.length) return { ok: false, reason: "unavailable" };
    return { ok: true, snippet: { path: r.path, startLine: r.startLine, lines: r.lines } };
  } catch (error) {
    return { ok: false, reason: reasonOf(error, "work") === "snippet_gone" ? "gone" : "unavailable" };
  }
}

export interface MyCodeCheck {
  id: string;
  skillId: string;
  skillName: string;
  status: CodeCheckStatus;
  prompt: string | null;
  path: string | null;
  answers: { what?: string; why?: string; change?: string };
  rubric: Record<string, { pass: boolean; comment?: string }> | null;
  feedback: string | null;
  /** Seconds left in the attempt (with no grace), computed on the server. */
  secondsLeft: number | null;
  snippetServed: boolean;
  requestedLabel: string;
  submittedLabel: string | null;
  unavailableReason: string | null;
}

export async function getMyCodeCheck(id: string): Promise<MyCodeCheck | null> {
  if (!/^[0-9a-f-]{36}$/i.test(id)) return null;
  let c;
  try {
    c = parseJson<{
      id: string; skill_id: string; skill_name: string; status: CodeCheckStatus; prompt: string | null; path: string | null;
      answers: MyCodeCheck["answers"] | null; rubric: MyCodeCheck["rubric"]; feedback: string | null; deadline_at: string | null;
      snippet_served: boolean; requested_at: string; submitted_at: string | null; unavailable_reason: string | null;
    }>((await (await work()).myCodeCheck({ checkId: id })).json);
  } catch (error) {
    if (isRefusal(error, "not_found")) return null;
    throw error;
  }
  if (!c) return null;
  return {
    id: c.id,
    skillId: c.skill_id,
    skillName: c.skill_name,
    status: c.status,
    prompt: c.prompt,
    path: c.path,
    answers: c.answers ?? {},
    rubric: c.rubric ?? null,
    feedback: c.feedback,
    secondsLeft: c.deadline_at ? Math.max(0, Math.floor((Date.parse(c.deadline_at) - Date.now()) / 1000)) : null,
    snippetServed: c.snippet_served,
    requestedLabel: dayLabel(c.requested_at),
    submittedLabel: c.submitted_at ? dayLabel(c.submitted_at) : null,
    unavailableReason: c.unavailable_reason,
  };
}

export interface CodeCheckQueueRow {
  id: string;
  student: string;
  skill: string;
  status: CodeCheckStatus;
  claimedBy: string | null;
  claimedByMe: boolean;
  conflict: boolean;
  age: string;
  overdue: boolean;
  gradedLabel: string | null;
}

export async function getCodeCheckQueue(status: "submitted" | "graded"): Promise<CodeCheckQueueRow[]> {
  const rows =
    parseJson<
      { id: string; user_id: string; skill_name: string; status: CodeCheckStatus; claimed_by: string | null; claimed_by_me: boolean; conflict: boolean; submitted_at: string | null; overdue: boolean; graded_at: string | null }[]
    >((await (await work()).opsCodeCheckQueue({ status })).json) ?? [];
  const cards = await cardsFor(rows.flatMap((r) => [r.user_id, r.claimed_by]));
  return rows.map((r) => ({
    id: r.id,
    student: cards.get(r.user_id)?.name ?? "A student",
    skill: r.skill_name,
    status: r.status,
    claimedBy: r.claimed_by ? (cards.get(r.claimed_by)?.name ?? null) : null,
    claimedByMe: r.claimed_by_me ?? false,
    conflict: r.conflict ?? false,
    age: r.submitted_at ? ageLabel(r.submitted_at) : "",
    overdue: r.overdue ?? false,
    gradedLabel: r.graded_at ? dayLabel(r.graded_at) : null,
  }));
}

export interface CodeCheckCase {
  id: string;
  student: string;
  skill: string;
  status: CodeCheckStatus;
  prompt: string | null;
  path: string | null;
  answers: { what?: string; why?: string; change?: string };
  rubric: Record<string, { pass: boolean; comment?: string }> | null;
  feedback: string | null;
  claimedBy: string | null;
  claimedByMe: boolean;
  conflict: boolean;
  age: string;
  overdue: boolean;
}

export async function getCodeCheckCase(id: string): Promise<CodeCheckCase | null> {
  if (!/^[0-9a-f-]{36}$/i.test(id)) return null;
  const c = parseJson<{
    id: string; user_id: string; skill_name: string; status: CodeCheckStatus; prompt: string | null; path: string | null;
    answers: CodeCheckCase["answers"] | null; rubric: CodeCheckCase["rubric"]; feedback: string | null; claimed_by: string | null;
    claimed_by_me: boolean; conflict: boolean; submitted_at: string | null; overdue: boolean;
  }>((await (await work()).opsCodeCheckCase({ id })).json);
  if (!c) return null;
  const cards = await cardsFor([c.user_id, c.claimed_by]);
  return {
    id: c.id,
    student: cards.get(c.user_id)?.name ?? "A student",
    skill: c.skill_name,
    status: c.status,
    prompt: c.prompt,
    path: c.path,
    answers: c.answers ?? {},
    rubric: c.rubric ?? null,
    feedback: c.feedback,
    claimedBy: c.claimed_by ? (cards.get(c.claimed_by)?.name ?? null) : null,
    claimedByMe: c.claimed_by_me ?? false,
    conflict: c.conflict ?? false,
    age: c.submitted_at ? ageLabel(c.submitted_at) : "",
    overdue: c.overdue ?? false,
  };
}
