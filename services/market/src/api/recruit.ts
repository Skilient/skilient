import { create } from "@bufbuild/protobuf";
import type { ServiceImpl } from "@connectrpc/connect";
import * as M from "@skilient/contracts/market/v1/market_pb";
import { rateLimit, requireCaptcha } from "@skilient/platform";
import { refused } from "../refusals";
import * as A from "../store/api";
import * as C from "../store/competitions";
import { member } from "../store/db";
import * as LIM from "../store/limits";
import * as H from "../store/hiring";
import * as L from "../store/leads";
import * as O from "../store/orgs";
import * as T from "../store/talent";
import { aalOf, doc, id, ids, keyOf, me, obj, onward, opt, optId, org, parse, staff, unrestricted, userOf, write, json, type ApiDeps } from "./util";
import { z } from "zod";

type Impl = Partial<ServiceImpl<typeof M.MarketService>>;
const ROLE = z.enum(["admin", "recruiter", "billing"]);

/** The caller's confirmed address (identity), or the stack's refusal for a signed-out caller. */
async function emailOf(deps: ApiDeps, ctx: Parameters<NonNullable<Impl["myOrg"]>>[1], userId: string): Promise<string> {
  const a = (await deps.ports.accounts([userId], onward(ctx))).get(userId);
  return a?.email.toLowerCase() ?? "";
}

/** Whether a student is cv_eligible (people's card and identity's ban), with their university and published tier. */
async function entrant(deps: ApiDeps, ctx: Parameters<NonNullable<Impl["myOrg"]>>[1], userId: string) {
  const call = onward(ctx);
  const [cards, accounts, tiers] = await Promise.all([deps.ports.cards([userId], call), deps.ports.accounts([userId], call), deps.ports.tiers([userId], call)]);
  const c = cards.get(userId);
  const eligible = Boolean(c && c.role === "student" && c.onboardingComplete && c.username && c.universityId && !accounts.get(userId)?.banned);
  const t = tiers.get(userId);
  return { eligible, universityId: c?.universityId || null, tier: t?.ranked ? t.tier : null };
}

