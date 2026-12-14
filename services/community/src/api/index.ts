import type { ServiceImpl } from "@connectrpc/connect";
import type { CommunityService } from "@skilient/contracts/community/v1/community_pb";
import { z } from "zod";
import { noticeFacts } from "../store/notice-facts";
import { recordFacts } from "../store/record-facts";
import { reportTargets } from "../store/report-targets";
import { eventsApi } from "./events";
import { guestsApi } from "./guests";
import { paymentsApi } from "./payments";
import { societiesApi } from "./societies";
import { parse, type ApiDeps } from "./util";

export type { ApiDeps } from "./util";

/** Community's handlers, one module per area, and the batch reads other services make. */
export function createApi(deps: ApiDeps): ServiceImpl<typeof CommunityService> {
  return {
    ...societiesApi(deps),
    ...eventsApi(deps),
    ...guestsApi(deps),
    ...paymentsApi(deps),
    async societyCards(req) {
      const ids = parse(z.array(z.uuid()).max(200), req.societyIds);
      if (ids.length === 0) return { cards: [] };
      const rows = await deps.sql<{ id: string; name: string; slug: string; logo_path: string | null; status: string; university_id: string }[]>`
        select id::text, name, slug, logo_path, status, university_id::text from community.societies where id = any(${ids}::uuid[])`;
      return { cards: rows.map((r) => ({ id: r.id, name: r.name, slug: r.slug, logoPath: r.logo_path ?? "", status: r.status, universityId: r.university_id })) };
    },
    async recordFacts(req) {
      const ids = (v: string[]) => parse(z.array(z.uuid()).max(200), v);
      return recordFacts(deps.sql, { eventIds: ids(req.eventIds), termIds: ids(req.termIds), attendeeIds: ids(req.attendeeIds), societyIds: ids(req.societyIds) });
    },
    async reportTargets(req) {
      const r = parse(
        z.object({ viewerId: z.uuid(), targets: z.array(z.object({ type: z.enum(["society", "event", "event_registration"]), id: z.uuid() })).max(50) }),
        { viewerId: req.viewerId, targets: req.targets.map((t) => ({ type: t.type, id: t.id })) },
      );
      const rows = await reportTargets(deps.sql, r.viewerId, r.targets);
      return {
        facts: rows.map((x) => ({ type: x.type, id: x.id, reportable: x.reportable, ownerId: x.owner_id ?? "", authorId: x.owner_id ?? "", snapshotJson: JSON.stringify(x.snapshot) })),
      };
    },
    async noticeFacts(req) {
      const ids = (v: string[]) => parse(z.array(z.uuid()).max(200), v);
      return noticeFacts(deps.sql, {
        societyIds: ids(req.societyIds),
        eventIds: ids(req.eventIds),
        roundIds: ids(req.roundIds),
        applicationIds: ids(req.applicationIds),
        paymentIds: ids(req.paymentIds),
        messageIds: ids(req.messageIds),
        inviteIds: ids(req.inviteIds),
        registrationIds: ids(req.registrationIds),
        officerSocietyIds: ids(req.officerSocietyIds),
        audienceSocietyIds: ids(req.audienceSocietyIds),
        registrantEventIds: ids(req.registrantEventIds),
        termIds: ids(req.termIds),
      });
    },
  } as ServiceImpl<typeof CommunityService>;
}
