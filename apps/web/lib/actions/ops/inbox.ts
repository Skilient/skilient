"use server";

import { z } from "zod";
import { actionContext } from "@/lib/actions/context";
import { fail, type ActionResult } from "@/lib/actions/result";
import { serviceAction } from "@/lib/services/action";
import { community, ranking, work } from "@/lib/services/owners";
import { trust } from "@/lib/services/trust";

/**
 * Claiming from the ops inbox (PRD 5.26): each claimable queue keeps its own claim function
 * (role check, "someone else has it", audit row); this only picks the right one.
 */
const CLAIMS = {
  reports: { uuid: true, page: (id: string) => `/ops/reports/${id}` },
  credentials: { uuid: true, page: (id: string) => `/ops/evidence/credentials/${id}` },
  github_flags: { uuid: false, page: (id: string) => `/ops/evidence/flags/${id}` },
  code_checks: { uuid: true, page: (id: string) => `/ops/evidence/code-checks/${id}` },
  ranking_flags: { uuid: true, page: (id: string) => `/ops/evidence/ranking/${id}` },
  feedback: { uuid: true, page: (id: string) => `/ops/feedback/${id}` },
  appeals: { uuid: true, page: (id: string) => `/ops/appeals/${id}` },
  societies: { uuid: true, page: (id: string) => `/ops/societies/${id}` },
} as const;

export type ClaimableQueue = keyof typeof CLAIMS;

export async function claimInboxItem(queue: string, id: string, claim: boolean): Promise<ActionResult> {
  const ctx = await actionContext("ops.inbox_claim");
  const parsed = z
    .object({ queue: z.enum(Object.keys(CLAIMS) as [ClaimableQueue, ...ClaimableQueue[]]), id: z.string().max(64), claim: z.boolean() })
    .safeParse({ queue, id, claim });
  const spec = parsed.success ? CLAIMS[parsed.data.queue] : null;
  const idOk = spec ? (spec.uuid ? z.uuid().safeParse(id).success : /^[1-9][0-9]{0,17}$/.test(id)) : false;
  if (!parsed.success || !spec || !idOk) {
    ctx.done("refused", { error_code: "invalid_input" });
    return fail("invalid_input", "That item doesn't exist.");
  }
  const queueName = parsed.data.queue;
  return serviceAction(
    ctx,
    async () => {
      // Each queue keeps its owner's claim method (role check, "someone else has it", audit row); this only picks it.
      switch (queueName) {
        case "reports":
          await (await trust()).claimCase({ caseId: id, claim });
          break;
        case "credentials":
          await (await work()).opsClaimCredential({ id, claim });
          break;
        case "github_flags":
          await (await work()).opsClaimReviewFlag({ id, claim });
          break;
        case "code_checks":
          await (await work()).opsClaimCodeCheck({ id, claim });
          break;
        case "ranking_flags":
          await (await ranking()).claimRankingFlag({ id, claim });
          break;
        case "feedback":
          await (await trust()).claimFeedback({ feedbackId: id, claim });
          break;
        case "appeals":
          await (await trust()).claimAppeal({ appealId: id, claim });
          break;
        case "societies":
          await (await community()).claimSociety({ societyId: id, claim });
          break;
      }
      return null;
    },
    { revalidate: ["/ops", spec!.page(id)] },
  );
}
