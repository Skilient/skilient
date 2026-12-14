import type { DescMessage } from "@bufbuild/protobuf";
import { create } from "@bufbuild/protobuf";
import type { HandlerContext, ServiceImpl } from "@connectrpc/connect";
import { callOf, from } from "@skilient/platform";
import * as W from "@skilient/contracts/work/v1/work_pb";
import { z } from "zod";
import type { ApiDeps } from "../deps";
import { requireTrustReviewer } from "../identity";
import { refused } from "../refusals";
import * as CR from "../store/credentials";
import * as E from "../store/endorsements";
import * as X from "../store/extras";
import * as RF from "../store/review-flags";
import { iso, meOf, parse, restrictedOf, Uuid, write } from "./util";

const Text = (max: number) => z.string().max(max);
/** A page as JSON in the method's own response message (one `json` field). */
const json = <S extends DescMessage>(schema: S, v: unknown) => create(schema, { json: JSON.stringify(v ?? null) } as never);

/** The signed-in user, or a refusal. */
function need(ctx: HandlerContext): string {
  const me = meOf(ctx);
  if (!me) throw refused("not_signed_in");
  return me;
}

/** Endorsements, credentials, and the Trust reviewers' queues for them and for GitHub flags. */
export function evidenceApi(deps: ApiDeps): Partial<ServiceImpl<typeof W.WorkService>> {
  const { sql } = deps;
  /** `require_trust_reviewer()`: two-factor and the role, from identity (one call per request). */
  const staff = async (ctx: HandlerContext) => {
    const user = callOf(ctx).user;
    // Trust's inbox (W10, the only service caller of the queues) has already required a trust reviewer with two-factor.
    if (callOf(ctx).caller === "trust" && user?.aal === "aal2") return user.id;
    return requireTrustReviewer(user, user ? await deps.identity.staffRoles(user.id, from(ctx)) : []);
  };
  const credential = (c: Awaited<ReturnType<typeof CR.myCredentials>>[number] | Awaited<ReturnType<typeof CR.credentialsFor>>[number]) => ({
    id: c.id,
    title: c.title,
    issuer: c.issuer,
    issuedOn: c.issued_on,
    expiresOn: c.expires_on ?? "",
    verifyUrl: c.verify_url ?? "",
    fileType: "file_type" in c ? c.file_type : "",
    status: "status" in c ? c.status : "approved",
    reviewReason: "review_reason" in c ? (c.review_reason ?? "") : "",
    recognised: c.recognised,
    createdAt: "created_at" in c ? iso(c.created_at) : "",
  });
  return {
    // ---- Endorsements ----
    async endorse(req, ctx) {
      const endorsee = parse(Uuid, req.endorseeId);
      const venture = parse(Uuid, req.ventureId);
      const items = parse(z.array(z.object({ skillId: z.string().max(40), evidenceId: z.string().max(40) })).max(20), req.items);
      const note = parse(Text(2000), req.note);
      return write(deps, ctx, W.EndorseRequestSchema, W.EndorseResponseSchema, req, async (tx) => {
        restrictedOf(ctx)();
        const given = await E.endorse(tx, meOf(ctx), endorsee, venture, items.map((i) => ({ skill: i.skillId, evidence: i.evidenceId || null })), note || null);
        return create(W.EndorseResponseSchema, { given });
      });
    },
    async hideEndorsement(req, ctx) {
      const id = parse(Uuid, req.endorsementId);
      return write(deps, ctx, W.HideEndorsementRequestSchema, W.HideEndorsementResponseSchema, req, async (tx) =>
        create(W.HideEndorsementResponseSchema, { hidden: await E.hideEndorsement(tx, meOf(ctx), id, req.hidden) }),
      );
    },
    async endorseOptions(req, ctx) {
      const venture = parse(Uuid, req.ventureId);
      const r = await sql.begin((tx) => E.endorseOptions(tx, meOf(ctx), venture));
      return create(W.EndorseOptionsResponseSchema, { monthLeft: r.monthLeft, teammatesJson: JSON.stringify(r.teammates) });
    },
    async endorsementsFor(req, ctx) {
      const rows = await E.endorsementsFor(sql, need(ctx), parse(Uuid, req.userId));
      return create(W.EndorsementsForResponseSchema, {
        endorsements: rows.map((r) => ({
          id: r.id,
          skillId: r.skill_id,
          skillName: r.skill_name,
          endorserId: r.endorser_id,
          endorserVisible: r.endorser_visible,
          ventureId: r.venture_id ?? "",
          ventureTitle: r.venture_title ?? "",
          note: r.note ?? "",
          hasEvidence: r.has_evidence,
          hidden: r.hidden,
          createdAt: iso(r.created_at),
          endorserKind: r.endorser_kind,
        })),
      });
    },

    // ---- Credentials ----
    async submitCredential(req, ctx) {
      const p = parse(
        z.object({ path: Text(120), title: Text(400), issuer: Text(400), issuedOn: Text(20), expiresOn: Text(20), verifyUrl: Text(1000) }),
        req,
      );
      const lookup = deps.files ?? CR.pathFileLookup;
      return write(deps, ctx, W.SubmitCredentialRequestSchema, W.SubmitCredentialResponseSchema, req, async (tx) => {
        restrictedOf(ctx)();
        const id = await CR.submitCredential(
          tx,
          meOf(ctx),
          { path: p.path, title: p.title, issuer: p.issuer, issued_on: p.issuedOn, expires_on: p.expiresOn || null, verify_url: p.verifyUrl || null },
          lookup,
        );
        return create(W.SubmitCredentialResponseSchema, { credentialId: id });
      });
    },
    async deleteCredential(req, ctx) {
      const id = parse(Uuid, req.credentialId);
      return write(deps, ctx, W.DeleteCredentialRequestSchema, W.DeleteCredentialResponseSchema, req, async (tx) => {
        await CR.deleteCredential(tx, meOf(ctx), id);
        return create(W.DeleteCredentialResponseSchema, {});
      });
    },
    async myCredentials(_req, ctx) {
      return create(W.MyCredentialsResponseSchema, { credentials: (await CR.myCredentials(sql, need(ctx))).map(credential) });
    },
    async credentialsFor(req, ctx) {
      return create(W.CredentialsForResponseSchema, { credentials: (await CR.credentialsFor(sql, need(ctx), parse(Uuid, req.userId))).map(credential) });
    },

    // ---- Web's own pages (W13) ----
    async githubLoginOf(req, ctx) {
      const me = need(ctx);
      return create(W.GithubLoginOfResponseSchema, { login: (await X.githubLoginOf(sql, me, parse(Uuid, req.userId))) ?? "" });
    },
    async claimedSkills(_req, ctx) {
      return create(W.ClaimedSkillsResponseSchema, { skillIds: await X.claimedSkills(sql, need(ctx)) });
    },
    async setClaimedSkills(req, ctx) {
      const me = need(ctx);
      const skillIds = parse(z.array(z.string().max(40)).max(20), req.skillIds);
      return write(deps, ctx, W.SetClaimedSkillsRequestSchema, W.SetClaimedSkillsResponseSchema, req, async (tx) =>
        create(W.SetClaimedSkillsResponseSchema, { skillIds: await X.setClaimedSkills(tx, me, skillIds) }),
      );
    },
    async myContributions(_req, ctx) {
      const r = await X.myContributions(sql, need(ctx));
      return create(W.MyContributionsResponseSchema, {
        ventureTitles: r.titles,
        contributions: r.rows.map((c) => ({
          id: c.id, ventureId: c.venture_id, userId: c.user_id, currentId: c.current_id, kind: c.kind, description: c.description,
          evidenceUrl: c.evidence_url ?? "", hours: c.hours === null ? 0 : Number(c.hours), source: c.source, commitSha: c.commit_sha ?? "",
          createdAt: iso(c.created_at), correctedAt: iso(c.corrected_at), confirmations: c.confirmations, verified: c.verified,
          beforeVenture: c.before_venture, skillIds: c.skill_ids, aiAgent: c.ai_agent ?? "", confirmedByMe: c.confirmed_by_me, byMember: c.by_member,
        })),
      });
    },
    async endorsementsGiven(_req, ctx) {
      const rows = await X.endorsementsGiven(sql, need(ctx));
      return create(W.EndorsementsGivenResponseSchema, {
        endorsements: rows.map((r) => ({ id: r.id, endorseeId: r.endorsee_id, skillId: r.skill_id, ventureId: r.venture_id, createdAt: iso(r.created_at) })),
      });
    },
    // ---- Staff: skills and accounts (W13) ----
    async opsSkills(_req, ctx) {
      await staff(ctx);
      return json(W.OpsSkillsResponseSchema, await X.opsSkills(sql));
    },
    async opsEditSkill(req, ctx) {
      const me = await staff(ctx);
      const p = parse(
        z.object({ action: z.enum(["add", "rename", "retire", "restore"]), id: z.string().min(1).max(40), name: z.string().max(80), category: z.string().max(20), parent: z.string().max(40), reason: z.string().max(600) }),
        { action: req.action, id: req.id, name: req.name, category: req.category, parent: req.parent, reason: req.reason },
      );
      return write(deps, ctx, W.OpsEditSkillRequestSchema, W.OpsEditSkillResponseSchema, req, async (tx) => {
        await X.editSkill(tx, me, { ...p, parent: p.parent || null });
        return create(W.OpsEditSkillResponseSchema, {});
      });
    },
    async opsRecomputeSkills(req, ctx) {
      const me = await staff(ctx);
      const userId = parse(Uuid, req.userId);
      return write(deps, ctx, W.OpsRecomputeSkillsRequestSchema, W.OpsRecomputeSkillsResponseSchema, req, async (tx) => {
        await X.opsRecomputeSkills(tx, me, userId, req.reason);
        return create(W.OpsRecomputeSkillsResponseSchema, {});
      });
    },
    async opsGithubResync(req, ctx) {
      const me = await staff(ctx);
      const userId = parse(Uuid, req.userId);
      return write(deps, ctx, W.OpsGithubResyncRequestSchema, W.OpsGithubResyncResponseSchema, req, async (tx) =>
        create(W.OpsGithubResyncResponseSchema, { queued: BigInt(await X.opsGithubResync(tx, me, userId, req.reason)) }),
      );
    },

    // ---- Staff ----
    async opsCredentialQueue(req, ctx) {
      const me = await staff(ctx);
      return json(W.OpsCredentialQueueResponseSchema, await CR.credentialQueue(sql, me, parse(z.enum(["pending", "reviewed"]), req.status || "pending")));
    },
    async opsCredentialCase(req, ctx) {
      const me = await staff(ctx);
      const c = await CR.credentialCase(sql, me, parse(Uuid, req.id));
      // The reviewer reads the file through work: a one-minute link from media (decisions 2026-12-03, W13).
      if (!c) return json(W.OpsCredentialCaseResponseSchema, null);
      const file_url = c.file_deleted || !deps.media.credentialLink ? null : await deps.media.credentialLink(c.file_path, from(ctx)).catch(() => null);
      return json(W.OpsCredentialCaseResponseSchema, { ...c, file_url });
    },
    async opsClaimCredential(req, ctx) {
      const me = await staff(ctx);
      const id = parse(Uuid, req.id);
      return write(deps, ctx, W.OpsClaimCredentialRequestSchema, W.OpsClaimCredentialResponseSchema, req, async (tx) => {
        await CR.claimCredential(tx, me, id, req.claim);
        return create(W.OpsClaimCredentialResponseSchema, { ok: true });
      });
    },
    async opsReviewCredential(req, ctx) {
      const me = await staff(ctx);
      const id = parse(Uuid, req.credentialId);
      const reason = parse(Text(4000), req.reason);
      const issuer = parse(Text(60), req.issuerId);
      return write(deps, ctx, W.OpsReviewCredentialRequestSchema, W.OpsReviewCredentialResponseSchema, req, async (tx) => {
        await CR.reviewCredential(tx, me, id, req.approve, reason, issuer || null);
        return create(W.OpsReviewCredentialResponseSchema, { ok: true });
      });
    },
    async opsReviewFlagQueue(_req, ctx) {
      const me = await staff(ctx);
      return json(W.OpsReviewFlagQueueResponseSchema, await RF.reviewFlagQueue(sql, me));
    },
    async opsReviewFlagCase(req, ctx) {
      const me = await staff(ctx);
      return json(W.OpsReviewFlagCaseResponseSchema, await RF.reviewFlagCase(sql, me, Number(parse(z.string().regex(/^\d{1,15}$/), req.id))));
    },
    async opsClaimReviewFlag(req, ctx) {
      const me = await staff(ctx);
      const id = Number(parse(z.string().regex(/^\d{1,15}$/), req.id));
      return write(deps, ctx, W.OpsClaimReviewFlagRequestSchema, W.OpsClaimReviewFlagResponseSchema, req, async (tx) => {
        await RF.claimReviewFlag(tx, me, id, req.claim);
        return create(W.OpsClaimReviewFlagResponseSchema, { ok: true });
      });
    },
    async opsResolveReviewFlag(req, ctx) {
      const me = await staff(ctx);
      const id = Number(parse(z.string().regex(/^\d{1,15}$/), req.flagId));
      const note = parse(Text(4000), req.note);
      return write(deps, ctx, W.OpsResolveReviewFlagRequestSchema, W.OpsResolveReviewFlagResponseSchema, req, async (tx) =>
        create(W.OpsResolveReviewFlagResponseSchema, { ok: await RF.resolveReviewFlag(tx, me, id, req.upheld, note) }),
      );
    },
  };
}
