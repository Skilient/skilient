"use server";

import { z } from "zod";
import { rpcAction } from "@/lib/actions/recruit-run";
import type { ActionResult } from "@/lib/actions/result";
import { market } from "@/lib/services/market";

/**
 * /ops for the recruiter side (PRD 5.20, 5.26): organisation verification, competition brief review
 * and the spam review. Accounts staff on a two-factor session only; every SQL function re-checks that
 * and writes its ops_audit_log row.
 */

const uuid = z.uuid();
const reason = z.string().trim().max(2000, "Keep the reason under 2,000 characters.");

export async function decideOrg(id: string, action: "verify" | "reject" | "suspend" | "reinstate", why: string): Promise<ActionResult> {
  return rpcAction({
    name: "ops.decide_org",
    schema: z.object({
      id: uuid,
      action: z.enum(["verify", "reject", "suspend", "reinstate"]),
      why: reason.refine((r) => !["reject", "suspend"].includes(action) || r.length >= 3, "Give a reason the organisation can read."),
    }),
    input: { id, action, why },
    run: async (v) => {
      await (await market()).decideOrg({ orgId: v.id, action: v.action, reason: v.why });
    },
    revalidate: ["/ops/orgs", `/ops/orgs/${id}`],
  });
}

export async function reviewCompetition(id: string, approve: boolean, why: string): Promise<ActionResult> {
  return rpcAction({
    name: "ops.review_competition",
    schema: z.object({ id: uuid, approve: z.boolean(), why: reason.refine((r) => approve || r.length >= 3, "Tell the organisation why.") }),
    input: { id, approve, why },
    run: async (v) => {
      await (await market()).reviewCompetition({ competitionId: v.id, approve: v.approve, reason: v.why });
    },
    revalidate: ["/ops/orgs/competitions"],
  });
}

export async function resolveSpamReview(id: string, action: "clear" | "suspend", why: string): Promise<ActionResult> {
  return rpcAction({
    name: "ops.resolve_spam_review",
    schema: z.object({ id: uuid, action: z.enum(["clear", "suspend"]), why: reason.min(3, "Give a reason.") }),
    input: { id, action, why },
    run: async (v) => {
      await (await market()).resolveSpamReview({ reviewId: v.id, action: v.action, reason: v.why });
    },
    revalidate: ["/ops/orgs", "/ops/orgs/spam"],
  });
}
