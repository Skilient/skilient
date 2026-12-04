import type { ServiceImpl } from "@connectrpc/connect";
import type { CredentialsService } from "@skilient/contracts/credentials/v1/credentials_pb";
import { callOf, rateLimit } from "@skilient/platform";
import { z } from "zod";
import { refused } from "../refusals";
import { appealSubjects, reportTargets } from "../store/trust";
import { cvApi } from "./cv";
import { recordApi } from "./record";
import { parse, Uuid, type ApiDeps } from "./util";

export type { ApiDeps } from "./util";

const RateScope = z.enum(["cv_verify", "cv_pdf", "record_pdf"]);
const SubjectHash = z.string().regex(/^[0-9a-f]{64}$/);

/** Shared sliding-window limits for public /verify lookups and PDF exports across all web replicas (W13 Q6). */
function rateLimitApi(deps: ApiDeps): Pick<ServiceImpl<typeof CredentialsService>, "checkRateLimit"> {
  return {
    async checkRateLimit(req, ctx) {
      const scope = parse(RateScope, req.scope);
      if (scope === "cv_verify") {
        const subject = req.subjectHash ? parse(SubjectHash, req.subjectHash) : "unknown";
        const allowed = await deps.sql.begin((tx) => rateLimit(tx, `cv_verify:${subject}`, 30, 60));
        return { allowed };
      }
      const userId = callOf(ctx).user?.id;
      if (!userId) throw refused("not_signed_in");
      const allowed = await deps.sql.begin((tx) => rateLimit(tx, `${scope}:${userId}`, 5, 60));
      return { allowed };
    },
  };
}

/** Trust's reads (W10): reported Record entries and appealable revocations. */
function trustApi(deps: ApiDeps): Pick<ServiceImpl<typeof CredentialsService>, "reportTargets" | "appealSubjects"> {
  return {
    async reportTargets(req) {
      const r = parse(z.object({ viewerId: Uuid, targets: z.array(z.object({ type: z.literal("record_entry"), id: Uuid })).max(50) }), {
        viewerId: req.viewerId,
        targets: req.targets.map((t) => ({ type: t.type, id: t.id })),
      });
      const rows = await reportTargets(deps.sql, r.viewerId, r.targets.map((t) => t.id));
      return {
        facts: rows.map((x) => ({ type: "record_entry", id: x.id, reportable: x.reportable, ownerId: x.owner_id ?? "", authorId: x.owner_id ?? "", snapshotJson: JSON.stringify(x.snapshot) })),
      };
    },
    async appealSubjects(req) {
      const q = parse(z.object({ userId: z.union([z.literal(""), Uuid]), subjects: z.array(z.object({ type: z.string().max(40), id: Uuid })).max(50) }), {
        userId: req.userId,
        subjects: req.subjects.map((s) => ({ type: s.type, id: s.id })),
      });
      const rows = await appealSubjects(deps.sql, { userId: q.userId || null, subjects: q.subjects });
      return {
        subjects: rows.map((s) => ({
          type: s.type,
          id: s.id,
          ownerId: s.owner_id,
          staffId: s.staff_id ?? "",
          decidedAt: new Date(s.decided_at).toISOString(),
          deciderRole: "trust_reviewer",
          summaryJson: JSON.stringify(s.summary),
        })),
      };
    },
  };
}

/** Credentials' handlers, one module per area. */
export function createApi(deps: ApiDeps): ServiceImpl<typeof CredentialsService> {
  return { ...cvApi(deps), ...recordApi(deps), ...trustApi(deps), ...rateLimitApi(deps) } as ServiceImpl<typeof CredentialsService>;
}
