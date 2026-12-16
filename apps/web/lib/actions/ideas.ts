"use server";

import { z } from "zod";
import { actionContext } from "@/lib/actions/context";
import { fail, type ActionResult } from "@/lib/actions/result";
import { createVenture, type CreateVentureInput } from "@/lib/actions/ventures";
import { serviceAction } from "@/lib/services/action";
import { work } from "@/lib/services/work";

const uuid = z.uuid();
const skillIdsSchema = z.array(z.string().regex(/^[a-z0-9][a-z0-9-]{0,39}$/)).max(10);
const httpsUrl = z
  .string()
  .trim()
  .max(500)
  .refine((v) => v === "" || /^https:\/\/[^\s]+$/.test(v), "Use a full https:// link.");

/** Starts a venture linked to a global project idea (December 2026 rework, part 4). */
export async function startVentureFromIdea(ideaId: string, input: CreateVentureInput): Promise<ActionResult<{ id: string }>> {
  if (!uuid.safeParse(ideaId).success) return fail("invalid_input", "That project idea doesn't exist.");
  return createVenture({ ...input, ideaId });
}

export async function createIdeaAction(input: {
  title: string;
  problem: string;
  skillIds: string[];
  teamSize: number;
  link?: string;
}): Promise<ActionResult<{ id: string }>> {
  const ctx = await actionContext("ideas.create");
  const parsed = z
    .object({
      title: z.string().trim().min(3, "Give your idea a title (3 to 120 characters).").max(120, "Keep the title under 120 characters."),
      problem: z.string().trim().min(10, "Describe the problem in at least 10 characters.").max(2000, "Keep the problem under 2,000 characters."),
      skillIds: skillIdsSchema,
      teamSize: z.number().int().min(2, "Team size is 2 to 6.").max(6, "Team size is 2 to 6."),
      link: httpsUrl.optional().default(""),
    })
    .safeParse(input);
  if (!parsed.success) {
    ctx.done("refused", { error_code: "invalid_input" });
    return fail("invalid_input", parsed.error.issues[0]?.message ?? "Check your idea details.");
  }
  return serviceAction(
    ctx,
    async () => {
      const r = await (await work()).createIdea({
        title: parsed.data.title,
        problem: parsed.data.problem,
        skillIds: parsed.data.skillIds,
        teamSize: parsed.data.teamSize,
        link: parsed.data.link,
        imagePath: "",
      });
      return { id: r.ideaId };
    },
    { revalidate: ["/ideas", "/explore", "/openings"] },
  );
}

export async function updateIdeaStatusAction(ideaId: string, status: "open" | "closed"): Promise<ActionResult> {
  const ctx = await actionContext("ideas.status");
  const parsed = z.object({ ideaId: uuid, status: z.enum(["open", "closed"]) }).safeParse({ ideaId, status });
  if (!parsed.success) {
    ctx.done("refused", { error_code: "invalid_input" });
    return fail("invalid_input", "Invalid idea status.");
  }
  return serviceAction(
    ctx,
    async () => {
      await (await work()).updateIdeaStatus(parsed.data);
      return null;
    },
    { revalidate: ["/ideas", `/ideas/${ideaId}`, "/explore", "/openings"] },
  );
}

export async function voteIdeaAction(ideaId: string, value: -1 | 0 | 1): Promise<ActionResult<{ score: number; myVote: -1 | 0 | 1 }>> {
  const ctx = await actionContext("ideas.vote");
  const parsed = z.object({ ideaId: uuid, value: z.union([z.literal(-1), z.literal(0), z.literal(1)]) }).safeParse({ ideaId, value });
  if (!parsed.success) {
    ctx.done("refused", { error_code: "invalid_input" });
    return fail("invalid_input", "Invalid vote.");
  }
  return serviceAction(ctx, async () => {
    const r = await (await work()).voteIdea(parsed.data);
    return { score: r.score, myVote: r.myVote === 1 ? 1 : r.myVote === -1 ? -1 : 0 };
  });
}

export async function addIdeaCommentAction(input: { ideaId: string; body: string; parentId?: string }): Promise<ActionResult<{ commentId: string }>> {
  const ctx = await actionContext("ideas.comment_add");
  const parsed = z
    .object({
      ideaId: uuid,
      body: z.string().trim().min(1, "Write a comment.").max(1000, "Comments are up to 1,000 characters."),
      parentId: z.union([z.literal(""), uuid]).optional().default(""),
    })
    .safeParse(input);
  if (!parsed.success) {
    ctx.done("refused", { error_code: "invalid_input" });
    return fail("invalid_input", parsed.error.issues[0]?.message ?? "Check your comment.");
  }
  return serviceAction(
    ctx,
    async () => {
      const r = await (await work()).addIdeaComment(parsed.data);
      return { commentId: r.commentId };
    },
    { revalidate: [`/ideas/${parsed.data.ideaId}`] },
  );
}

export async function deleteIdeaCommentAction(commentId: string, ideaId: string): Promise<ActionResult> {
  const ctx = await actionContext("ideas.comment_delete");
  if (!uuid.safeParse(commentId).success) {
    ctx.done("refused", { error_code: "invalid_input" });
    return fail("invalid_input", "Invalid comment.");
  }
  return serviceAction(
    ctx,
    async () => {
      await (await work()).deleteIdeaComment({ commentId });
      return null;
    },
    { revalidate: [`/ideas/${ideaId}`] },
  );
}