/** Recruiter organisations, sales leads, talent, jobs, competitions and the recruiter API. */
export function recruitApi(deps: ApiDeps): Impl {
  const { sql } = deps;
  return {
    // ---- Organisations ----
    async createOrganization(req, ctx) {
      const user = me(ctx);
      unrestricted(ctx);
      const input = obj<O.OrgInput>(req.json);
      const call = onward(ctx);
      const email = await emailOf(deps, ctx, user);
      const domain = O.emailDomain(email);
      const [personal, unis] = await Promise.all([domain ? deps.ports.personalDomains([domain], call) : Promise.resolve(new Set<string>()), domain ? deps.ports.universitiesOfDomain(domain, call) : Promise.resolve([])]);
      return write(deps, ctx, M.CreateOrganizationRequestSchema, M.CreateOrganizationResponseSchema, req, async (tx) => ({
        orgId: await O.createOrganization(tx, { me: user, aal: aalOf(ctx), email, personal: domain ? personal.has(domain) : false, universityDomain: unis.length > 0, input }),
      }));
    },
    async myOrg(_req, ctx) {
      return create(M.MyOrgResponseSchema, { json: JSON.stringify(await O.myOrg(sql, userOf(ctx)?.id ?? null)) });
    },
    async inviteOrgMember(req, ctx) {
      const orgId = await org(deps, ctx, ["admin"], false);
      unrestricted(ctx);
      const role = parse(ROLE, req.role);
      const call = onward(ctx);
      const email = req.email.trim().toLowerCase();
      const domain = O.emailDomain(email);
      const team = await sql<{ user_id: string }[]>`select user_id::text from market.org_members where org_id = ${orgId} and status = 'active'`;
      const [personal, accounts] = await Promise.all([domain ? deps.ports.personalDomains([domain], call) : Promise.resolve(new Set<string>()), deps.ports.accounts(team.map((t) => t.user_id), call)]);
      return write(deps, ctx, M.InviteOrgMemberRequestSchema, M.InviteOrgMemberResponseSchema, req, async (tx) => ({
        inviteId: await O.inviteMember(tx, { me: me(ctx), orgId, email: req.email, role, tokenHash: req.tokenHash, personal: domain ? personal.has(domain) : false, teamEmails: [...accounts.values()].map((a) => a.email) }),
      }));
    },
    async acceptOrgInvite(req, ctx) {
      const user = me(ctx);
      const inviteId = id(req.inviteId);
      const email = await emailOf(deps, ctx, user);
      return write(deps, ctx, M.AcceptOrgInviteRequestSchema, M.AcceptOrgInviteResponseSchema, req, async (tx) => ({ orgId: await O.acceptInvite(tx, { me: user, aal: aalOf(ctx), email, inviteId }) }));
    },
    async myOrgInvites(_req, ctx) {
      const user = me(ctx);
      return create(M.MyOrgInvitesResponseSchema, { json: JSON.stringify(await O.myInvites(sql, user, await emailOf(deps, ctx, user))) });
    },
    async orgInvitePreview(req) {
      return create(M.OrgInvitePreviewResponseSchema, { json: JSON.stringify(await O.invitePreview(sql, req.tokenHash)) });
    },
    async orgMembersList(_req, ctx) {
      const orgId = await org(deps, ctx, ["admin"], false);
      return create(M.OrgMembersListResponseSchema, { json: await doc(deps, ctx, await O.membersList(sql, orgId)) });
    },
    async removeOrgMember(req, ctx) {
      const orgId = await org(deps, ctx, ["admin"], false);
      const userId = id(req.userId);
      return write(deps, ctx, M.RemoveOrgMemberRequestSchema, M.RemoveOrgMemberResponseSchema, req, async (tx) => (await O.removeMember(tx, orgId, userId), {}));
    },
    async revokeOrgInvite(req, ctx) {
      const orgId = await org(deps, ctx, ["admin"], false);
      const inviteId = id(req.inviteId);
      return write(deps, ctx, M.RevokeOrgInviteRequestSchema, M.RevokeOrgInviteResponseSchema, req, async (tx) => (await O.revokeInvite(tx, orgId, inviteId), {}));
    },
    async setOrgMemberRole(req, ctx) {
      const orgId = await org(deps, ctx, ["admin"], false);
      const userId = id(req.userId);
      const role = parse(ROLE, req.role);
      return write(deps, ctx, M.SetOrgMemberRoleRequestSchema, M.SetOrgMemberRoleResponseSchema, req, async (tx) => (await O.setMemberRole(tx, orgId, userId, role), {}));
    },
    async orgActivity(req, ctx) {
      const orgId = await org(deps, ctx);
      return create(M.OrgActivityResponseSchema, { json: await doc(deps, ctx, await O.orgActivity(sql, orgId, req.limit)) });
    },
    async submitOrgDocument(req, ctx) {
      const orgId = await O.documentOrg(sql, userOf(ctx)?.id ?? null);
      const file = (await deps.ports.checkFiles("org-documents", [req.path], onward(ctx))).get(req.path);
      return write(deps, ctx, M.SubmitOrgDocumentRequestSchema, M.SubmitOrgDocumentResponseSchema, req, async (tx) => (await O.submitDocument(tx, { orgId, path: req.path, file }), {}));
    },
    async myOrgDocument(_req, ctx) {
      return create(M.MyOrgDocumentResponseSchema, { json: JSON.stringify(await O.myDocument(sql, me(ctx))) });
    },

    // ---- Staff: organisations ----
    async opsOrgs(req, ctx) {
      await staff(deps, ctx, "accounts");
      return create(M.OpsOrgsResponseSchema, { json: await doc(deps, ctx, await O.opsOrgs(sql, req.status || "pending")) });
    },
    async opsOrgCase(req, ctx) {
      await staff(deps, ctx, "accounts");
      return create(M.OpsOrgCaseResponseSchema, { json: await doc(deps, ctx, await O.opsOrgCase(sql, id(req.orgId))) });
    },
    async decideOrg(req, ctx) {
      const s = await staff(deps, ctx, "accounts");
      const orgId = id(req.orgId);
      return write(deps, ctx, M.DecideOrgRequestSchema, M.DecideOrgResponseSchema, req, async (tx) => (await O.decideOrg(tx, { me: s, orgId, action: req.action, reason: opt(req.reason) }), {}));
    },
    async opsOrgReputation(req, ctx) {
      await staff(deps, ctx, null);
      return create(M.OpsOrgReputationResponseSchema, { json: await doc(deps, ctx, await O.opsOrgReputation(sql, id(req.orgId))) });
    },
    async opsOrgDocument(req, ctx) {
      await staff(deps, ctx, "accounts");
      const d = await O.opsDocument(sql, id(req.orgId));
      const path = typeof d?.["path"] === "string" ? (d["path"] as string) : null;
      const url = path ? ((await deps.ports.downloadLinks("org-documents", [path], onward(ctx)).catch(() => new Map<string, string>())).get(path) ?? "") : "";
      return create(M.OpsOrgDocumentResponseSchema, { json: JSON.stringify(d), url });
    },
    async opsSpamReviews(req, ctx) {
      await staff(deps, ctx, "accounts");
      return create(M.OpsSpamReviewsResponseSchema, { json: JSON.stringify(await O.opsSpamReviews(sql, req.status || "open")) });
    },
    async resolveSpamReview(req, ctx) {
      const s = await staff(deps, ctx, "accounts");
      const reviewId = id(req.reviewId);
      return write(deps, ctx, M.ResolveSpamReviewRequestSchema, M.ResolveSpamReviewResponseSchema, req, async (tx) => (await O.resolveSpamReview(tx, { me: s, id: reviewId, action: req.action, reason: req.reason }), {}));
    },

    // ---- Sales leads ----
    async submitSalesLead(req, ctx) {
      await requireCaptcha(deps.turnstileSecret, parse(z.string().max(4096), req.captchaToken), req.ipHash || null);
      const domain = O.emailDomain(req.email);
      const unis = req.kind === "university" && domain ? await deps.ports.universitiesOfDomain(domain, onward(ctx)).catch(() => []) : [];
      return write(
        deps,
        ctx,
        M.SubmitSalesLeadRequestSchema,
        M.SubmitSalesLeadResponseSchema,
        req,
        async (tx) => {
          // 5 messages an hour per network and 200 an hour overall (the stack's limits, from web's address hash).
          if (req.ipHash) {
            const limited = !(await rateLimit(tx, `sales_lead:${req.ipHash.slice(0, 64)}`, 5, 3600)) || !(await rateLimit(tx, "sales_lead_all", 200, 3600));
            if (limited) throw refused("rate_limited");
          }
          return { leadId: await L.submitLead(tx, { kind: req.kind, name: req.name, role: req.role, organisation: req.organisation, email: req.email, message: req.message, universityId: [...unis].sort()[0] ?? null }) };
        },
        { storeReply: false },
      );
    },
    async opsSalesLeads(_req, ctx) {
      const s = await staff(deps, ctx, "accounts");
      return create(M.OpsSalesLeadsResponseSchema, { json: await doc(deps, ctx, await L.opsLeads(sql, s)) });
    },
    async updateSalesLead(req, ctx) {
      const s = await staff(deps, ctx, "accounts");
      const leadId = id(req.leadId);
      return write(deps, ctx, M.UpdateSalesLeadRequestSchema, M.UpdateSalesLeadResponseSchema, req, async (tx) => (await L.updateLead(tx, { me: s, id: leadId, status: req.status, note: req.note }), {}));
    },

    // ---- Talent ----
    async talentExplore(req, ctx) {
      const orgId = await org(deps, ctx);
      const filters = json(req.filtersJson || "{}");
      const r = await write(deps, ctx, M.TalentExploreRequestSchema, M.TalentExploreResponseSchema, req, async (tx) => ({ json: JSON.stringify(await T.explore(tx, { me: me(ctx), orgId, filters, offset: req.offset })) }));
      return create(M.TalentExploreResponseSchema, { json: await doc(deps, ctx, JSON.parse(r.json)) });
    },
    async searchTalent(req, ctx) {
      const orgId = await org(deps, ctx);
      const filters = json(req.filtersJson || "{}");
      const r = await write(deps, ctx, M.SearchTalentRequestSchema, M.SearchTalentResponseSchema, req, async (tx) => ({ json: JSON.stringify(await T.search(tx, { me: me(ctx), orgId, filters, offset: req.offset })) }), { storeReply: false });
      return create(M.SearchTalentResponseSchema, { json: await doc(deps, ctx, JSON.parse(r.json)) });
    },
    async talentFacets(_req, ctx) {
      await org(deps, ctx);
      return create(M.TalentFacetsResponseSchema, { json: await doc(deps, ctx, await T.facets(sql)) });
    },
    async recruitCandidate(req, ctx) {
      const orgId = await org(deps, ctx);
      const studentId = id(req.studentId);
      if (!(await T.access(sql, orgId, studentId))) throw refused("candidate_not_found");
      const cv = await deps.ports.recruiterCv({ userId: studentId, code: "" }, onward(ctx)).catch(() => null);
      const r = await write(
        deps,
        ctx,
        M.RecruitCandidateRequestSchema,
        M.RecruitCandidateResponseSchema,
        req,
        async (tx) => ({ json: JSON.stringify(await T.candidate(tx, { me: me(ctx), orgId, studentId, cv: { cv: cv?.cv ?? null, verifyCode: cv?.shared ? cv.latestCode : null } })) }),
        { storeReply: false },
      );
      return create(M.RecruitCandidateResponseSchema, { json: await doc(deps, ctx, JSON.parse(r.json)) });
    },
    async candidateForCode(req, ctx) {
      const orgId = await org(deps, ctx);
      const code = req.code.trim().toUpperCase();
      const cv = code ? await deps.ports.recruiterCv({ userId: "", code }, onward(ctx)).catch(() => null) : null;
      return create(M.CandidateForCodeResponseSchema, { studentId: await T.candidateForCode(sql, orgId, cv?.userId ?? null) });
    },
    async sendContactRequest(req, ctx) {
      const orgId = await org(deps, ctx);
      unrestricted(ctx);
      const studentId = id(req.studentId);
      let spent = false;
      const spend = async () => {
        await deps.ports.spendCredits(orgId, 1, onward(ctx));
        spent = true;
      };
      try {
        return await write(deps, ctx, M.SendContactRequestRequestSchema, M.SendContactRequestResponseSchema, req, async (tx) => ({
          contactRequestId: await T.sendContact(tx, { me: me(ctx), orgId, studentId, role: req.roleTitle, message: req.message, spend }),
        }));
      } catch (e) {
        // The credit was spent but the request wasn't made: give it back (release_quota), never failing the refusal.
        if (spent) await deps.ports.giveBackCredits(orgId, 1, onward(ctx)).catch(() => undefined);
        throw e;
      }
    },
    async orgContactRequests(_req, ctx) {
      const orgId = await org(deps, ctx);
      return create(M.OrgContactRequestsResponseSchema, { json: await doc(deps, ctx, await T.orgContacts(sql, orgId)) });
    },
    async addNote(req, ctx) {
      const orgId = await org(deps, ctx);
      const studentId = id(req.studentId);
      return write(deps, ctx, M.AddNoteRequestSchema, M.AddNoteResponseSchema, req, async (tx) => ({ noteId: await T.addNote(tx, { me: me(ctx), orgId, studentId, body: req.body }) }));
    },
    async deleteNote(req, ctx) {
      const orgId = await org(deps, ctx);
      const noteId = id(req.noteId);
      return write(deps, ctx, M.DeleteNoteRequestSchema, M.DeleteNoteResponseSchema, req, async (tx) => (await T.deleteNote(tx, me(ctx), orgId, noteId), {}));
    },
    async notesFor(req, ctx) {
      const orgId = await org(deps, ctx);
      return create(M.NotesForResponseSchema, { json: await doc(deps, ctx, await T.notesFor(sql, me(ctx), orgId, id(req.studentId))) });
    },
    async createShortlist(req, ctx) {
      const orgId = await org(deps, ctx);
      return write(deps, ctx, M.CreateShortlistRequestSchema, M.CreateShortlistResponseSchema, req, async (tx) => ({ shortlistId: await T.createShortlist(tx, me(ctx), orgId, req.name) }));
    },
    async deleteShortlist(req, ctx) {
      const orgId = await org(deps, ctx);
      const listId = id(req.shortlistId);
      return write(deps, ctx, M.DeleteShortlistRequestSchema, M.DeleteShortlistResponseSchema, req, async (tx) => (await T.deleteShortlist(tx, orgId, listId), {}));
    },
    async renameShortlist(req, ctx) {
      const orgId = await org(deps, ctx);
      const listId = id(req.shortlistId);
      return write(deps, ctx, M.RenameShortlistRequestSchema, M.RenameShortlistResponseSchema, req, async (tx) => (await T.renameShortlist(tx, orgId, listId, req.name), {}));
    },
    async reorderShortlist(req, ctx) {
      const orgId = await org(deps, ctx);
      const listId = id(req.shortlistId);
      const items = ids(req.itemIds);
      return write(deps, ctx, M.ReorderShortlistRequestSchema, M.ReorderShortlistResponseSchema, req, async (tx) => (await T.reorderShortlist(tx, orgId, listId, items), {}));
    },
    async addToShortlist(req, ctx) {
      const orgId = await org(deps, ctx);
      const list = id(req.shortlistId);
      const studentId = id(req.studentId);
      return write(deps, ctx, M.AddToShortlistRequestSchema, M.AddToShortlistResponseSchema, req, async (tx) => ({ itemId: (await T.addToShortlist(tx, { me: me(ctx), orgId, list, studentId })) ?? "" }));
    },
    async removeFromShortlist(req, ctx) {
      const orgId = await org(deps, ctx);
      const item = id(req.itemId);
      return write(deps, ctx, M.RemoveFromShortlistRequestSchema, M.RemoveFromShortlistResponseSchema, req, async (tx) => (await T.removeFromShortlist(tx, orgId, item), {}));
    },
    async shortlistGet(req, ctx) {
      const orgId = await org(deps, ctx);
      return create(M.ShortlistGetResponseSchema, { json: await doc(deps, ctx, await T.shortlist(sql, orgId, id(req.shortlistId))) });
    },
    async shortlistsList(_req, ctx) {
      const orgId = await org(deps, ctx);
      return create(M.ShortlistsListResponseSchema, { json: JSON.stringify(await T.shortlists(sql, orgId)) });
    },
    async saveSearch(req, ctx) {
      const orgId = await org(deps, ctx);
      const filters = json(req.filtersJson || "{}");
      return write(deps, ctx, M.SaveSearchRequestSchema, M.SaveSearchResponseSchema, req, async (tx) => ({ savedSearchId: await T.saveSearch(tx, { me: me(ctx), orgId, name: req.name, filters, frequency: req.frequency }) }));
    },
    async deleteSavedSearch(req, ctx) {
      const orgId = await org(deps, ctx);
      const sid = id(req.savedSearchId);
      return write(deps, ctx, M.DeleteSavedSearchRequestSchema, M.DeleteSavedSearchResponseSchema, req, async (tx) => (await T.deleteSearch(tx, me(ctx), orgId, sid), {}));
    },
    async savedSearchesList(_req, ctx) {
      const orgId = await org(deps, ctx);
      return create(M.SavedSearchesListResponseSchema, { json: JSON.stringify(await T.savedSearches(sql, me(ctx), orgId)) });
    },

    // ---- Students' side of talent ----
    async myContactRequests(_req, ctx) {
      return create(M.MyContactRequestsResponseSchema, { json: JSON.stringify(await T.myContacts(sql, me(ctx))) });
    },
    async respondContactRequest(req, ctx) {
      const user = me(ctx);
      unrestricted(ctx);
      const crId = id(req.contactRequestId);
      if (!req.accept)
        return write(deps, ctx, M.RespondContactRequestRequestSchema, M.RespondContactRequestResponseSchema, req, async (tx) => {
          await T.declineContact(tx, await T.pendingFor(tx, user, crId), user, opt(req.reason));
          return { threadId: "" };
        });
      // The thread is messaging's: checked first, opened, then the acceptance is recorded (a rerun reopens the same DM).
      const c = await sql.begin((tx) => T.pendingFor(tx, user, crId)).catch((e: unknown) => {
        throw e;
      });
      if (!c.reachable) throw refused("this_company_can_t_be_reached_right_now");
      const threadId = await deps.ports.openContactThread({ studentId: user, recruiterId: c.recruiter_id!, orgId: c.org_id, openingMessage: c.message, openingSentAt: c.created_at.toISOString() }, onward(ctx));
      return write(deps, ctx, M.RespondContactRequestRequestSchema, M.RespondContactRequestResponseSchema, req, async (tx) => {
        await T.acceptContact(tx, await T.pendingFor(tx, user, crId), user, threadId);
        return { threadId };
      });
    },
    async closeContactChat(req, ctx) {
      const user = me(ctx);
      const crId = id(req.contactRequestId);
      return write(deps, ctx, M.CloseContactChatRequestSchema, M.CloseContactChatResponseSchema, req, async (tx) => {
        const thread = await T.closeContact(tx, user, crId);
        if (thread) await deps.ports.closeThread(thread, onward(ctx));
        return {};
      });
    },
    async myRecruiterPrefs(_req, ctx) {
      return create(M.MyRecruiterPrefsResponseSchema, { json: JSON.stringify(await T.myPrefs(sql, me(ctx))) });
    },
    async saveRecruiterPrefs(req, ctx) {
      const user = me(ctx);
      return write(deps, ctx, M.SaveRecruiterPrefsRequestSchema, M.SaveRecruiterPrefsResponseSchema, req, async (tx) => (await T.savePrefs(tx, user, req.availability, req.city, req.remoteOk), {}));
    },
    async blockCompany(req, ctx) {
      const user = me(ctx);
      const orgId = id(req.orgId);
      return write(deps, ctx, M.BlockCompanyRequestSchema, M.BlockCompanyResponseSchema, req, async (tx) => (await T.blockCompany(tx, user, orgId), {}));
    },
    async unblockCompany(req, ctx) {
      const user = me(ctx);
      const orgId = id(req.orgId);
      return write(deps, ctx, M.UnblockCompanyRequestSchema, M.UnblockCompanyResponseSchema, req, async (tx) => (await T.unblockCompany(tx, user, orgId), {}));
    },
    async myBlockedCompanies(_req, ctx) {
      return create(M.MyBlockedCompaniesResponseSchema, { json: JSON.stringify(await T.blockedCompanies(sql, me(ctx))) });
    },
    async myProfileViewers(_req, ctx) {
      return create(M.MyProfileViewersResponseSchema, { json: JSON.stringify(await T.profileViewers(sql, me(ctx))) });
    },

    // ---- Jobs ----
    async saveJob(req, ctx) {
      const orgId = await org(deps, ctx);
      unrestricted(ctx);
      const jobId = optId(req.jobId);
      const input = obj<H.JobInput>(req.json);
      return write(deps, ctx, M.SaveJobRequestSchema, M.SaveJobResponseSchema, req, async (tx) => ({ jobId: await H.saveJob(tx, { me: me(ctx), orgId, id: jobId, input }) }));
    },
    async publishJob(req, ctx) {
      const orgId = await org(deps, ctx);
      const jobId = id(req.jobId);
      return write(deps, ctx, M.PublishJobRequestSchema, M.PublishJobResponseSchema, req, async (tx) => (await H.publishJob(tx, orgId, jobId), {}));
    },
    async closeJob(req, ctx) {
      const orgId = await org(deps, ctx);
      const jobId = id(req.jobId);
      return write(deps, ctx, M.CloseJobRequestSchema, M.CloseJobResponseSchema, req, async (tx) => (await H.closeJob(tx, orgId, jobId), {}));
    },
    async reopenPausedJob(req, ctx) {
      const orgId = await org(deps, ctx);
      const jobId = id(req.jobId);
      return write(deps, ctx, M.ReopenPausedJobRequestSchema, M.ReopenPausedJobResponseSchema, req, async (tx) => (await LIM.reopenPausedJob(tx, orgId, jobId), {}));
    },
    async chooseSeats(req, ctx) {
      const orgId = await org(deps, ctx, ["admin"], false);
      const keep = req.keepUserIds.map(id);
      return write(deps, ctx, M.ChooseSeatsRequestSchema, M.ChooseSeatsResponseSchema, req, async (tx) => (await LIM.chooseSeats(tx, orgId, keep), {}));
    },
    async jobsForOrg(_req, ctx) {
      const orgId = await org(deps, ctx);
      return create(M.JobsForOrgResponseSchema, { json: JSON.stringify(await H.jobsForOrg(sql, orgId)) });
    },
    async jobGet(req, ctx) {
      const orgId = await org(deps, ctx);
      return create(M.JobGetResponseSchema, { json: JSON.stringify(await H.jobGet(sql, orgId, id(req.jobId))) });
    },
    async jobPublic(req, ctx) {
      const user = me(ctx);
      const jobId = id(req.jobId);
      const call = onward(ctx);
      const [tiers, skills] = await Promise.all([deps.ports.tiers([user], call).catch(() => new Map()), deps.ports.skills([user], call).catch(() => new Map())]);
      const t = tiers.get(user);
      const standing = { tier: t?.ranked ? t.tier : null, levels: new Map(((skills.get(user) ?? []) as { skill: string; level: number }[]).map((s) => [s.skill, s.level])) };
      return create(M.JobPublicResponseSchema, { json: JSON.stringify(await H.jobPublic(sql, user, jobId, standing)) });
    },
    async applyToJob(req, ctx) {
      const user = me(ctx);
      unrestricted(ctx);
      const jobId = id(req.jobId);
      const call = onward(ctx);
      const [e, skills, cv] = await Promise.all([entrant(deps, ctx, user), deps.ports.skills([user], call), deps.ports.recruiterCv({ userId: user, code: "" }, call).catch(() => null)]);
      const standing = { tier: e.tier, levels: new Map((skills.get(user) ?? []).map((s) => [s.skill, s.level])) };
      return write(deps, ctx, M.ApplyToJobRequestSchema, M.ApplyToJobResponseSchema, req, async (tx) => ({
        applicationId: await H.apply(tx, { me: user, jobId, note: req.note, eligible: e.eligible, standing, cvCode: cv?.latestCode ?? null }),
      }));
    },
    async withdrawJobApplication(req, ctx) {
      const user = me(ctx);
      const appId = id(req.applicationId);
      return write(deps, ctx, M.WithdrawJobApplicationRequestSchema, M.WithdrawJobApplicationResponseSchema, req, async (tx) => (await H.withdraw(tx, user, appId), {}));
    },
    async jobApplicants(req, ctx) {
      const orgId = await org(deps, ctx);
      return create(M.JobApplicantsResponseSchema, { json: await doc(deps, ctx, await H.applicants(sql, orgId, id(req.jobId))) });
    },
    async moveApplication(req, ctx) {
      const orgId = await org(deps, ctx);
      const appId = id(req.applicationId);
      return write(deps, ctx, M.MoveApplicationRequestSchema, M.MoveApplicationResponseSchema, req, async (tx) => (await H.move(tx, { orgId, actor: me(ctx), id: appId, stage: req.stage, reason: opt(req.reason) }), {}));
    },
    async bulkMoveApplications(req, ctx) {
      const orgId = await org(deps, ctx);
      const appIds = ids(req.applicationIds);
      return write(deps, ctx, M.BulkMoveApplicationsRequestSchema, M.BulkMoveApplicationsResponseSchema, req, async (tx) => ({
        moved: await H.bulkMove(tx, { orgId, actor: me(ctx), ids: appIds, stage: req.stage, reason: opt(req.reason) }),
      }));
    },
    async applicationGet(req, ctx) {
      return create(M.ApplicationGetResponseSchema, { json: JSON.stringify(await H.applicationGet(sql, me(ctx), id(req.applicationId))) });
    },
    async hiresList(_req, ctx) {
      const orgId = await org(deps, ctx);
      return create(M.HiresListResponseSchema, { json: await doc(deps, ctx, await H.hiresList(sql, orgId)) });
    },
    async answerHireOutcome(req, ctx) {
      const orgId = await org(deps, ctx);
      const hireId = id(req.hireId);
      return write(deps, ctx, M.AnswerHireOutcomeRequestSchema, M.AnswerHireOutcomeResponseSchema, req, async (tx) => (await H.answerOutcome(tx, me(ctx), orgId, hireId, req.answer), {}));
    },
    async inviteToApply(req, ctx) {
      const orgId = await org(deps, ctx);
      const jobId = id(req.jobId);
      const students = ids(req.studentIds);
      return write(deps, ctx, M.InviteToApplyRequestSchema, M.InviteToApplyResponseSchema, req, async (tx) => ({ invited: await H.inviteToApply(tx, { me: me(ctx), orgId, jobId, students }) }));
    },
    async companyPage(req, ctx) {
      const user = userOf(ctx);
      if (!user) throw refused("sign_in_first");
      return create(M.CompanyPageResponseSchema, { json: JSON.stringify(await H.companyPage(sql, user.id, req.slug)) });
    },
    async updateCompanyPage(req, ctx) {
      const orgId = await org(deps, ctx, ["admin"], false);
      const p = obj(req.json);
      return write(deps, ctx, M.UpdateCompanyPageRequestSchema, M.UpdateCompanyPageResponseSchema, req, async (tx) => (await H.updateCompanyPage(tx, orgId, p as never), {}));
    },

    // ---- Competitions ----
    async saveCompetition(req, ctx) {
      const orgId = await org(deps, ctx);
      const cid = optId(req.competitionId);
      const input = obj<C.CompetitionInput>(req.json);
      return write(deps, ctx, M.SaveCompetitionRequestSchema, M.SaveCompetitionResponseSchema, req, async (tx) => ({ competitionId: await C.saveCompetition(tx, { me: me(ctx), orgId, id: cid, input }) }));
    },
    async submitCompetition(req, ctx) {
      const orgId = await org(deps, ctx);
      const cid = id(req.competitionId);
      return write(deps, ctx, M.SubmitCompetitionRequestSchema, M.SubmitCompetitionResponseSchema, req, async (tx) => (await C.submitCompetition(tx, orgId, cid), {}));
    },
    async competitionManage(req, ctx) {
      const orgId = await org(deps, ctx);
      return create(M.CompetitionManageResponseSchema, { json: await doc(deps, ctx, await C.competitionManage(sql, orgId, id(req.competitionId))) });
    },
    async competitionsForOrg(_req, ctx) {
      const orgId = await org(deps, ctx);
      return create(M.CompetitionsForOrgResponseSchema, { json: JSON.stringify(await C.competitionsForOrg(sql, orgId)) });
    },
    async competitionPublic(req, ctx) {
      const user = me(ctx);
      const e = await entrant(deps, ctx, user);
      return create(M.CompetitionPublicResponseSchema, { json: await doc(deps, ctx, await C.competitionPublic(sql, user, id(req.competitionId), e)) });
    },
    async createTeam(req, ctx) {
      const user = me(ctx);
      unrestricted(ctx);
      const cid = id(req.competitionId);
      const e = await entrant(deps, ctx, user);
      return write(deps, ctx, M.CreateTeamRequestSchema, M.CreateTeamResponseSchema, req, async (tx) => ({ teamId: await C.createTeam(tx, { me: user, competitionId: cid, name: req.name, e }) }));
    },
    async inviteTeamMember(req, ctx) {
      const user = me(ctx);
      const teamId = id(req.teamId);
      const call = onward(ctx);
      const username = req.username.trim().toLowerCase();
      const other = (await deps.ports.usernames([username], call)).get(username) ?? null;
      const m = other ? await member(sql, other) : undefined;
      const ok = other && m?.role === "student" && m.onboarding_complete && !(await deps.ports.blocked(user, other, call));
      return write(deps, ctx, M.InviteTeamMemberRequestSchema, M.InviteTeamMemberResponseSchema, req, async (tx) => (await C.inviteTeamMember(tx, { me: user, teamId, other: ok ? other : null }), {}));
    },
    async respondTeamInvite(req, ctx) {
      const user = me(ctx);
      const teamId = id(req.teamId);
      return write(deps, ctx, M.RespondTeamInviteRequestSchema, M.RespondTeamInviteResponseSchema, req, async (tx) => (await C.respondTeamInvite(tx, user, teamId, req.accept), {}));
    },
    async submitRepo(req, ctx) {
      const user = me(ctx);
      const teamId = id(req.teamId);
      return write(deps, ctx, M.SubmitRepoRequestSchema, M.SubmitRepoResponseSchema, req, async (tx) => (await C.submitRepo(tx, user, teamId, req.url), {}));
    },
    async scoreTeam(req, ctx) {
      const orgId = await org(deps, ctx);
      const teamId = id(req.teamId);
      const scores = obj(req.scoresJson);
      return write(deps, ctx, M.ScoreTeamRequestSchema, M.ScoreTeamResponseSchema, req, async (tx) => (await C.scoreTeam(tx, { orgId, teamId, scores, feedback: req.feedback }), {}));
    },
    async finishCompetition(req, ctx) {
      const orgId = await org(deps, ctx);
      const cid = id(req.competitionId);
      return write(deps, ctx, M.FinishCompetitionRequestSchema, M.FinishCompetitionResponseSchema, req, async (tx) => (await C.finishCompetition(tx, orgId, cid), {}));
    },
    async opsCompetitions(req, ctx) {
      await staff(deps, ctx, "accounts");
      return create(M.OpsCompetitionsResponseSchema, { json: JSON.stringify(await C.opsCompetitions(sql, req.status || "in_review")) });
    },
    async reviewCompetition(req, ctx) {
      const s = await staff(deps, ctx, "accounts");
      const cid = id(req.competitionId);
      return write(deps, ctx, M.ReviewCompetitionRequestSchema, M.ReviewCompetitionResponseSchema, req, async (tx) => (await C.reviewCompetition(tx, { me: s, id: cid, approve: req.approve, reason: req.reason }), {}));
    },

    // ---- The recruiter API ----
    async apiSettings(_req, ctx) {
      const orgId = await org(deps, ctx, ["admin"]);
      return create(M.ApiSettingsResponseSchema, { json: JSON.stringify(await A.apiSettings(sql, orgId)) });
    },
    async createApiToken(req, ctx) {
      const orgId = await org(deps, ctx, ["admin"]);
      return write(deps, ctx, M.CreateApiTokenRequestSchema, M.CreateApiTokenResponseSchema, req, async (tx) => ({ tokenId: await A.createToken(tx, { me: me(ctx), orgId, name: req.name, tokenHash: req.tokenHash }) }), { storeReply: false });
    },
    async revokeApiToken(req, ctx) {
      const orgId = await org(deps, ctx, ["admin"]);
      const tokenId = id(req.tokenId);
      return write(deps, ctx, M.RevokeApiTokenRequestSchema, M.RevokeApiTokenResponseSchema, req, async (tx) => (await A.revokeToken(tx, orgId, tokenId), {}));
    },
    async createWebhook(req, ctx) {
      const orgId = await org(deps, ctx, ["admin"]);
      const key = keyOf(deps.keys.webhook);
      return write(
        deps,
        ctx,
        M.CreateWebhookRequestSchema,
        M.CreateWebhookResponseSchema,
        req,
        async (tx) => {
          const w = await A.createWebhook(tx, { me: me(ctx), orgId, url: req.url, events: req.events, key });
          return { webhookId: w.id, secret: w.secret };
        },
        { storeReply: false },
      );
    },
    async deleteWebhook(req, ctx) {
      const orgId = await org(deps, ctx, ["admin"]);
      const wid = id(req.webhookId);
      return write(deps, ctx, M.DeleteWebhookRequestSchema, M.DeleteWebhookResponseSchema, req, async (tx) => (await A.deleteWebhook(tx, orgId, wid), {}));
    },
    async orgAnalytics(req, ctx) {
      const orgId = await org(deps, ctx);
      return create(M.OrgAnalyticsResponseSchema, { json: JSON.stringify(await A.orgAnalytics(sql, orgId, req.days)) });
    },
    async apiCandidate(req, ctx) {
      const candidate = id(req.candidateId);
      const orgId = await sql.begin((tx) => A.apiAuth(tx, req.token));
      if (!(await A.apiLinked(sql, orgId, candidate))) throw refused("candidate_not_found");
      const cv = await deps.ports.recruiterCv({ userId: candidate, code: "" }, onward(ctx));
      if (!cv.record) throw refused("candidate_not_found");
      return create(M.ApiCandidateResponseSchema, { json: JSON.stringify({ candidate_id: candidate, ...cv.record }) });
    },
    async apiJobApplications(req) {
      const jobId = id(req.jobId);
      const orgId = await sql.begin((tx) => A.apiAuth(tx, req.token));
      return create(M.ApiJobApplicationsResponseSchema, { json: JSON.stringify(await A.apiJobApplications(sql, orgId, jobId)) });
    },
    async apiShortlists(req) {
      const orgId = await sql.begin((tx) => A.apiAuth(tx, req.token));
      return create(M.ApiShortlistsResponseSchema, { json: JSON.stringify(await A.apiShortlists(sql, orgId)) });
    },
    async apiShortlistCandidates(req, ctx) {
      const list = id(req.shortlistId);
      const orgId = await sql.begin((tx) => A.apiAuth(tx, req.token));
      return create(M.ApiShortlistCandidatesResponseSchema, { json: await doc(deps, ctx, await A.apiShortlistCandidates(sql, orgId, list)) });
    },
  };
}
