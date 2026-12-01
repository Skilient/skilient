import { create } from "@bufbuild/protobuf";
import type { HandlerContext, ServiceImpl } from "@connectrpc/connect";
import * as M from "@skilient/contracts/market/v1/market_pb";
import { z } from "zod";
import { refused } from "../refusals";
import { member } from "../store/db";
import * as E from "../store/ecosphere";
import { emailDomain } from "../store/orgs";
import * as U from "../store/uni";
import { aalOf, doc, id, json, me, obj, onward, opt, optId, parse, staff, uni, unrestricted, userOf, write, type ApiDeps } from "./util";

type Impl = Partial<ServiceImpl<typeof M.MarketService>>;
const UNI_ROLE = z.enum(["owner", "admin", "career", "coordinator", "comms"]);

async function emailOf(deps: ApiDeps, ctx: HandlerContext, userId: string): Promise<string> {
  return (await deps.ports.accounts([userId], onward(ctx))).get(userId)?.email.toLowerCase() ?? "";
}

/** Whether an address's domain admits staff or faculty at a university (`domain_admits_faculty`; people's domains). */
async function admitsFaculty(deps: ApiDeps, ctx: HandlerContext, email: string, universityId: string): Promise<boolean> {
  const domain = emailDomain(email);
  if (!domain) return false;
  const f = (await deps.ports.universityFacts([universityId], onward(ctx))).get(universityId);
  return Boolean(f?.domains.some((d) => d.domain === domain && (d.kind === "faculty" || d.kind === "both")));
}

