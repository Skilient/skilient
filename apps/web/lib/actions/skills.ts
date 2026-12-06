"use server";

import { z } from "zod";
import { actionContext } from "@/lib/actions/context";
import { fail, type ActionResult } from "@/lib/actions/result";
import { dayLabel } from "@/lib/format/time";
import { serviceAction } from "@/lib/services/action";
import { work } from "@/lib/services/work";

/**
 * The skill drawer's evidence list (PRD 5.5 "skill drawer"): the owner's own commits
 * behind one skill. Evidence is owner-only (RLS); this reads it for the signed-in user
 * only, never for a user id from the browser.
 */

export interface EvidenceItem {
  sha: string;
  /** Owner-only view, so the real name even for private repositories. */
  repo: string | null;
  url: string | null;
  occurredAt: string;
  /** Formatted on the server (Node and browser ICU differ). */
  dateLabel: string;
  detectors: string[];
  paths: string[];
  lines: number;
  status: "counted" | "held" | "excluded" | "pending";
  exclusion: string | null;
  signed: boolean;
  /** The AI agent that wrote it, through the student's own pull request (null: their own commit). */
  aiAgent: string | null;
}

/**
 * What L3 and L4 rest on (PRD 5.5): merged pull requests, confirmed entries, endorsements; and
 * the student's own pull requests whose commits an AI agent wrote (L2, decisions 2026-10-03).
 */
export interface ProofItem {
  kind: "pull_request" | "contribution" | "endorsement" | "code_check" | "ai_pull_request";
  level: 2 | 3 | 4;
  title: string;
  detail: string | null;
  /** GitHub link for a pull request. */
  url: string | null;
  /** The venture, for a confirmed entry or an endorsement. */
  ventureId: string | null;
  dateLabel: string;
}

export interface SkillEvidence {
  items: EvidenceItem[];
  total: number;
  proofs: ProofItem[];
  /** The latest code check on this skill, and why a new one can't be requested (null: it can). */
  codeCheck: { id: string | null; status: string | null; blocker: string | null };
}

const input = z.object({ skillId: z.string().regex(/^[a-z0-9][a-z0-9-]{0,39}$/) });

export async function loadSkillEvidence(skillId: string): Promise<ActionResult<SkillEvidence>> {
  const ctx = await actionContext("skills.evidence");
  const parsed = input.safeParse({ skillId });
  if (!parsed.success) {
    ctx.done("refused", { error_code: "invalid_input" });
    return fail("invalid_input", "That skill isn't recognised. Refresh the page.");
  }
  return serviceAction(
    ctx,
    async () => {
      const w = await work();
      // Work reads the signed-in student's own evidence only, never a user id from the browser.
      const [e, check] = await Promise.all([w.skillEvidence({ skillId: parsed.data.skillId }), w.codeCheckState({ skillId: parsed.data.skillId })]);
      const items: EvidenceItem[] = e.items.map((i) => ({
        sha: i.sha,
        repo: i.repoFullName || null,
        url: i.repoFullName ? `https://github.com/${i.repoFullName}/commit/${i.sha}` : null,
        occurredAt: i.occurredAt,
        dateLabel: dayLabel(i.occurredAt),
        detectors: i.detectors,
        paths: i.paths,
        lines: i.lines,
        status: (i.status || "pending") as EvidenceItem["status"],
        exclusion: i.exclusion || null,
        signed: i.signed,
        aiAgent: i.aiAgent || null,
      }));
      const proofs: ProofItem[] = e.proofs.map((p) => ({
        kind: p.kind as ProofItem["kind"],
        level: p.level === 4 ? 4 : p.level === 2 ? 2 : 3,
        title: p.title,
        detail: p.detail || null,
        url: p.url || null,
        ventureId: p.ventureId || null,
        dateLabel: dayLabel(p.occurredAt),
      }));
      return {
        items,
        total: e.total || items.length,
        proofs,
        codeCheck: { id: check.checkId || null, status: check.status || null, blocker: check.blocker || null },
      };
    },
    { wording: { not_signed_in: "Your session expired. Sign in again to see your evidence." } },
  );
}

const claimedInput = z.object({
  skillIds: z.array(z.string().regex(/^[a-z0-9][a-z0-9-]{0,39}$/)).max(10),
});

/** Save the signed-in student's self-named (L0 claimed) skills (UX-008). */
export async function saveClaimedSkills(skillIds: string[]): Promise<ActionResult<string[]>> {
  const ctx = await actionContext("skills.claim");
  const parsed = claimedInput.safeParse({ skillIds });
  if (!parsed.success) {
    ctx.done("refused", { error_code: "invalid_input" });
    return fail("invalid_input", "Pick up to 10 skills from the list.");
  }
  return serviceAction(
    ctx,
    async () => {
      const r = await (await work()).setClaimedSkills({ skillIds: parsed.data.skillIds });
      return r.skillIds;
    },
    { revalidate: ["/me/skills", "/onboarding/skills"] },
  );
}
