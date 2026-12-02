"use server";

import { z } from "zod";
import { actionContext } from "@/lib/actions/context";
import { fail, type ActionResult } from "@/lib/actions/result";
import { getCurrentUser } from "@/lib/auth/current-user";
import { siteUrl } from "@/lib/cv/site";
import { CV_SECTIONS } from "@/lib/cv/types";
import { serviceAction } from "@/lib/services/action";
import { credentials } from "@/lib/services/credentials";

/**
 * /me/cv actions (PRD 5.18; decisions.md 2026-10-01). Credentials acts on the caller's own CV only; share
 * links need Spark, re-issue and the Pro refresh are credentials' own rules, and only it signs.
 */

const uuid = z.uuid();

const settingsSchema = z.object({
  sections: z.array(z.enum(CV_SECTIONS)).min(1, "Keep at least one section.").max(CV_SECTIONS.length),
  showPercentile: z.boolean(),
  showEmail: z.boolean(),
  visibility: z.enum(["private", "link", "recruiters"]),
});

export async function saveCvSettings(input: z.input<typeof settingsSchema>): Promise<ActionResult> {
  const ctx = await actionContext("cv.settings");
  const parsed = settingsSchema.safeParse(input);
  if (!parsed.success || new Set(parsed.data.sections).size !== parsed.data.sections.length) {
    ctx.done("refused", { error_code: "invalid_input" });
    return fail("invalid_input", parsed.success ? "Each section can appear once." : (parsed.error.issues[0]?.message ?? "Check your choices."));
  }
  const d = parsed.data;
  return serviceAction(
    ctx,
    async () => {
      await (await credentials()).saveCvSettings({ sections: d.sections, showPercentile: d.showPercentile, showEmail: d.showEmail, visibility: d.visibility });
      return null;
    },
    { revalidate: ["/me/cv"] },
  );
}

const linkSchema = z.object({
  label: z.string().trim().max(60, "Keep the label under 60 characters.").optional(),
  days: z.union([z.literal(7), z.literal(30), z.literal(90), z.null()]),
});

/** The token is made and kept by credentials (only its hash is stored), so the link is shown once. */
export async function createShareLink(input: z.input<typeof linkSchema>): Promise<ActionResult<{ url: string }>> {
  const ctx = await actionContext("cv.share_link_create");
  const parsed = linkSchema.safeParse(input);
  if (!parsed.success) {
    ctx.done("refused", { error_code: "invalid_input" });
    return fail("invalid_input", parsed.error.issues[0]?.message ?? "Choose how long the link lasts.");
  }
  return serviceAction(
    ctx,
    async () => {
      const [r, me] = await Promise.all([
        (await credentials()).createCvShareLink({ label: parsed.data.label ?? "", days: parsed.data.days ?? 0 }),
        getCurrentUser(),
      ]);
      return { url: `${siteUrl()}/cv/${me?.username ?? "me"}?t=${r.token}` };
    },
    { revalidate: ["/me/cv"] },
  );
}

export async function revokeShareLink(id: string): Promise<ActionResult> {
  const ctx = await actionContext("cv.share_link_revoke");
  const parsed = uuid.safeParse(id);
  if (!parsed.success) {
    ctx.done("refused", { error_code: "invalid_input" });
    return fail("invalid_input", "That link doesn't exist.");
  }
  return serviceAction(
    ctx,
    async () => {
      await (await credentials()).revokeCvShareLink({ linkId: parsed.data });
      return null;
    },
    { revalidate: ["/me/cv"] },
  );
}

export async function revokeCvVersion(id: string): Promise<ActionResult> {
  const ctx = await actionContext("cv.revoke");
  const parsed = uuid.safeParse(id);
  if (!parsed.success) {
    ctx.done("refused", { error_code: "invalid_input" });
    return fail("invalid_input", "That version doesn't exist.");
  }
  return serviceAction(
    ctx,
    async () => {
      await (await credentials()).revokeCv({ recordId: parsed.data });
      return null;
    },
    { revalidate: ["/me/cv"] },
  );
}

const SIGN_WORDING = {
  refresh_pro: "Refreshing any time is a Student Pro feature. Your CV refreshes on the 1st of each month.",
};

async function signAs(action: "reissue" | "refresh", name: string): Promise<ActionResult<{ code: string | null }>> {
  const ctx = await actionContext(name);
  return serviceAction(
    ctx,
    async () => {
      const r = await (await credentials()).issueCv({ action });
      return { code: r.code || null };
    },
    { revalidate: ["/me/cv"], wording: SIGN_WORDING },
  );
}

/** The revoked newest version's content, signed again under a new code (no data refresh). */
export async function reissueCv(): Promise<ActionResult<{ code: string | null }>> {
  return signAs("reissue", "cv.reissue");
}

/** Student Pro: a new version with today's data (registry key cv.refresh_on_demand). */
export async function refreshCv(): Promise<ActionResult<{ code: string | null }>> {
  return signAs("refresh", "cv.refresh");
}
