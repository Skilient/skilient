import { create } from "@bufbuild/protobuf";
import type { HandlerContext, ServiceImpl } from "@connectrpc/connect";
import * as T from "@skilient/contracts/trust/v1/trust_pb";
import { z } from "zod";
import { isStaff, type Role } from "../authorize";
import { TARGET_OWNER, type Subject } from "../ports";
import { refused } from "../refusals";
import * as A from "../store/appeals";
import { recordEmail, recordSignal, recordVitals } from "../store/alerts";
import { auditExport, auditFilters, auditSearch, type AuditFilter } from "../store/audit";
import * as C from "../store/cases";
import * as CF from "../store/config";
import { audit, excerptOf, type Doc } from "../store/db";
import * as F from "../store/feedback";
import { fillDoc } from "../store/fill";
import { inbox } from "../store/inbox";
import { opsMetrics } from "../store/metrics";
import * as S from "../store/sanctions";
import { startView, viewPage, viewReasons } from "../store/view-as";
import { doc, id, me, onward, opt, optId, optTime, parse, staff, userOf, write, type ApiDeps } from "./util";

const REASONS = ["spam", "harassment", "inappropriate", "misinformation", "impersonation", "other"] as const;
/** Decisions a user may appeal (or the asked ones): trust's own, work's and credentials', one call per owner. */
async function subjects(deps: ApiDeps, ctx: HandlerContext, userId: string | null, ids: { type: string; id: string }[]): Promise<Subject[]> {
  const call = onward(ctx);
  const of = (owner: "work" | "credentials") => ids.filter((x) => A.OWNER_OF[x.type] === owner);
  const ask = (owner: "work" | "credentials") =>
    ids.length === 0 || of(owner).length > 0 ? deps.ports.appealSubjects(owner, { userId: userId ?? "", subjects: of(owner) }, call).catch(() => []) : Promise.resolve([]);
  const own =
    ids.length === 0 || ids.some((x) => A.OWNER_OF[x.type] === null)
      ? (userId ? deps.ports.adminOf(userId, call).catch(() => new Map<string, string>()) : Promise.resolve(new Map<string, string>())).then((orgs) =>
          A.ownSubjects(deps.sql, { userId, ids: ids.filter((x) => A.OWNER_OF[x.type] === null), orgs }),
        )
      : Promise.resolve([]);
  const [a, b, c] = await Promise.all([own, ask("work"), ask("credentials")]);
  return [...a, ...b, ...c];
}

