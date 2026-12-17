import { create } from "@bufbuild/protobuf";
import type { ServiceImpl } from "@connectrpc/connect";
import * as W from "@skilient/contracts/work/v1/work_pb";
import { z } from "zod";
import type { ApiDeps } from "../deps";
import * as I from "../store/ideas";
import { iso, meOf, OptionalUuid, parse, restrictedOf, Uuid, write } from "./util";

const Status = z.enum(["open", "closed"]);
const Sort = z.enum(["", "top_week", "top_all", "new"]);
const opt = (s: string) => (s === "" ? null : s);

function summary(r: I.IdeaSummaryRow) {
  return {
    id: r.id,
    authorId: r.author_id,
    universityId: r.university_id,
    title: r.title,
    problem: r.problem,
    skillIds: r.skill_ids,
    teamSize: r.team_size,
    link: r.link ?? "",
    imagePath: r.image_path ?? "",
    status: r.status,
    score: r.score,
    myVote: r.my_vote,
    teamsCount: r.teams_count,
    commentsCount: r.comments_count,
    createdAt: iso(r.created_at),
  };
}

/** Global project ideas: create, status toggle, list, detail, votes, and 1-level comments. */
export function ideasApi(deps: ApiDeps): Partial<ServiceImpl<typeof W.WorkService>> {
  const { sql } = deps;
  return {
    async createIdea(req, ctx) {
      const p = parse(
        z.object({
          title: z.string().max(400),
          problem: z.string().max(4000),
          skillIds: z.array(z.string().max(40)).max(20),
          teamSize: z.number().int().min(0).max(6),
          link: z.string().max(600),
          imagePath: z.string().max(300),
        }),
        req,
      );
      return write(deps, ctx, W.CreateIdeaRequestSchema, W.CreateIdeaResponseSchema, req, async (tx) => {
        const id = await I.createIdea(
          tx,
          meOf(ctx),
          {
            title: p.title,
            problem: p.problem,
            skill_ids: p.skillIds,
            team_size: p.teamSize,
            link: opt(p.link),
            image_path: opt(p.imagePath),
          },
          restrictedOf(ctx),
        );
        return create(W.CreateIdeaResponseSchema, { ideaId: id });
      });
    },

    async updateIdeaStatus(req, ctx) {
      const ideaId = parse(Uuid, req.ideaId);
      const status = parse(Status, req.status);
      return write(deps, ctx, W.UpdateIdeaStatusRequestSchema, W.UpdateIdeaStatusResponseSchema, req, async (tx) => {
        await I.updateIdeaStatus(tx, meOf(ctx), ideaId, status);
        return create(W.UpdateIdeaStatusResponseSchema, {});
      });
    },

    async listIdeas(req, ctx) {
      const p = parse(
        z.object({
          sort: Sort,
          skillId: z.string().max(40),
          q: z.string().max(200),
          limit: z.number().int().min(0).max(100),
          offset: z.number().int().min(0).max(10_000),
        }),
        req,
      );
      const rows = await I.listIdeas(sql, meOf(ctx), {
        sort: p.sort,
        skillId: opt(p.skillId),
        q: opt(p.q),
        limit: p.limit,
        offset: p.offset,
      });
      return create(W.ListIdeasResponseSchema, { ideas: rows.map(summary) });
    },

    async getIdea(req, ctx) {
      const ideaId = parse(Uuid, req.ideaId);
      const detail = await I.getIdea(sql, meOf(ctx), ideaId);
      if (!detail) return create(W.GetIdeaResponseSchema, {});
      return create(W.GetIdeaResponseSchema, {
        idea: summary(detail.idea),
        comments: detail.comments.map((c) => ({
          id: c.id,
          ideaId: c.idea_id,
          authorId: c.author_id,
          parentId: c.parent_id ?? "",
          body: c.body,
          createdAt: iso(c.created_at),
        })),
        teams: detail.teams.map((t) => ({
          ventureId: t.venture_id,
          title: t.title,
          status: t.status,
        })),
      });
    },

    async voteIdea(req, ctx) {
      const ideaId = parse(Uuid, req.ideaId);
      const value = parse(z.number().int().min(-1).max(1), req.value);
      return write(deps, ctx, W.VoteIdeaRequestSchema, W.VoteIdeaResponseSchema, req, async (tx) => {
        const r = await I.voteIdea(tx, meOf(ctx), ideaId, value, restrictedOf(ctx));
        return create(W.VoteIdeaResponseSchema, { score: r.score, myVote: r.myVote });
      });
    },

    async addIdeaComment(req, ctx) {
      const ideaId = parse(Uuid, req.ideaId);
      const parentId = parse(OptionalUuid, req.parentId);
      const body = parse(z.string().max(2000), req.body);
      return write(deps, ctx, W.AddIdeaCommentRequestSchema, W.AddIdeaCommentResponseSchema, req, async (tx) => {
        const commentId = await I.addIdeaComment(tx, meOf(ctx), ideaId, opt(parentId), body, restrictedOf(ctx));
        return create(W.AddIdeaCommentResponseSchema, { commentId });
      });
    },

    async deleteIdeaComment(req, ctx) {
      const commentId = parse(Uuid, req.commentId);
      return write(deps, ctx, W.DeleteIdeaCommentRequestSchema, W.DeleteIdeaCommentResponseSchema, req, async (tx) => {
        await I.deleteIdeaComment(tx, meOf(ctx), commentId);
        return create(W.DeleteIdeaCommentResponseSchema, {});
      });
    },
  };
}
