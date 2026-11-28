import type { ServiceImpl } from "@connectrpc/connect";
import type { CredentialsService } from "@skilient/contracts/credentials/v1/credentials_pb";
import { z } from "zod";
import { appealSubjects, reportTargets } from "../store/trust";
import { cvApi } from "./cv";
import { recordApi } from "./record";
import { parse, Uuid, type ApiDeps } from "./util";

export type { ApiDeps } from "./util";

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
  return { ...cvApi(deps), ...recordApi(deps), ...trustApi(deps) } as ServiceImpl<typeof CredentialsService>;
}