/** The university portal's core and its ecosphere. */
export function uniApi(deps: ApiDeps): Impl {
  const { sql } = deps;
  const facts = async (ctx: HandlerContext, universityId: string) => (await deps.ports.universityFacts([universityId], onward(ctx))).get(universityId);
  return {
    // ---- Seats, claims, invites ----
    async myUni(_req, ctx) {
      const u = await U.myUni(sql, userOf(ctx)?.id ?? null, aalOf(ctx));
      return create(M.MyUniResponseSchema, { json: u ? await doc(deps, ctx, u, [u["university_id"] as string]) : "null" });
    },
    async submitUniClaim(req, ctx) {
      const user = me(ctx);
      unrestricted(ctx);
      const m = await member(sql, user);
      const email = await emailOf(deps, ctx, user);
      const official = m?.university_id ? await admitsFaculty(deps, ctx, email, m.university_id) : false;
      const file = req.path ? (await deps.ports.checkFiles("university-claims", [req.path], onward(ctx))).get(req.path) : undefined;
      return write(deps, ctx, M.SubmitUniClaimRequestSchema, M.SubmitUniClaimResponseSchema, req, async (tx) => ({
        claimId: await U.submitClaim(tx, { me: user, aal: aalOf(ctx), title: req.title, note: req.note, path: req.path, officialDomain: official, file }),
      }));
    },
    async myUniClaim(_req, ctx) {
      return create(M.MyUniClaimResponseSchema, { json: await doc(deps, ctx, await U.myClaim(sql, me(ctx))) });
    },
    async inviteUniAdmin(req, ctx) {
      const seat = await uni(deps, ctx);
      unrestricted(ctx);
      const role = parse(UNI_ROLE, req.role);
      const departmentId = optId(req.departmentId);
      const email = req.email.trim().toLowerCase();
      const call = onward(ctx);
      const [f, invitee] = await Promise.all([facts(ctx, seat.university_id), email ? deps.ports.accountsByEmail([email], call) : Promise.resolve(new Map<string, string>())]);
      const domain = emailDomain(email);
      const official = Boolean(domain && f?.domains.some((d) => d.domain === domain && (d.kind === "faculty" || d.kind === "both")));
      return write(deps, ctx, M.InviteUniAdminRequestSchema, M.InviteUniAdminResponseSchema, req, async (tx) => ({
        inviteId: await U.inviteAdmin(tx, {
          seat,
          email: req.email,
          role,
          departmentId,
          tokenHash: req.tokenHash,
          officialDomain: official,
          departmentOk: !departmentId || Boolean(f?.departments.some((d) => d.id === departmentId)),
          inviteeId: invitee.get(email) ?? null,
        }),
      }));
    },
    async acceptUniInvite(req, ctx) {
      const user = me(ctx);
      const inviteId = id(req.inviteId);
      const email = await emailOf(deps, ctx, user);
      return write(deps, ctx, M.AcceptUniInviteRequestSchema, M.AcceptUniInviteResponseSchema, req, async (tx) => ({ universityId: await U.acceptInvite(tx, { me: user, aal: aalOf(ctx), email, id: inviteId }) }));
    },
    async uniInvitePreview(req, ctx) {
      const p = await U.invitePreview(sql, req.tokenHash);
      return create(M.UniInvitePreviewResponseSchema, { json: p ? await doc(deps, ctx, p) : "null" });
    },
    async myUniInvites(_req, ctx) {
      const user = me(ctx);
      const m = await member(sql, user);
      return create(M.MyUniInvitesResponseSchema, { json: await doc(deps, ctx, await U.myInvites(sql, user, await emailOf(deps, ctx, user)), m?.university_id ? [m.university_id] : []) });
    },
    async revokeUniInvite(req, ctx) {
      const seat = await uni(deps, ctx);
      const inviteId = id(req.inviteId);
      return write(deps, ctx, M.RevokeUniInviteRequestSchema, M.RevokeUniInviteResponseSchema, req, async (tx) => (await U.revokeInvite(tx, seat, inviteId), {}));
    },
    async removeUniAdmin(req, ctx) {
      const userId = id(req.userId);
      const seat = await uni(deps, ctx, userId === userOf(ctx)?.id ? ["admin", "career", "coordinator", "comms"] : ["owner", "admin"]);
      return write(deps, ctx, M.RemoveUniAdminRequestSchema, M.RemoveUniAdminResponseSchema, req, async (tx) => (await U.removeAdmin(tx, seat, userId), {}));
    },
    async setUniAdminRole(req, ctx) {
      const seat = await uni(deps, ctx);
      const userId = id(req.userId);
      const role = parse(UNI_ROLE, req.role);
      const departmentId = optId(req.departmentId);
      const f = departmentId ? await facts(ctx, seat.university_id) : undefined;
      return write(deps, ctx, M.SetUniAdminRoleRequestSchema, M.SetUniAdminRoleResponseSchema, req, async (tx) => (
        await U.setAdminRole(tx, { seat, userId, role, departmentId, departmentOk: !departmentId || Boolean(f?.departments.some((d) => d.id === departmentId)) }), {}
      ));
    },
    async transferUniOwnership(req, ctx) {
      const seat = await uni(deps, ctx, ["owner"]);
      const userId = id(req.userId);
      return write(deps, ctx, M.TransferUniOwnershipRequestSchema, M.TransferUniOwnershipResponseSchema, req, async (tx) => (await U.transferOwnership(tx, seat, userId), {}));
    },
    async uniAdminsList(_req, ctx) {
      const seat = await uni(deps, ctx);
      return create(M.UniAdminsListResponseSchema, { json: await doc(deps, ctx, await U.adminsList(sql, seat.university_id), [seat.university_id]) });
    },
    async requestUniDomain(req, ctx) {
      const seat = await uni(deps, ctx);
      const domain = req.domain.trim().toLowerCase();
      const call = onward(ctx);
      const [personal, f] = await Promise.all([domain ? deps.ports.personalDomains([domain], call) : Promise.resolve(new Set<string>()), facts(ctx, seat.university_id)]);
      return write(deps, ctx, M.RequestUniDomainRequestSchema, M.RequestUniDomainResponseSchema, req, async (tx) => ({
        requestId: await U.requestDomain(tx, { seat, domain: req.domain, kind: req.kind, reason: req.reason, personal: personal.has(domain), ownDomains: f?.domains.map((d) => d.domain) ?? [] }),
      }));
    },
    async uniDomains(_req, ctx) {
      const seat = await uni(deps, ctx);
      const [f, requests] = await Promise.all([facts(ctx, seat.university_id), U.domainRequests(sql, seat.university_id)]);
      return create(M.UniDomainsResponseSchema, { json: JSON.stringify({ domains: [...(f?.domains ?? [])].sort((a, b) => (a.domain < b.domain ? -1 : 1)), requests }) });
    },
    async requestFinalYearBatch(req, ctx) {
      const seat = await uni(deps, ctx, ["owner"]);
      return write(deps, ctx, M.RequestFinalYearBatchRequestSchema, M.RequestFinalYearBatchResponseSchema, req, async (tx) => ({ requestId: await U.requestFinalYear(tx, seat, req.year || null, req.reason) }));
    },
    // Departments and programmes are people's: the seat is checked here, then people's market-only command runs.
    async saveDepartment(req, ctx) {
      const seat = await uni(deps, ctx);
      const deptId = optId(req.departmentId);
      const saved = await deps.ports.saveDepartment({ universityId: seat.university_id, id: deptId ?? "", name: req.name }, onward(ctx));
      return write(deps, ctx, M.SaveDepartmentRequestSchema, M.SaveDepartmentResponseSchema, req, async (tx) => {
        await U.uniAuditRow(tx, seat, "structure.department", "department", saved, { name: req.name.trim() });
        return { departmentId: saved };
      });
    },
    async deleteDepartment(req, ctx) {
      const seat = await uni(deps, ctx);
      const deptId = id(req.departmentId);
      await deps.ports.deleteDepartment({ universityId: seat.university_id, id: deptId }, onward(ctx));
      return write(deps, ctx, M.DeleteDepartmentRequestSchema, M.DeleteDepartmentResponseSchema, req, async (tx) => (await U.uniAuditRow(tx, seat, "structure.department_delete", "department", deptId, {}), {}));
    },
    async saveProgramme(req, ctx) {
      const seat = await uni(deps, ctx);
      const progId = optId(req.programmeId);
      const deptId = id(req.departmentId);
      const saved = await deps.ports.saveProgramme({ universityId: seat.university_id, id: progId ?? "", departmentId: deptId, name: req.name }, onward(ctx));
      return write(deps, ctx, M.SaveProgrammeRequestSchema, M.SaveProgrammeResponseSchema, req, async (tx) => {
        await U.uniAuditRow(tx, seat, "structure.programme", "programme", saved, { name: req.name.trim() });
        return { programmeId: saved };
      });
    },
    async deleteProgramme(req, ctx) {
      const seat = await uni(deps, ctx);
      const progId = id(req.programmeId);
      await deps.ports.deleteProgramme({ universityId: seat.university_id, id: progId }, onward(ctx));
      return write(deps, ctx, M.DeleteProgrammeRequestSchema, M.DeleteProgrammeResponseSchema, req, async (tx) => (await U.uniAuditRow(tx, seat, "structure.programme_delete", "programme", progId, {}), {}));
    },
    async uniStructure(_req, ctx) {
      const seat = await uni(deps, ctx, U.ALL);
      const f = await facts(ctx, seat.university_id);
      return create(M.UniStructureResponseSchema, {
        json: JSON.stringify({
          departments: (f?.departments ?? []).map((d) => ({ id: d.id, name: d.name, students: d.students, programmes: d.programmes })),
          unassigned: f && f.departments.length ? f.unassigned : 0,
        }),
      });
    },
    async uniAuditList(_req, ctx) {
      const seat = await uni(deps, ctx);
      return create(M.UniAuditListResponseSchema, { json: await doc(deps, ctx, await U.auditList(sql, seat.university_id)) });
    },

    // ---- Staff (accounts with two-factor; audited) ----
    async opsUniQueue(req, ctx) {
      await staff(deps, ctx, "accounts");
      const q = opt(req.query.trim());
      let ids: string[] | null = null;
      if (q) {
        const unis = await deps.ports.universities(onward(ctx));
        const needle = q.replace(/[%_]/g, "").toLowerCase();
        ids = [...unis.values()].filter((u) => u.name.toLowerCase().includes(needle)).map((u) => u.id);
      }
      return create(M.OpsUniQueueResponseSchema, { json: await doc(deps, ctx, await U.opsQueue(sql, q, ids)) });
    },
    async opsUniClaim(req, ctx) {
      await staff(deps, ctx, "accounts");
      const c = await U.opsClaim(sql, id(req.claimId));
      const path = typeof c["letter_path"] === "string" ? (c["letter_path"] as string) : null;
      const url = path ? ((await deps.ports.downloadLinks("university-claims", [path], onward(ctx)).catch(() => new Map<string, string>())).get(path) ?? "") : "";
      return create(M.OpsUniClaimResponseSchema, { json: await doc(deps, ctx, c), letterUrl: url });
    },
    async decideUniClaim(req, ctx) {
      const s = await staff(deps, ctx, "accounts");
      const claimId = id(req.claimId);
      return write(deps, ctx, M.DecideUniClaimRequestSchema, M.DecideUniClaimResponseSchema, req, async (tx) => (await U.decideClaim(tx, { me: s, id: claimId, approve: req.approve, reason: req.reason }), {}));
    },
    async decideUniDomain(req, ctx) {
      const s = await staff(deps, ctx, "accounts");
      const requestId = id(req.requestId);
      return write(deps, ctx, M.DecideUniDomainRequestSchema, M.DecideUniDomainResponseSchema, req, async (tx) => {
        const r = await U.pendingDomain(tx, requestId, req.reason);
        // People adds the domain (its own audit) with this staff token; a refusal there rolls this back.
        if (req.approve) await deps.ports.addUniDomain({ universityId: r.university_id, domain: r.domain, kind: r.kind, reason: req.reason.trim() }, onward(ctx));
        await U.decideDomain(tx, { me: s, id: requestId, approve: req.approve, reason: req.reason, r });
        return {};
      });
    },
    async decideFinalYearBatch(req, ctx) {
      const s = await staff(deps, ctx, "accounts");
      const requestId = id(req.requestId);
      return write(deps, ctx, M.DecideFinalYearBatchRequestSchema, M.DecideFinalYearBatchResponseSchema, req, async (tx) => {
        const r = await U.pendingBatch(tx, requestId, req.reason);
        const before = (await facts(ctx, r.university_id))?.finalYearBatch ?? null;
        if (req.approve) await deps.ports.setFinalYearBatch({ universityId: r.university_id, year: r.batch_year, reason: req.reason.trim() }, onward(ctx));
        await U.decideBatch(tx, { me: s, id: requestId, approve: req.approve, reason: req.reason, r, before });
        return {};
      });
    },
    async opsUniList(req, ctx) {
      await staff(deps, ctx, "accounts");
      const call = onward(ctx);
      const unis = await deps.ports.universities(call);
      const f = await deps.ports.universityFacts([...unis.keys()], call);
      const q = req.query.trim().toLowerCase();
      const seats = await U.seatsByUniversity(sql, [...unis.keys()]);
      const rows = [...f.values()]
        .filter((u) => !q || u.name.toLowerCase().includes(q) || u.domains.some((d) => d.domain.includes(q)))
        .map((u) => ({ u, s: seats.get(u.id) }))
        .sort((a, b) => Number(!a.s?.owner) - Number(!b.s?.owner) || (a.u.name < b.u.name ? -1 : a.u.name > b.u.name ? 1 : 0))
        .slice(0, 50)
        .map(({ u, s }) => ({
          id: u.id,
          name: u.name,
          city: u.city,
          slug: u.slug,
          onboarded: Boolean(s?.owner),
          owner_name: s?.owner ? `$name:${s.owner}` : null,
          plan: null,
          admins: s?.admins ?? 0,
          students: u.students,
        }));
      return create(M.OpsUniListResponseSchema, { json: await doc(deps, ctx, rows) });
    },
    async opsUniRecord(req, ctx) {
      await staff(deps, ctx, "accounts");
      const uid = id(req.universityId);
      const call = onward(ctx);
      const [f, exams] = await Promise.all([facts(ctx, uid), deps.ports.examPeriods(uid, call).catch(() => [])]);
      if (!f) throw refused("university_not_found");
      const part = await U.opsRecordPart(sql, uid);
      return create(M.OpsUniRecordResponseSchema, {
        json: await doc(
          deps,
          ctx,
          {
            id: f.id,
            name: f.name,
            city: f.city,
            slug: f.slug,
            final_year_batch: f.finalYearBatch,
            plan: null,
            domains: [...f.domains].sort((a, b) => (a.domain < b.domain ? -1 : 1)),
            exam_periods: exams.slice(0, 20).map((x) => ({ starts_on: x.starts_on, ends_on: x.ends_on, reason: x.reason })),
            invoices: [],
            students: f.students,
            ...part,
          },
          [uid],
        ),
      });
    },
    async opsAssignUniOwner(req, ctx) {
      const s = await staff(deps, ctx, "accounts");
      const uid = id(req.universityId);
      const call = onward(ctx);
      const email = req.email.trim().toLowerCase();
      const [f, byEmail] = await Promise.all([facts(ctx, uid), email ? deps.ports.accountsByEmail([email], call) : Promise.resolve(new Map<string, string>())]);
      const userId = byEmail.get(email) ?? null;
      const account = userId ? { id: userId, twoFactor: (await deps.ports.accounts([userId], call)).get(userId)?.twoFactor ?? false } : null;
      return write(deps, ctx, M.OpsAssignUniOwnerRequestSchema, M.OpsAssignUniOwnerResponseSchema, req, async (tx) => ({
        userId: await U.assignOwner(tx, { me: s, universityId: uid, exists: Boolean(f), account, reason: req.reason }),
      }));
    },

    // ---- Ecosphere ----
    async uniEcosphere(req, ctx) {
      const seat = await uni(deps, ctx, ["owner", "admin", "comms"]);
      const r = await write(deps, ctx, M.UniEcosphereRequestSchema, M.UniEcosphereResponseSchema, req, async (tx) => ({ json: JSON.stringify(await E.ecosphere(tx, seat)) }));
      return create(M.UniEcosphereResponseSchema, { json: await doc(deps, ctx, JSON.parse(r.json)) });
    },
    async saveEcosphereModules(req, ctx) {
      const seat = await uni(deps, ctx);
      const p = obj(req.json);
      return write(deps, ctx, M.SaveEcosphereModulesRequestSchema, M.SaveEcosphereModulesResponseSchema, req, async (tx) => (await E.saveModules(tx, seat, p), {}));
    },
    async saveBranding(req, ctx) {
      const seat = await uni(deps, ctx);
      const p = obj(req.json);
      return write(deps, ctx, M.SaveBrandingRequestSchema, M.SaveBrandingResponseSchema, req, async (tx) => (await E.saveBranding(tx, seat, p as never), {}));
    },
    async setBrandingImage(req, ctx) {
      const seat = await uni(deps, ctx);
      const path = opt(req.path);
      const stored = path ? Boolean((await deps.ports.checkFiles("university-media", [path], onward(ctx))).get(path)?.stored) : false;
      return write(deps, ctx, M.SetBrandingImageRequestSchema, M.SetBrandingImageResponseSchema, req, async (tx) => (await E.setBrandingImage(tx, seat, req.kind, path, stored), {}));
    },
    async saveEcosphereStructure(req, ctx) {
      const seat = await uni(deps, ctx);
      const labels = json(req.labelsJson || "{}");
      return write(deps, ctx, M.SaveEcosphereStructureRequestSchema, M.SaveEcosphereStructureResponseSchema, req, async (tx) => (await E.saveStructure(tx, seat, labels, req.categories), {}));
    },
    async saveEcospherePage(req, ctx) {
      const seat = await uni(deps, ctx, ["owner", "admin", "comms"]);
      const pageId = optId(req.pageId);
      const p = obj(req.json);
      return write(deps, ctx, M.SaveEcospherePageRequestSchema, M.SaveEcospherePageResponseSchema, req, async (tx) => ({ pageId: await E.savePage(tx, seat, pageId, p as never) }));
    },
    async deleteEcospherePage(req, ctx) {
      const seat = await uni(deps, ctx);
      const pageId = id(req.pageId);
      return write(deps, ctx, M.DeleteEcospherePageRequestSchema, M.DeleteEcospherePageResponseSchema, req, async (tx) => (await E.deletePage(tx, seat, pageId), {}));
    },
    async ecosphereHome(req, ctx) {
      const user = me(ctx);
      const call = onward(ctx);
      const unis = await deps.ports.universities(call);
      const u = [...unis.values()].find((x) => x.slug === req.slug.toLowerCase());
      if (!u) throw refused("university_not_found");
      const [f, m] = await Promise.all([facts(ctx, u.id), member(sql, user)]);
      const isMember = m?.university_id === u.id && ["student", "faculty", "university_admin"].includes(m.role);
      return create(M.EcosphereHomeResponseSchema, { json: JSON.stringify(await E.home(sql, { id: u.id, name: u.name, slug: u.slug, city: f?.city ?? null }, isMember)) });
    },
    async ecospherePage(req, ctx) {
      const user = me(ctx);
      const call = onward(ctx);
      const unis = await deps.ports.universities(call);
      const u = [...unis.values()].find((x) => x.slug === req.slug.toLowerCase());
      if (!u) throw refused("page_not_found");
      const m = await member(sql, user);
      const featured = await E.featuredVentures(sql, u.id, req.page);
      const cards = await deps.ports.ventureCards(user, featured, call).catch(() => new Map<string, Record<string, unknown>>());
      return create(M.EcospherePageResponseSchema, {
        json: JSON.stringify(await E.page(sql, { id: u.id, name: u.name, slug: u.slug }, req.page, m?.university_id === u.id && ["student", "faculty", "university_admin"].includes(m.role), cards)),
      });
    },
    async myEcosphere(_req, ctx) {
      const m = await member(sql, me(ctx));
      const v = await E.mine(sql, m?.university_id ?? null);
      return create(M.MyEcosphereResponseSchema, { json: v ? await doc(deps, ctx, v) : "null" });
    },
    async saveBadge(req, ctx) {
      const seat = await uni(deps, ctx, ["owner", "admin", "coordinator"]);
      const badgeId = optId(req.badgeId);
      const p = obj(req.json);
      return write(deps, ctx, M.SaveBadgeRequestSchema, M.SaveBadgeResponseSchema, req, async (tx) => ({ badgeId: await E.saveBadge(tx, seat, badgeId, p as never) }));
    },
    async archiveBadge(req, ctx) {
      const seat = await uni(deps, ctx);
      const badgeId = id(req.badgeId);
      return write(deps, ctx, M.ArchiveBadgeRequestSchema, M.ArchiveBadgeResponseSchema, req, async (tx) => (await E.archiveBadge(tx, seat, badgeId), {}));
    },
    async awardBadge(req, ctx) {
      const seat = await uni(deps, ctx, ["owner", "admin", "coordinator"]);
      const badgeId = id(req.badgeId);
      const q = req.student.trim().toLowerCase();
      const call = onward(ctx);
      const [byName, byEmail] = await Promise.all([q ? deps.ports.usernames([q], call) : Promise.resolve(new Map<string, string>()), q.includes("@") ? deps.ports.accountsByEmail([q], call) : Promise.resolve(new Map<string, string>())]);
      const candidates = [byName.get(q), byEmail.get(q)].filter((x): x is string => Boolean(x));
      return write(deps, ctx, M.AwardBadgeRequestSchema, M.AwardBadgeResponseSchema, req, async (tx) => ({ awardId: await E.awardBadge(tx, seat, { badgeId, candidates, note: opt(req.note) }) }));
    },
    async revokeAward(req, ctx) {
      const seat = await uni(deps, ctx, ["owner", "admin", "coordinator"]);
      const awardId = id(req.awardId);
      return write(deps, ctx, M.RevokeAwardRequestSchema, M.RevokeAwardResponseSchema, req, async (tx) => (await E.revokeAward(tx, seat, awardId), {}));
    },
    async uniBadges(_req, ctx) {
      const seat = await uni(deps, ctx, ["owner", "admin", "coordinator"]);
      return create(M.UniBadgesResponseSchema, { json: await doc(deps, ctx, await E.badges(sql, seat)) });
    },
    async awardsFor(req) {
      const users = req.userIds.map(id).slice(0, 500);
      const m = await E.awardsFor(sql, users);
      // No names filled here (credentials calls this while building a CV: depth 2). An award is always from the
      // student's own university, whose name the caller already has.
      const strip = (rows: Record<string, unknown>[]) => rows.map(({ university: _u, ...r }) => r);
      return create(M.AwardsForResponseSchema, { json: JSON.stringify(Object.fromEntries(users.map((u) => [u, strip(m.get(u) ?? [])]))) });
    },
    async uniSaveSemester(req, ctx) {
      const seat = await uni(deps, ctx);
      return write(deps, ctx, M.UniSaveSemesterRequestSchema, M.UniSaveSemesterResponseSchema, req, async (tx) => ({ semesterId: await E.saveSemester(tx, seat, req.name, req.startsOn, req.endsOn) }));
    },
    async uniDeleteSemester(req, ctx) {
      const seat = await uni(deps, ctx);
      const sid = id(req.semesterId);
      return write(deps, ctx, M.UniDeleteSemesterRequestSchema, M.UniDeleteSemesterResponseSchema, req, async (tx) => (await E.deleteSemester(tx, seat, sid), {}));
    },
    async uniCalendar(_req, ctx) {
      const seat = await uni(deps, ctx, U.ALL);
      const [semesters, exams] = await Promise.all([E.semesters(sql, seat.university_id), deps.ports.examPeriods(seat.university_id, onward(ctx))]);
      return create(M.UniCalendarResponseSchema, { json: JSON.stringify({ semesters, exam_periods: exams }) });
    },
    // Exam periods are ranking's: the seat is checked here, ranking checks and writes the period, market keeps the university's audit line.
    async uniAddExamPeriod(req, ctx) {
      const seat = await uni(deps, ctx);
      const added = await deps.ports.addExamPeriod({ universityId: seat.university_id, actorId: seat.user_id, startsOn: req.startsOn, endsOn: req.endsOn, reason: req.reason }, onward(ctx));
      return write(deps, ctx, M.UniAddExamPeriodRequestSchema, M.UniAddExamPeriodResponseSchema, req, async (tx) => {
        await E.examAudit(tx, seat, "calendar.exam_add", added, { starts_on: req.startsOn, ends_on: req.endsOn, reason: req.reason.trim() });
        return { examPeriodId: added };
      });
    },
    async uniRemoveExamPeriod(req, ctx) {
      const seat = await uni(deps, ctx);
      const pid = id(req.examPeriodId);
      const removed = await deps.ports.removeExamPeriod({ universityId: seat.university_id, id: pid, reason: req.reason }, onward(ctx));
      return write(deps, ctx, M.UniRemoveExamPeriodRequestSchema, M.UniRemoveExamPeriodResponseSchema, req, async (tx) => (await E.examAudit(tx, seat, "calendar.exam_remove", pid, { ...removed, reason: req.reason.trim() }), {}));
    },
    async saveUniQuestion(req, ctx) {
      const seat = await uni(deps, ctx);
      return write(deps, ctx, M.SaveUniQuestionRequestSchema, M.SaveUniQuestionResponseSchema, req, async (tx) => ({ questionId: await E.saveQuestion(tx, seat, req.prompt, req.options) }));
    },
    async removeUniQuestion(req, ctx) {
      const seat = await uni(deps, ctx);
      const qid = id(req.questionId);
      return write(deps, ctx, M.RemoveUniQuestionRequestSchema, M.RemoveUniQuestionResponseSchema, req, async (tx) => (await E.removeQuestion(tx, seat, qid), {}));
    },
    async uniQuestions(_req, ctx) {
      const seat = await uni(deps, ctx);
      return create(M.UniQuestionsResponseSchema, { json: JSON.stringify(await E.questions(sql, seat.university_id)) });
    },
    async myUniQuestions(_req, ctx) {
      return create(M.MyUniQuestionsResponseSchema, { json: JSON.stringify(await E.myQuestions(sql, me(ctx))) });
    },
    async answerUniQuestion(req, ctx) {
      const user = me(ctx);
      const qid = id(req.questionId);
      return write(deps, ctx, M.AnswerUniQuestionRequestSchema, M.AnswerUniQuestionResponseSchema, req, async (tx) => (await E.answerQuestion(tx, user, qid, req.clear ? null : req.option), {}));
    },
    async opsUniQuestions(_req, ctx) {
      await staff(deps, ctx, "accounts");
      return create(M.OpsUniQuestionsResponseSchema, { json: await doc(deps, ctx, await E.opsQuestions(sql)) });
    },
    async opsRemoveUniQuestion(req, ctx) {
      const s = await staff(deps, ctx, "accounts");
      const qid = id(req.questionId);
      return write(deps, ctx, M.OpsRemoveUniQuestionRequestSchema, M.OpsRemoveUniQuestionResponseSchema, req, async (tx) => (await E.opsRemoveQuestion(tx, s, qid, req.reason), {}));
    },
  };
}