export function createApi(deps: ApiDeps): ServiceImpl<typeof T.TrustService> {
  const { sql } = deps;
  return {
    // ---- Reports and cases ----
    async submitReport(req, ctx) {
      const user = me(ctx);
      if (!(req.targetType in TARGET_OWNER) || !(REASONS as readonly string[]).includes(req.reason)) throw refused("choose_reason");
      const target = id(req.targetId);
      if (Array.from(req.detail).length > 500) throw refused("detail_too_long");
      const messageIds = req.messageIds.map(id);
      const call = onward(ctx);
      const owner = TARGET_OWNER[req.targetType]!;
      const r = await deps.ports.reportTargets(owner, user, [{ type: req.targetType, id: target }], req.targetType === "message" ? messageIds.slice(0, 10) : [], call);
      const fact = r.facts.find((f) => f.id === target && f.type === req.targetType);
      if (!fact?.reportable) throw refused("not_reportable");
      const snapshot = await fillDoc(fact.snapshot, deps.ports, call);
      return write(deps, ctx, T.SubmitReportRequestSchema, T.SubmitReportResponseSchema, req, async (tx) => ({
        caseId: await C.submitReport(tx, { me: user, type: req.targetType, targetId: target, reason: req.reason, detail: req.detail, messageIds, ownerId: fact.ownerId, snapshot, context: r.messages }),
      }));
    },
    /**
     * OpenUniversityCase (market, W11): a university hid a post or comment in its feed; moderators decide (a soft
     * signal, no report row), as `open_case(..., false, true)` did. case.resolved tells market to restore or remove.
     */
    async openUniversityCase(req, ctx) {
      const r = parse(
        z.object({ targetType: z.enum(["post", "comment"]), targetId: z.uuid(), ownerId: z.union([z.literal(""), z.uuid()]), snapshotJson: z.string().max(20_000), universityId: z.uuid(), reason: z.string().trim().min(3).max(500) }),
        req,
      );
      let snapshot: Doc;
      try {
        snapshot = JSON.parse(r.snapshotJson || "{}") as Doc;
      } catch {
        throw refused("invalid_input");
      }
      const filled = await fillDoc({ ...snapshot, university_reason: r.reason }, deps.ports, onward(ctx));
      return write(deps, ctx, T.OpenUniversityCaseRequestSchema, T.OpenUniversityCaseResponseSchema, req, async (tx) => ({
        caseId: await C.openCase(tx, { type: r.targetType, targetId: r.targetId, ownerId: r.ownerId || null, snapshot: filled, report: false, soft: true }),
      }));
    },
    async opsQueue(req, ctx) {
      const s = await staff(deps, ctx, "moderator");
      return create(T.OpsQueueResponseSchema, { json: await doc(deps, ctx, await C.opsQueue(sql, s.me, req.status === "resolved" ? "resolved" : "open")) });
    },
    async opsCase(req, ctx) {
      const s = await staff(deps, ctx, "moderator");
      return create(T.OpsCaseResponseSchema, { json: await doc(deps, ctx, await C.opsCase(sql, s.me, id(req.caseId))) });
    },
    async opsCaseOwner(req, ctx) {
      await staff(deps, ctx, "moderator");
      return create(T.OpsCaseOwnerResponseSchema, { ownerId: (await C.caseOwner(sql, id(req.caseId))) ?? "" });
    },
    async claimCase(req, ctx) {
      const s = await staff(deps, ctx, "moderator");
      const caseId = id(req.caseId);
      return write(deps, ctx, T.ClaimCaseRequestSchema, T.ClaimCaseResponseSchema, req, async (tx) => {
        await C.claimCase(tx, s.me, caseId, req.claim);
        return {};
      });
    },
    async resolveCase(req, ctx) {
      const s = await staff(deps, ctx, "moderator");
      const caseId = id(req.caseId);
      return write(deps, ctx, T.ResolveCaseRequestSchema, T.ResolveCaseResponseSchema, req, async (tx) => {
        await C.resolveCase(tx, s.me, caseId, req.action, req.reason, req.severity);
        return {};
      });
    },
    async myModerationNotice(req, ctx) {
      const n = await C.myModerationNotice(sql, me(ctx), id(req.caseId));
      if (!n) return create(T.MyModerationNoticeResponseSchema, { found: false });
      const t = (k: string) => (typeof n[k] === "string" ? (n[k] as string) : "");
      return create(T.MyModerationNoticeResponseSchema, { found: true, targetType: t("target_type"), excerpt: t("excerpt"), status: t("status"), reason: t("reason"), action: t("action") });
    },

    // ---- Sanctions ----
    async sanctionUser(req, ctx) {
      const s = await staff(deps, ctx, "moderator");
      const userId = id(req.userId);
      const until = optTime(req.until);
      const caseId = optId(req.caseId);
      const call = onward(ctx);
      const exists = userId === s.me || (await deps.ports.cards([userId], call)).has(userId);
      return write(deps, ctx, T.SanctionUserRequestSchema, T.SanctionUserResponseSchema, req, async (tx) => {
        const now = (await tx<{ now: Date }[]>`select now()`)[0]!.now;
        const row = await S.sanctionUser(tx, { me: s.me, roles: s.roles, userId, kind: req.kind, until: until ? new Date(until) : null, reason: req.reason, caseId, exists, now });
        // Identity's half (sessions, token version, the ban) with this staff token; a refusal there rolls this back.
        await deps.ports.sanctionIdentity({ userId, kind: row.kind, until: row.until ? new Date(row.until).toISOString() : "", reason: row.reason, sanctionId: row.id }, call);
        return { sanctionId: row.id };
      });
    },
    async sanctionOrg(req, ctx) {
      const s = await staff(deps, ctx, "accounts");
      const orgId = id(req.orgId);
      const until = optTime(req.until);
      return write(deps, ctx, T.SanctionOrgRequestSchema, T.SanctionOrgResponseSchema, req, async (tx) => ({
        sanctionId: (await S.sanctionOrg(tx, { me: s.me, orgId, kind: req.kind, until: until ? new Date(until) : null, perDay: req.perDay || null, reason: req.reason })).id,
      }));
    },
    async liftSanction(req, ctx) {
      const s = await staff(deps, ctx, null);
      const sanctionId = id(req.sanctionId);
      return write(deps, ctx, T.LiftSanctionRequestSchema, T.LiftSanctionResponseSchema, req, async (tx) => {
        const row = await S.liftSanction(tx, { me: s.me, roles: s.roles, id: sanctionId, reason: req.reason });
        if (row.user_id) await deps.ports.liftIdentity({ userId: row.user_id, sanctionId: row.id, reason: req.reason.trim() }, onward(ctx));
        return {};
      });
    },
    async opsSanctions(req, ctx) {
      const s = await staff(deps, ctx, null);
      const users = isStaff(userOf(ctx), s.roles, "moderator");
      const orgs = isStaff(userOf(ctx), s.roles, "accounts");
      if (!users && !orgs) throw refused("sanctions_role");
      return create(T.OpsSanctionsResponseSchema, { json: await doc(deps, ctx, await S.opsSanctions(sql, s.me, req.active, users, orgs)) });
    },
    async opsFindAccount(req, ctx) {
      await staff(deps, ctx, "moderator");
      const found = await findAccount(deps, ctx, req.query);
      if (!found) return create(T.OpsFindAccountResponseSchema, { json: "null" });
      const call = onward(ctx);
      const [cards, emails, active] = await Promise.all([deps.ports.cards([found], call), deps.ports.emails([found], call).catch(() => new Map<string, string>()), S.activeRestriction(sql, found)]);
      const c = cards.get(found);
      return create(T.OpsFindAccountResponseSchema, {
        json: JSON.stringify({ user_id: found, name: c?.name ?? null, username: c?.username ?? null, email: emails.get(found) ?? null, active: S.sanctionJson(active) }),
      });
    },
    async myRestriction(_req, ctx) {
      return create(T.MyRestrictionResponseSchema, { json: JSON.stringify(await S.myRestriction(sql, me(ctx))) });
    },

    // ---- Appeals ----
    async myAppealable(_req, ctx) {
      const user = me(ctx);
      return create(T.MyAppealableResponseSchema, { json: JSON.stringify(await A.appealable(sql, await subjects(deps, ctx, user, []), new Date())) });
    },
    async myAppeals(_req, ctx) {
      return create(T.MyAppealsResponseSchema, { json: JSON.stringify(await A.myAppeals(sql, me(ctx))) });
    },
    async submitAppeal(req, ctx) {
      const user = me(ctx);
      if (!(A.DECISION_TYPES as readonly string[]).includes(req.decisionType)) throw refused("bad_decision_type");
      const decisionId = id(req.decisionId);
      const [subject] = await subjects(deps, ctx, user, [{ type: req.decisionType, id: decisionId }]);
      return write(deps, ctx, T.SubmitAppealRequestSchema, T.SubmitAppealResponseSchema, req, async (tx) => ({
        appealId: await A.fileAppeal(tx, { subject: subject ?? null, body: req.body, appellant: user, filedBy: null, now: new Date() }),
      }));
    },
    async opsFileAppeal(req, ctx) {
      const s = await staff(deps, ctx, null);
      if (Array.from(req.reason.trim()).length < 3) throw refused("give_reason");
      if (!(A.DECISION_TYPES as readonly string[]).includes(req.decisionType)) throw refused("bad_decision_type");
      const decisionId = id(req.decisionId);
      const [subject] = await subjects(deps, ctx, null, [{ type: req.decisionType, id: decisionId }]);
      if (!subject || !subject.ownerId) throw refused("not_appealable");
      return write(deps, ctx, T.OpsFileAppealRequestSchema, T.OpsFileAppealResponseSchema, req, async (tx) => {
        const appealId = await A.fileAppeal(tx, { subject, body: req.body, appellant: subject.ownerId, filedBy: s.me, now: new Date() });
        await audit(tx, {
          staffId: s.me,
          action: "appeal.file_for_user",
          targetType: "appeal",
          targetId: appealId,
          reason: req.reason.trim(),
          before: null,
          after: { decision_type: req.decisionType, decision_id: decisionId, appellant_id: subject.ownerId },
        });
        return { appealId };
      });
    },
    async opsAppeals(req, ctx) {
      const s = await staff(deps, ctx, null);
      // Identity's staff list is for super admins and web only: without it, nothing is marked stuck (trust-status Q9).
      const list = null;
      return create(T.OpsAppealsResponseSchema, { json: await doc(deps, ctx, await A.opsAppeals(sql, s.me, s.roles, req.open, list)) });
    },
    async opsAppealCase(req, ctx) {
      const s = await staff(deps, ctx, null);
      return create(T.OpsAppealCaseResponseSchema, { json: await doc(deps, ctx, await A.opsAppealCase(sql, s.me, s.roles, id(req.appealId))) });
    },
    async claimAppeal(req, ctx) {
      const s = await staff(deps, ctx, null);
      const appealId = id(req.appealId);
      return write(deps, ctx, T.ClaimAppealRequestSchema, T.ClaimAppealResponseSchema, req, async (tx) => {
        await A.claimAppeal(tx, s.me, s.roles, appealId, req.claim);
        return {};
      });
    },
    async decideAppeal(req, ctx) {
      const s = await staff(deps, ctx, null);
      const appealId = id(req.appealId);
      return write(deps, ctx, T.DecideAppealRequestSchema, T.DecideAppealResponseSchema, req, async (tx) => {
        const lifted = await A.decideAppeal(tx, s.me, s.roles, appealId, req.outcome, req.reason);
        // Identity lifts its half of each user suspension or ban lifted here (no call in a loop: at most a case's few).
        const restricting = lifted.filter((x) => x.user_id);
        await Promise.all(restricting.map((x) => deps.ports.liftIdentity({ userId: x.user_id!, sanctionId: x.id, reason: x.lift_reason ?? "Appeal overturned" }, onward(ctx))));
        return {};
      });
    },

    // ---- Audit and inbox ----
    async opsAuditSearch(req, ctx) {
      await staff(deps, ctx, null);
      return create(T.OpsAuditSearchResponseSchema, { json: await doc(deps, ctx, await auditSearch(sql, filterOf(req), req.limit)) });
    },
    async opsAuditFilters(_req, ctx) {
      await staff(deps, ctx, null);
      const f = await fillDoc(await auditFilters(sql), deps.ports, onward(ctx));
      const staffList = ((f["staff"] as { id: string; name: string | null }[]) ?? [])
        .map((x) => ({ id: x.id, name: x.name ?? "Former staff" }))
        .sort((a, b) => a.name.localeCompare(b.name));
      return create(T.OpsAuditFiltersResponseSchema, { json: JSON.stringify({ ...f, staff: staffList }) });
    },
    async opsAuditExport(req, ctx) {
      const s = await staff(deps, ctx, "super_admin");
      const f = filterOf({ ...req, targetId: "", before: "" });
      return write(deps, ctx, T.OpsAuditExportRequestSchema, T.OpsAuditExportResponseSchema, req, async (tx) => ({ json: await doc(deps, ctx, await auditExport(tx, s.me, req.reason, f)) }), {
        storeReply: false,
      });
    },
    async opsInbox(req, ctx) {
      const s = await staff(deps, ctx, null);
      const u = userOf(ctx);
      const mod = isStaff(u, s.roles, "moderator");
      const reviewer = isStaff(u, s.roles, "trust_reviewer");
      const deciders = (["moderator", "trust_reviewer", "accounts", "super_admin"] as Role[]).filter((r) => isStaff(u, s.roles, r));
      const others = await deps.ports.queues({ trustReviewer: reviewer, accounts: isStaff(u, s.roles, "accounts") }, onward(ctx)).catch(() => []);
      return create(T.OpsInboxResponseSchema, { json: await doc(deps, ctx, await inbox(sql, { me: s.me, moderator: mod, deciders, others, queue: req.queue })) });
    },

    // ---- Users and view-as ----
    async opsUserSearch(req, ctx) {
      await staff(deps, ctx, null);
      const q = req.query.trim().toLowerCase();
      if (Array.from(q).length < 2) return create(T.OpsUserSearchResponseSchema, { json: "[]" });
      const call = onward(ctx);
      const [direct, byName] = await Promise.all([
        findAccount(deps, ctx, q),
        !q.includes("@") && !Uuid.safeParse(q).success ? deps.ports.studentsByName(q.replace(/^@/, ""), 25, call).catch(() => []) : Promise.resolve([]),
      ]);
      const ids = [...new Set([...(direct ? [direct] : []), ...byName])].slice(0, 25);
      if (ids.length === 0) return create(T.OpsUserSearchResponseSchema, { json: "[]" });
      const [cards, emails, restrictions] = await Promise.all([
        deps.ports.cards(ids, call),
        deps.ports.emails(ids, call).catch(() => new Map<string, string>()),
        sql<{ user_id: string; kind: string }[]>`
          select distinct on (user_id) user_id::text, kind
            from trust.sanctions
           where user_id = any(${ids}::uuid[]) and kind in ('suspend', 'ban') and lifted_at is null and (until is null or until > now())
           order by user_id, kind = 'ban' desc, until desc nulls first`,
      ]);
      const activeBy = new Map(restrictions.map((r) => [r.user_id, r.kind]));
      return create(T.OpsUserSearchResponseSchema, {
        json: JSON.stringify(
          ids.map((uid) => {
            const c = cards.get(uid);
            return {
              user_id: uid,
              name: c?.name ?? null,
              username: c?.username ?? null,
              email: emails.get(uid) ?? null,
              role: c?.role ?? null,
              university: c?.universityName || null,
              status: c?.status ?? null,
              restriction: activeBy.get(uid) ?? null,
            };
          }),
        ),
      });
    },
    async opsUserRecord(req, ctx) {
      await staff(deps, ctx, null);
      const user = id(req.userId);
      const [r] = await sql<{ v: Doc }[]>`
        select jsonb_build_object(
          'user_id', ${user}::uuid, 'name', '$name:' || ${user}, 'username', '$username:' || ${user},
          'sanctions', coalesce((select jsonb_agg(jsonb_build_object('id', s.id, 'kind', s.kind, 'until', s.until, 'reason', s.reason, 'created_at', s.created_at,
                                                  'lifted_at', s.lifted_at, 'staff_name', case when s.staff_id is not null then '$name:' || s.staff_id end) order by s.created_at desc)
                                   from trust.sanctions s where s.user_id = ${user}), '[]'::jsonb),
          'cases', coalesce((select jsonb_agg(jsonb_build_object('id', c.id, 'target_type', c.target_type, 'status', c.status, 'reports', c.reports, 'opened_at', c.opened_at) order by c.opened_at desc)
                               from trust.report_cases c where c.owner_id = ${user}), '[]'::jsonb),
          'reports_made', (select count(*) from trust.reports r where r.reporter_id = ${user}),
          'appeals', coalesce((select jsonb_agg(jsonb_build_object('id', a.id, 'type', a.decision_type, 'status', a.status, 'created_at', a.created_at) order by a.created_at desc)
                                 from trust.appeals a where a.appellant_id = ${user}), '[]'::jsonb),
          'views', coalesce((select jsonb_agg(jsonb_build_object('id', v.id, 'staff_name', '$name:' || v.staff_id, 'reason', v.reason, 'started_at', v.started_at, 'pages', v.pages) order by v.started_at desc)
                               from trust.view_sessions v where v.user_id = ${user}), '[]'::jsonb),
          'restriction', (select jsonb_build_object('id', s.id, 'kind', s.kind, 'until', s.until)
                            from trust.sanctions s where s.user_id = ${user} and s.kind in ('suspend', 'ban') and s.lifted_at is null and (s.until is null or s.until > now())
                           order by s.kind = 'ban' desc, s.until desc nulls first limit 1)) as v`;
      return create(T.OpsUserRecordResponseSchema, { json: await doc(deps, ctx, r!.v) });
    },
    async opsViewAsStart(req, ctx) {
      const s = await staff(deps, ctx, null);
      const user = id(req.userId);
      const exists = user === s.me || (await deps.ports.cards([user], onward(ctx))).has(user);
      return write(deps, ctx, T.OpsViewAsStartRequestSchema, T.OpsViewAsStartResponseSchema, req, async (tx) => {
        const v = await startView(tx, { me: s.me, userId: user, reason: req.reason, exists });
        return { sessionId: v.id, expiresAt: v.expiresAt.toISOString() };
      });
    },
    async opsViewAsPage(req, ctx) {
      const s = await staff(deps, ctx, null);
      const user = id(req.userId);
      return write(
        deps,
        ctx,
        T.OpsViewAsPageRequestSchema,
        T.OpsViewAsPageResponseSchema,
        req,
        async (tx) => {
          const v = await viewPage(tx, { me: s.me, userId: user, page: req.page });
          return { sessionId: v.id, page: req.page, expiresAt: v.expiresAt.toISOString() };
        },
        { storeReply: false },
      );
    },

    // ---- Config ----
    async opsConfigKeys(_req, ctx) {
      await staff(deps, ctx, null);
      return create(T.OpsConfigKeysResponseSchema, { json: await doc(deps, ctx, await CF.opsConfigKeys(sql)) });
    },
    async opsConfigHistory(req, ctx) {
      await staff(deps, ctx, null);
      return create(T.OpsConfigHistoryResponseSchema, { json: await doc(deps, ctx, await CF.opsConfigHistory(sql, req.key)) });
    },
    async opsSetConfig(req, ctx) {
      const s = await staff(deps, ctx, "super_admin");
      let value: unknown;
      try {
        value = JSON.parse(req.valueJson) as unknown;
      } catch {
        throw refused("bad_shape");
      }
      return write(deps, ctx, T.OpsSetConfigRequestSchema, T.OpsSetConfigResponseSchema, req, async (tx) => ({
        version: await CF.setConfig(tx, { me: s.me, key: req.key, value, reason: req.reason, expected: req.expectedVersion }),
      }));
    },
    async configValues(req) {
      const keys = parse(z.array(z.string().regex(/^[a-z][a-z0-9_.]{1,80}$/)).max(50), req.keys);
      const rows = await CF.configValues(sql, keys);
      return create(T.ConfigValuesResponseSchema, { values: rows.map((r) => ({ key: r.key, version: r.version, valueJson: JSON.stringify(r.value) })) });
    },

    // ---- Feedback ----
    async submitFeedback(req, ctx) {
      const user = me(ctx);
      if (!(F.FEEDBACK_TYPES as readonly string[]).includes(req.type)) throw refused("invalid_input");
      const shot = opt(req.screenshotPath);
      let screenshotOk = false;
      if (shot) {
        // The caller's own folder and a file media has stored for them.
        const mine = shot.startsWith(`${user}/`);
        const f = mine ? await deps.ports.checkFeedbackFile(shot, onward(ctx)).catch(() => ({ stored: false, ownerId: "" })) : { stored: false, ownerId: "" };
        screenshotOk = mine && f.stored && f.ownerId === user;
      }
      return write(deps, ctx, T.SubmitFeedbackRequestSchema, T.SubmitFeedbackResponseSchema, req, async (tx) => ({
        feedbackId: await F.submitFeedback(tx, { me: user, type: req.type, body: req.body, screenshot: shot, screenshotOk, page: req.page, device: req.device, version: req.appVersion }),
      }));
    },
    async myFeedback(_req, ctx) {
      return create(T.MyFeedbackResponseSchema, { json: JSON.stringify(await F.myFeedback(sql, me(ctx))) });
    },
    async feedbackQueue(req, ctx) {
      const s = await staff(deps, ctx, null);
      return create(T.FeedbackQueueResponseSchema, { json: await doc(deps, ctx, await F.feedbackQueue(sql, s.me, req.open)) });
    },
    async feedbackCase(req, ctx) {
      const s = await staff(deps, ctx, null);
      const rows = await F.feedbackCase(sql, s.me, id(req.feedbackId));
      const shot = rows[0]?.["screenshot_path"];
      const link = typeof shot === "string" ? await deps.ports.feedbackLink(shot, onward(ctx)).catch(() => null) : null;
      const filled = await fillDoc(rows, deps.ports, onward(ctx));
      return create(T.FeedbackCaseResponseSchema, { json: JSON.stringify(filled.map((r) => (link ? { ...r, screenshot_url: link } : r))) });
    },
    async claimFeedback(req, ctx) {
      const s = await staff(deps, ctx, null);
      const fid = id(req.feedbackId);
      return write(deps, ctx, T.ClaimFeedbackRequestSchema, T.ClaimFeedbackResponseSchema, req, async (tx) => {
        await F.claimFeedback(tx, s.me, fid, req.claim);
        return {};
      });
    },
    async respondFeedback(req, ctx) {
      const s = await staff(deps, ctx, null);
      const fid = id(req.feedbackId);
      if (!(F.FEEDBACK_STATUSES as readonly string[]).includes(req.status)) throw refused("invalid_input");
      return write(deps, ctx, T.RespondFeedbackRequestSchema, T.RespondFeedbackResponseSchema, req, async (tx) => {
        await F.respondFeedback(tx, s.me, fid, req.status, req.reply);
        return {};
      });
    },

    // ---- Metrics and signals ----
    async opsMetrics(_req, ctx) {
      await staff(deps, ctx, null);
      return create(T.OpsMetricsResponseSchema, { json: JSON.stringify(await opsMetrics(sql)) });
    },
    async recordServiceSignal(req, ctx) {
      return write(deps, ctx, T.RecordServiceSignalRequestSchema, T.RecordServiceSignalResponseSchema, req, async (tx) => {
        await recordSignal(tx, req.kind, req.value === 0 ? 1 : req.value);
        return {};
      });
    },
    async recordWebVitals(req, ctx) {
      let metrics: unknown;
      try {
        metrics = JSON.parse(req.metricsJson) as unknown;
      } catch {
        throw refused("bad_vitals");
      }
      return write(deps, ctx, T.RecordWebVitalsRequestSchema, T.RecordWebVitalsResponseSchema, req, async (tx) => {
        await recordVitals(tx, req.route, metrics);
        return {};
      });
    },
    async recordEmailSignal(req, ctx) {
      return write(deps, ctx, T.RecordEmailSignalRequestSchema, T.RecordEmailSignalResponseSchema, req, async (tx) => {
        await recordEmail(tx, req.eventKey, req.kind);
        return {};
      });
    },

    // ---- For notify ----
    async noticeFacts(req) {
      const caseIds = parse(z.array(z.uuid()).max(200), req.caseIds);
      const viewIds = parse(z.array(z.uuid()).max(200), req.viewSessionIds);
      const [cases, views] = await Promise.all([C.caseFacts(sql, caseIds), viewReasons(sql, viewIds)]);
      return create(T.NoticeFactsResponseSchema, {
        cases: cases.map((c) => ({ caseId: c.case_id, targetType: c.target_type, excerpt: excerptOf(c.snapshot, 120) })),
        views: views.map((v) => ({ sessionId: v.id, reason: v.reason })),
      });
    },
  };
}

function filterOf(r: { staffId: string; action: string; targetType: string; targetId: string; from: string; to: string; before: string }): AuditFilter {
  return {
    staff: optId(r.staffId),
    action: opt(r.action),
    targetType: opt(r.targetType),
    targetId: opt(r.targetId),
    from: optTime(r.from),
    to: optTime(r.to),
    before: optTime(r.before),
  };
}

/** `ops_find_account`'s lookup: an address (identity), an @username or a username (people), or an account id. */
async function findAccount(deps: ApiDeps, ctx: HandlerContext, query: string): Promise<string | null> {
  const q = query.trim().toLowerCase();
  if (q === "") return null;
  const call = onward(ctx);
  if (q.includes("@") && !q.startsWith("@")) return (await deps.ports.accountsByEmail([q], call)).get(q) ?? null;
  if (Uuid.safeParse(q).success) return (await deps.ports.cards([q], call)).has(q) ? q : null;
  const name = q.replace(/^@/, "");
  return (await deps.ports.usernames([name], call)).get(name) ?? null;
}
const Uuid = z.uuid();
