import { create } from "@bufbuild/protobuf";
import type { HandlerContext, ServiceImpl } from "@connectrpc/connect";
import * as M from "@skilient/contracts/market/v1/market_pb";
import { refused } from "../refusals";
import * as CM from "../store/comms";
import { member } from "../store/db";
import * as F from "../store/fairs";
import * as R from "../store/records";
import { isRoleOf } from "../store/uni";
import { aalOf, doc, id, keyOf, me, obj, onward, opt, optId, org, staff, uni, unrestricted, userOf, write, type ApiDeps } from "./util";

type Impl = Partial<ServiceImpl<typeof M.MarketService>>;

/** The universities where the caller holds a seat in one of the roles (none without two-factor). */
async function seatsAt(deps: ApiDeps, ctx: HandlerContext, roles: string[]): Promise<string[]> {
  const user = userOf(ctx);
  if (!user || aalOf(ctx) !== "aal2") return [];
  const r = await deps.sql<{ u: string }[]>`select university_id::text as u from market.university_admins where user_id = ${user.id} and role::text = any(${roles}::text[])`;
  return r.map((x) => x.u);
}

/** Announcements, hides, university events, fairs, hackathons, student records and the dashboard. */
export function campusApi(deps: ApiDeps): Impl {
  const { sql } = deps;
  return {
    // ---- Announcements (content holds the posts) ----
    async uniPostAnnouncement(req, ctx) {
      const seat = await uni(deps, ctx, ["owner", "admin", "comms", "coordinator"]);
      unrestricted(ctx);
      const p = obj<CM.AnnouncementInput>(req.json);
      const f = (await deps.ports.universityFacts([seat.university_id], onward(ctx))).get(seat.university_id);
      return write(deps, ctx, M.UniPostAnnouncementRequestSchema, M.UniPostAnnouncementResponseSchema, req, async (tx) => {
        const a = await CM.checkAnnouncement(tx, seat, p, f?.departments.map((d) => d.id) ?? []);
        const postId = await deps.ports.postAnnouncement(
          { authorId: seat.user_id, universityId: seat.university_id, body: a.body, category: a.category ?? "", expiresDays: a.days, pinDays: a.pin, departmentIds: a.departments, batches: a.batches },
          onward(ctx),
        );
        await CM.announced(tx, seat, postId, a);
        return { postId };
      });
    },
    async uniEndAnnouncement(req, ctx) {
      const seat = await uni(deps, ctx, ["owner", "admin", "comms", "coordinator"]);
      const postId = id(req.postId);
      await CM.checkEnd(sql, seat, postId);
      return write(deps, ctx, M.UniEndAnnouncementRequestSchema, M.UniEndAnnouncementResponseSchema, req, async (tx) => {
        await deps.ports.endAnnouncement(seat.university_id, postId, onward(ctx));
        await CM.ended(tx, seat, postId);
        return {};
      });
    },
    async uniAnnouncements(_req, ctx) {
      const seat = await uni(deps, ctx, ["owner", "admin", "comms", "coordinator"]);
      const call = onward(ctx);
      const log = await sql<{ post_id: string; created_by: string | null }[]>`
        select post_id::text, created_by::text from market.announcement_log where university_id = ${seat.university_id} order by created_at desc limit 100`;
      const [f, items, cats, today] = await Promise.all([
        deps.ports.universityFacts([seat.university_id], call).then((m) => m.get(seat.university_id)),
        deps.ports.announcements({ universityId: seat.university_id, postIds: log.map((l) => l.post_id) }, call),
        sql<{ c: string[] }[]>`select announcement_categories as c from market.ecosphere_config where university_id = ${seat.university_id}`,
        CM.postedToday(sql, seat.university_id),
      ]);
      const mine = new Set(log.filter((l) => l.created_by === seat.user_id).map((l) => l.post_id));
      const names = new Map((f?.departments ?? []).map((d) => [d.id, d.name]));
      const visible = items.filter(
        (i) => seat.role !== "coordinator" || mine.has(String(i["id"])) || ((i["department_ids"] as string[] | undefined) ?? []).includes(seat.department_id ?? ""),
      );
      const out = {
        posted_today: today,
        daily_limit: 3,
        categories: cats[0]?.c ?? [],
        departments: (f?.departments ?? []).filter((d) => seat.role !== "coordinator" || d.id === seat.department_id).map((d) => ({ id: d.id, name: d.name })).sort((a, b) => (a.name < b.name ? -1 : 1)),
        items: visible.map((i) => {
          const depts = ((i["department_ids"] as string[] | undefined) ?? []).map((d) => names.get(d) ?? null).filter((x): x is string => x !== null).sort();
          const batches = (i["batches"] as number[] | undefined) ?? [];
          return {
            id: i["id"],
            body: i["body"],
            category: i["category"],
            created_at: i["created_at"],
            expires_at: i["expires_at"],
            pinned_until: i["pinned_until"],
            author: i["author_id"] ? `$name:${String(i["author_id"])}` : null,
            hidden: i["hidden"],
            departments: depts.length ? depts : null,
            batches: batches.length ? [...batches].sort((a, b) => a - b) : null,
          };
        }),
      };
      return create(M.UniAnnouncementsResponseSchema, { json: await doc(deps, ctx, out) });
    },

    // ---- University hides (content hides; trust opens the case) ----
    async uniHide(req, ctx) {
      const seat = await uni(deps, ctx);
      const targetId = id(req.targetId);
      const call = onward(ctx);
      const [t, unis] = await Promise.all([
        req.targetType === "post" || req.targetType === "comment" ? deps.ports.hideTarget({ universityId: seat.university_id, targetType: req.targetType, targetId }, call) : Promise.resolve(null),
        deps.ports.universities(call).catch(() => new Map()),
      ]);
      // The case quotes the university by name, as the stack's snapshot did.
      if (t) t.snapshot = { ...t.snapshot, hidden_by_university: (unis.get(seat.university_id) as { name?: string } | undefined)?.name ?? null };
      return write(deps, ctx, M.UniHideRequestSchema, M.UniHideResponseSchema, req, async (tx) => {
        await CM.checkHide(tx, seat, req.targetType, req.reason, t);
        const caseId = await deps.ports.openUniversityCase(
          { targetType: req.targetType, targetId, ownerId: t!.authorId ?? "", snapshot: t!.snapshot, universityId: seat.university_id, reason: req.reason.trim() },
          call,
        );
        return { hideId: await CM.recordHide(tx, { seat, type: req.targetType, id: targetId, reason: req.reason, t: t!, caseId }) };
      });
    },
    async uniModeration(_req, ctx) {
      const seat = await uni(deps, ctx);
      // Moderators' cases on the university's feed are trust's (see the status doc); the hides are market's.
      return create(M.UniModerationResponseSchema, { json: await doc(deps, ctx, { hides: await CM.hidesFor(sql, seat.university_id), cases: [] }) });
    },
    async opsUniversityHides(req, ctx) {
      await staff(deps, ctx, "moderator");
      return create(M.OpsUniversityHidesResponseSchema, { json: await doc(deps, ctx, await CM.opsHides(sql, optId(req.caseId))) });
    },

    // ---- University events ----
    async eventsList(req, ctx) {
      const v = await CM.viewerOf(sql, me(ctx));
      const org = await seatsAt(deps, ctx, ["owner", "admin", "comms"]);
      return create(M.EventsListResponseSchema, { json: await doc(deps, ctx, await CM.eventsList(sql, v, req.when || "upcoming", org)) });
    },
    async eventDetail(req, ctx) {
      const v = await CM.viewerOf(sql, me(ctx));
      const [org, staffAt] = await Promise.all([seatsAt(deps, ctx, ["owner", "admin", "comms"]), seatsAt(deps, ctx, ["owner", "admin", "comms", "career", "coordinator"])]);
      return create(M.EventDetailResponseSchema, { json: await doc(deps, ctx, await CM.eventDetail(sql, v, id(req.eventId), org, staffAt)) });
    },
    async saveEvent(req, ctx) {
      const seat = await uni(deps, ctx, ["owner", "admin", "comms"]);
      const eventId = optId(req.eventId);
      const p = obj<CM.EventInput>(req.json);
      return write(deps, ctx, M.SaveEventRequestSchema, M.SaveEventResponseSchema, req, async (tx) => ({ eventId: await CM.saveEvent(tx, seat, eventId, p) }));
    },
    async cancelEvent(req, ctx) {
      const seat = await uni(deps, ctx, ["owner", "admin", "comms"]);
      const eventId = id(req.eventId);
      return write(deps, ctx, M.CancelEventRequestSchema, M.CancelEventResponseSchema, req, async (tx) => (await CM.cancelEvent(tx, seat, eventId), {}));
    },
    async rsvpEvent(req, ctx) {
      const v = await CM.viewerOf(sql, me(ctx));
      unrestricted(ctx);
      const eventId = id(req.eventId);
      return write(deps, ctx, M.RsvpEventRequestSchema, M.RsvpEventResponseSchema, req, async (tx) => (await CM.rsvp(tx, v, eventId), {}));
    },
    async cancelRsvp(req, ctx) {
      const user = me(ctx);
      const eventId = id(req.eventId);
      return write(deps, ctx, M.CancelRsvpRequestSchema, M.CancelRsvpResponseSchema, req, async (tx) => (await CM.cancelRsvp(tx, user, eventId), {}));
    },
    async eventCheckinCode(req, ctx) {
      const org = await seatsAt(deps, ctx, ["owner", "admin", "comms"]);
      return create(M.EventCheckinCodeResponseSchema, { json: JSON.stringify(await CM.checkinCode(sql, keyOf(deps.keys.checkin), id(req.eventId), org)) });
    },
    async checkInEvent(req, ctx) {
      const v = await CM.viewerOf(sql, me(ctx));
      const eventId = id(req.eventId);
      const key = keyOf(deps.keys.checkin);
      return write(deps, ctx, M.CheckInEventRequestSchema, M.CheckInEventResponseSchema, req, async (tx) => ({ result: await CM.checkIn(tx, key, v, eventId, req.token) }));
    },
    async uniEvents(_req, ctx) {
      const seat = await uni(deps, ctx, ["owner", "admin", "comms", "career", "coordinator"]);
      return create(M.UniEventsResponseSchema, { json: JSON.stringify(await CM.uniEvents(sql, seat)) });
    },

    // ---- Fairs ----
    async saveJobFair(req, ctx) {
      const seat = await uni(deps, ctx, ["owner", "admin", "career"]);
      const fairId = optId(req.fairId);
      const p = obj(req.json);
      return write(deps, ctx, M.SaveJobFairRequestSchema, M.SaveJobFairResponseSchema, req, async (tx) => ({ fairId: await F.saveFair(tx, seat, fairId, p as never) }));
    },
    async setJobFairStatus(req, ctx) {
      const seat = await uni(deps, ctx, ["owner", "admin", "career"]);
      const fairId = id(req.fairId);
      return write(deps, ctx, M.SetJobFairStatusRequestSchema, M.SetJobFairStatusResponseSchema, req, async (tx) => (await F.setFairStatus(tx, seat, fairId, req.action), {}));
    },
    async inviteFairCompany(req, ctx) {
      const seat = await uni(deps, ctx, ["owner", "admin", "career"]);
      const fairId = id(req.fairId);
      const email = req.email.trim().toLowerCase();
      const domain = email.split("@").pop() ?? "";
      const call = onward(ctx);
      const [personal, unis] = await Promise.all([deps.ports.personalDomains([domain], call), deps.ports.universitiesOfDomain(domain, call)]);
      return write(deps, ctx, M.InviteFairCompanyRequestSchema, M.InviteFairCompanyResponseSchema, req, async (tx) => ({
        inviteId: await F.inviteCompany(tx, seat, { fairId, email: req.email, tokenHash: req.tokenHash, recruiterDomain: Boolean(domain) && !personal.has(domain) && unis.length === 0 }),
      }));
    },
    async acceptFairInvite(req, ctx) {
      const orgId = await org(deps, ctx, ["admin"], false);
      return write(deps, ctx, M.AcceptFairInviteRequestSchema, M.AcceptFairInviteResponseSchema, req, async (tx) => ({ boothId: await F.acceptFairInvite(tx, orgId, req.tokenHash) }));
    },
    async fairInvitePreview(req, ctx) {
      const p = await F.fairInvitePreview(sql, req.tokenHash);
      return create(M.FairInvitePreviewResponseSchema, { json: p ? await doc(deps, ctx, p) : "null" });
    },
    async saveBooth(req, ctx) {
      const boothId = id(req.boothId);
      if (!(await F.boothMember(sql, userOf(ctx)?.id ?? null, aalOf(ctx), boothId))) throw refused("booth_not_found");
      return write(deps, ctx, M.SaveBoothRequestSchema, M.SaveBoothResponseSchema, req, async (tx) => (await F.saveBooth(tx, boothId, req.roles, req.about), {}));
    },
    async addBoothSlots(req, ctx) {
      const boothId = id(req.boothId);
      if (!(await F.boothMember(sql, userOf(ctx)?.id ?? null, aalOf(ctx), boothId))) throw refused("booth_not_found");
      return write(deps, ctx, M.AddBoothSlotsRequestSchema, M.AddBoothSlotsResponseSchema, req, async (tx) => ({ added: await F.addSlots(tx, boothId, req.startsAt, req.count, req.minutes) }));
    },
    async leaveFairBooth(req, ctx) {
      const user = me(ctx);
      const boothId = id(req.boothId);
      return write(deps, ctx, M.LeaveFairBoothRequestSchema, M.LeaveFairBoothResponseSchema, req, async (tx) => (await F.leaveBooth(tx, user, boothId), {}));
    },
    async myFairBooths(_req, ctx) {
      const orgId = await org(deps, ctx, ["admin", "recruiter"], false);
      return create(M.MyFairBoothsResponseSchema, { json: await doc(deps, ctx, await F.myBooths(sql, orgId)) });
    },
    async joinFairQueue(req, ctx) {
      const user = me(ctx);
      unrestricted(ctx);
      const boothId = id(req.boothId);
      return write(deps, ctx, M.JoinFairQueueRequestSchema, M.JoinFairQueueResponseSchema, req, async (tx) => ({ position: await F.joinQueue(tx, user, boothId) }));
    },
    async boothQueue(req, ctx) {
      const boothId = id(req.boothId);
      if (!(await F.boothMember(sql, userOf(ctx)?.id ?? null, aalOf(ctx), boothId))) throw refused("booth_not_found");
      const r = await write(deps, ctx, M.BoothQueueRequestSchema, M.BoothQueueResponseSchema, req, async (tx) => ({ json: JSON.stringify(await F.boothQueue(tx, boothId)) }), { storeReply: false });
      return create(M.BoothQueueResponseSchema, { json: await doc(deps, ctx, JSON.parse(r.json)) });
    },
    async fairCallNext(req, ctx) {
      const user = me(ctx);
      const boothId = id(req.boothId);
      if (!(await F.boothMember(sql, user, aalOf(ctx), boothId))) throw refused("booth_not_found");
      return write(deps, ctx, M.FairCallNextRequestSchema, M.FairCallNextResponseSchema, req, async (tx) => {
        const n = await F.nextInQueue(tx, boothId);
        const threadId = await deps.ports.openContactThread({ studentId: n.studentId, recruiterId: user, orgId: n.orgId, openingMessage: "", openingSentAt: "" }, onward(ctx));
        await F.called(tx, n, threadId);
        return { threadId };
      });
    },
    async answerFairCall(req, ctx) {
      const user = me(ctx);
      const queueId = id(req.queueId);
      return write(deps, ctx, M.AnswerFairCallRequestSchema, M.AnswerFairCallResponseSchema, req, async (tx) => ({ threadId: await F.answerCall(tx, user, queueId) }));
    },
    async fairMark(req, ctx) {
      const user = me(ctx);
      if (aalOf(ctx) !== "aal2") throw refused("not_found");
      const target = id(req.id);
      return write(deps, ctx, M.FairMarkRequestSchema, M.FairMarkResponseSchema, req, async (tx) => (await F.mark(tx, user, req.kind, target), {}));
    },
    async bookFairSlot(req, ctx) {
      const user = me(ctx);
      unrestricted(ctx);
      const slotId = id(req.slotId);
      return write(deps, ctx, M.BookFairSlotRequestSchema, M.BookFairSlotResponseSchema, req, async (tx) => (await F.bookSlot(tx, user, slotId), {}));
    },
    async fairView(req, ctx) {
      const user = me(ctx);
      const staffAt = await seatsAt(deps, ctx, ["owner", "admin", "career"]);
      return create(M.FairViewResponseSchema, { json: await doc(deps, ctx, await F.fairView(sql, user, id(req.fairId), staffAt)) });
    },
    async uniFair(req, ctx) {
      const seat = await uni(deps, ctx, ["owner", "admin", "career"]);
      const { doc: d, attendees } = await F.uniFair(sql, seat, id(req.fairId));
      const cards = await deps.ports.cards(attendees, onward(ctx)).catch(() => new Map());
      const tally = new Map<string, number>();
      for (const a of attendees) {
        const dep = (cards.get(a) as { department?: string } | undefined)?.department || "Not set";
        tally.set(dep, (tally.get(dep) ?? 0) + 1);
      }
      (d["report"] as Record<string, unknown>)["by_department"] = F.suppressGroups([...tally].map(([label, count]) => ({ label, count })));
      return create(M.UniFairResponseSchema, { json: JSON.stringify(d) });
    },
    async uniFairs(_req, ctx) {
      const seat = await uni(deps, ctx, ["owner", "admin", "career"]);
      return create(M.UniFairsResponseSchema, { json: JSON.stringify(await F.uniFairs(sql, seat)) });
    },
    async saveHackathon(req, ctx) {
      const seat = await uni(deps, ctx, ["owner", "admin", "career"]);
      const cid = optId(req.competitionId);
      const p = obj<F.HackathonInput>(req.json);
      return write(deps, ctx, M.SaveHackathonRequestSchema, M.SaveHackathonResponseSchema, req, async (tx) => ({ competitionId: await F.saveHackathon(tx, seat, cid, p) }));
    },
    async uniHackathons(_req, ctx) {
      const seat = await uni(deps, ctx, ["owner", "admin", "career"]);
      return create(M.UniHackathonsResponseSchema, { json: await doc(deps, ctx, await F.uniHackathons(sql, seat)) });
    },
    async finishHackathon(req, ctx) {
      const seat = await uni(deps, ctx, ["owner", "admin", "career"]);
      const cid = id(req.competitionId);
      return write(deps, ctx, M.FinishHackathonRequestSchema, M.FinishHackathonResponseSchema, req, async (tx) => (await F.finishHackathon(tx, seat, cid), {}));
    },
    async judgeScoreTeam(req, ctx) {
      const user = me(ctx);
      const teamId = id(req.teamId);
      const scores = obj(req.scoresJson);
      return write(deps, ctx, M.JudgeScoreTeamRequestSchema, M.JudgeScoreTeamResponseSchema, req, async (tx) => (await F.judgeScore(tx, user, teamId, scores, req.feedback), {}));
    },
    async myJudging(_req, ctx) {
      return create(M.MyJudgingResponseSchema, { json: JSON.stringify(await F.myJudging(sql, me(ctx))) });
    },
    async judgeHackathon(req, ctx) {
      return create(M.JudgeHackathonResponseSchema, { json: JSON.stringify(await F.judgeHackathon(sql, me(ctx), id(req.competitionId))) });
    },

    // ---- Student records and the dashboard ----
    async universityStudentRecord(req, ctx) {
      const seat = await uni(deps, ctx, ["owner", "admin", "coordinator"]);
      const studentId = id(req.studentId);
      await R.recordStudent(sql, seat, studentId);
      const call = onward(ctx);
      const [work, tiers, cv, viewer] = await Promise.all([
        deps.ports.cvFacts(studentId, call).catch(() => ({})),
        deps.ports.tiers([studentId], call).catch(() => new Map()),
        deps.ports.recruiterCv({ userId: studentId, code: "" }, call).catch(() => null),
        deps.ports.cards([seat.user_id], call).catch(() => new Map()),
      ]);
      const record = cv?.record as Record<string, unknown> | null | undefined;
      const r = await write(
        deps,
        ctx,
        M.UniversityStudentRecordRequestSchema,
        M.UniversityStudentRecordResponseSchema,
        req,
        async (tx) => ({
          json: JSON.stringify(
            await R.studentRecord(tx, {
              seat,
              studentId,
              viewerName: (viewer.get(seat.user_id) as { name?: string } | undefined)?.name ?? "",
              facts: { work: work as Record<string, unknown>, tier: tiers.get(studentId) ?? null, cv: record ? { code: record["code"], version: record["version"] ?? null, issued_at: record["issued_at"] } : null },
            }),
          ),
        }),
        { storeReply: false },
      );
      return create(M.UniversityStudentRecordResponseSchema, { json: await doc(deps, ctx, JSON.parse(r.json)) });
    },
    async myRecordViewers(_req, ctx) {
      return create(M.MyRecordViewersResponseSchema, { json: JSON.stringify(await R.myRecordViewers(sql, me(ctx))) });
    },
    async uniStudents(req, ctx) {
      const seat = await uni(deps, ctx, ["owner", "admin", "coordinator"]);
      const q = opt(req.query.trim());
      let matching: string[] | null = null;
      if (q) {
        const all = await R.activeStudents(sql, seat.university_id);
        matching = await deps.ports.filterByName(all.map((s) => s.id), q.replace(/[%_]/g, ""), onward(ctx));
      }
      const rows = await R.students(sql, seat, { department: optId(req.departmentId), batch: req.batch || null, offset: req.offset, matching });
      const filled = (await import("../store/fill")).fillDoc(rows, deps.ports, onward(ctx), sql);
      const sorted = (await filled).sort((a, b) => String(a["name"] ?? "").localeCompare(String(b["name"] ?? "")));
      const start = Math.max(req.offset, 0);
      return create(M.UniStudentsResponseSchema, { json: JSON.stringify({ items: sorted.slice(start, start + 50) }) });
    },
    async uniDashboard(req, ctx) {
      const seat = await uni(deps, ctx, ["owner", "admin", "career", "coordinator", "comms"]);
      return create(M.UniDashboardResponseSchema, { json: JSON.stringify(await R.dashboard(sql, seat, req.area)) });
    },
    async uniHome(_req, ctx) {
      const seat = await uni(deps, ctx, ["owner", "admin", "career", "coordinator", "comms"]);
      const f = (await deps.ports.universityFacts([seat.university_id], onward(ctx)).catch(() => new Map())).get(seat.university_id) as { departments: unknown[] } | undefined;
      return create(M.UniHomeResponseSchema, { json: JSON.stringify(await R.home(sql, seat, (f?.departments.length ?? 0) > 0)) });
    },
  };
}

export { isRoleOf, member };
