import { rateLimit, uuidv7 } from "@skilient/platform";
import { containsPattern } from "../domain/text";
import { refused } from "../refusals";
import { blockedWith, requireUser, validSkillIds, type Db, type Tx } from "./db";

/**
 * Global project ideas (December 2026 rework, Part 4; scope §6, Ahmed Q22-Q25 & Q40).
 *
 * Reddit-style votes (+1 / -1) live only here on project ideas: they NEVER feed ranking,
 * the main feed, Openings ordering, or anything paid (deliberate exception, scope §6 & §11).
 */

export const IDEA_TITLE_MIN = 3;
export const IDEA_TITLE_MAX = 120;
export const IDEA_PROBLEM_MIN = 10;
export const IDEA_PROBLEM_MAX = 2000;
export const IDEA_TEAM_SIZE_MIN = 2;
export const IDEA_TEAM_SIZE_MAX = 6;
export const IDEA_DEFAULT_TEAM_SIZE = 4;
export const IDEA_MAX_SKILLS = 10;
export const IDEA_LINK_MAX = 500;
export const IDEA_IMAGE_PATH_MAX = 200;
export const IDEA_WEEKLY_LIMIT = 3;
export const IDEA_COMMENT_MIN = 1;
export const IDEA_COMMENT_MAX = 1000;
export const IDEA_COLLAPSE_THRESHOLD = -5;
export const WEEK_MS = 7 * 24 * 60 * 60 * 1000;

export type IdeaSort = "top_week" | "top_all" | "new";
export type IdeaStatus = "open" | "closed";

export interface NewIdeaInput {
  title: string;
  problem: string;
  skill_ids: readonly string[];
  team_size: number;
  link: string | null;
  image_path: string | null;
}

export interface ValidatedIdeaInput {
  title: string;
  problem: string;
  skill_ids: string[];
  team_size: number;
  link: string | null;
  image_path: string | null;
}

export interface IdeaSummaryRow {
  id: string;
  author_id: string;
  university_id: string;
  title: string;
  problem: string;
  skill_ids: string[];
  team_size: number;
  link: string | null;
  image_path: string | null;
  status: string;
  score: number;
  my_vote: number;
  teams_count: number;
  comments_count: number;
  created_at: Date;
}

export interface IdeaCommentRow {
  id: string;
  idea_id: string;
  author_id: string;
  parent_id: string | null;
  body: string;
  created_at: Date;
}

export interface IdeaTeamRow {
  venture_id: string;
  title: string;
  status: string;
}

export interface IdeaDetail {
  idea: IdeaSummaryRow;
  comments: IdeaCommentRow[];
  teams: IdeaTeamRow[];
}

// ---------------------------------------------------------------------------
// Pure helpers (unit-tested without Postgres)
// ---------------------------------------------------------------------------

/** Normalises the sort parameter; empty defaults to `top_week` (Ahmed Q40). */
export function normalizeIdeaSort(sort: string | null | undefined): IdeaSort {
  if (sort === "top_all" || sort === "new" || sort === "top_week") return sort;
  if (!sort) return "top_week";
  throw refused("invalid_input");
}

/** Whether a heavily-downvoted idea should collapse by default in listings. */
export function isIdeaCollapsed(score: number): boolean {
  return score <= IDEA_COLLAPSE_THRESHOLD;
}

/** Validates and normalises fields for creating a project idea. */
export function validateIdeaInput(input: NewIdeaInput): ValidatedIdeaInput {
  const title = input.title.trim();
  const titleLen = [...title].length;
  if (titleLen < IDEA_TITLE_MIN || titleLen > IDEA_TITLE_MAX) throw refused("invalid_input");

  const problem = input.problem.trim();
  const problemLen = [...problem].length;
  if (problemLen < IDEA_PROBLEM_MIN || problemLen > IDEA_PROBLEM_MAX) throw refused("invalid_input");

  const teamSize = input.team_size === 0 ? IDEA_DEFAULT_TEAM_SIZE : input.team_size;
  if (!Number.isInteger(teamSize) || teamSize < IDEA_TEAM_SIZE_MIN || teamSize > IDEA_TEAM_SIZE_MAX) {
    throw refused("invalid_input");
  }

  const rawLink = input.link === null ? "" : input.link.trim();
  const link = rawLink === "" ? null : rawLink;
  if (link !== null && (!/^https:\/\//.test(link) || [...link].length > IDEA_LINK_MAX)) {
    throw refused("invalid_input");
  }

  const rawImage = input.image_path === null ? "" : input.image_path.trim();
  const image_path = rawImage === "" ? null : rawImage;
  if (image_path !== null && [...image_path].length > IDEA_IMAGE_PATH_MAX) {
    throw refused("invalid_input");
  }

  const distinctSkills = [...new Set(input.skill_ids.map((s) => s.trim()).filter(Boolean))].sort();
  if (distinctSkills.length > IDEA_MAX_SKILLS) throw refused("invalid_input");

  return { title, problem, skill_ids: distinctSkills, team_size: teamSize, link, image_path };
}

/** Validates a comment or reply body. */
export function validateCommentBody(body: string): string {
  const trimmed = body.trim();
  const len = [...trimmed].length;
  if (len < IDEA_COMMENT_MIN || len > IDEA_COMMENT_MAX) throw refused("invalid_input");
  return trimmed;
}

/** Validates vote values: -1 (down), 0 (clear), 1 (up). */
export function validateVoteValue(value: number): -1 | 0 | 1 {
  if (value !== -1 && value !== 0 && value !== 1) throw refused("invalid_input");
  return value;
}

/** Pure comparator matching the SQL `listIdeas` sort modes (used in unit tests). */
export function compareIdeas<T extends { id: string; score: number; created_at: Date }>(
  a: T,
  b: T,
  sort: IdeaSort,
  nowMs: number,
): number {
  if (sort === "new") {
    return b.created_at.getTime() - a.created_at.getTime() || b.id.localeCompare(a.id);
  }
  if (sort === "top_week") {
    const cutoff = nowMs - WEEK_MS;
    const aRecent = a.created_at.getTime() >= cutoff ? 1 : 0;
    const bRecent = b.created_at.getTime() >= cutoff ? 1 : 0;
    if (aRecent !== bRecent) return bRecent - aRecent;
  }
  return b.score - a.score || b.created_at.getTime() - a.created_at.getTime() || b.id.localeCompare(a.id);
}

/** Pure permission helper: only the comment author or idea author may delete a comment. */
export function canDeleteIdeaComment(viewerId: string, commentAuthorId: string, ideaAuthorId: string): boolean {
  return viewerId === commentAuthorId || viewerId === ideaAuthorId;
}

// ---------------------------------------------------------------------------
// Database operations
// ---------------------------------------------------------------------------

/** Requires an onboarded verified student (`role = 'student'`, `status in ('active', 'graduate')`, `university_id is not null`). */
async function requireVerifiedStudent(db: Db, me: string | null): Promise<{ id: string; university_id: string; status: string }> {
  if (!me) throw refused("not_signed_in");
  const [m] = await db<{ role: string; university_id: string | null; status: string | null; onboarding_complete: boolean }[]>`
    select role, university_id::text, status, onboarding_complete from work.members where user_id = ${me}`;
  if (!m || !m.onboarding_complete) throw refused("finish_onboarding");
  if (m.role !== "student" || !m.university_id || (m.status !== "active" && m.status !== "graduate")) {
    throw refused("students_only_ideas");
  }
  return { id: me, university_id: m.university_id, status: m.status };
}

/** Requires an onboarded student to cast or clear a vote. */
async function requireOnboardedStudent(db: Db, me: string | null): Promise<string> {
  if (!me) throw refused("not_signed_in");
  const [m] = await db<{ role: string; onboarding_complete: boolean }[]>`
    select role, onboarding_complete from work.members where user_id = ${me}`;
  if (!m || !m.onboarding_complete) throw refused("finish_onboarding");
  if (m.role !== "student") throw refused("students_only_ideas");
  return me;
}

/** `CreateIdea`: any onboarded verified student posts a global project idea (up to 3 per 7 days). */
export async function createIdea(
  tx: Tx,
  me: string | null,
  input: NewIdeaInput,
  restricted: () => void,
): Promise<string> {
  const student = await requireVerifiedStudent(tx, me);
  restricted();
  const v = validateIdeaInput(input);
  const skills = await validSkillIds(tx, v.skill_ids);

  const [recent] = await tx<{ n: number }[]>`
    select count(*)::int as n from work.ideas
     where author_id = ${student.id} and created_at >= now() - interval '7 days'`;
  if (recent!.n >= IDEA_WEEKLY_LIMIT) throw refused("idea_weekly_limit");

  const id = uuidv7();
  await tx`
    insert into work.ideas (id, author_id, university_id, title, problem, skill_ids, team_size, link, image_path)
    values (${id}, ${student.id}, ${student.university_id}, ${v.title}, ${v.problem}, ${skills}::text[], ${v.team_size}, ${v.link}, ${v.image_path})`;
  return id;
}

/** `UpdateIdeaStatus`: author only switches an idea between `open` and `closed`. */
export async function updateIdeaStatus(tx: Tx, me: string | null, ideaId: string, status: IdeaStatus): Promise<void> {
  if (!me) throw refused("not_signed_in");
  if (status !== "open" && status !== "closed") throw refused("invalid_input");
  const [row] = await tx<{ author_id: string; removed_at: Date | null }[]>`
    select author_id::text, removed_at from work.ideas where id = ${ideaId} for update`;
  if (!row || row.removed_at !== null) throw refused("idea_not_found");
  if (row.author_id !== me) throw refused("idea_author_only");
  await tx`update work.ideas set status = ${status}, updated_at = now() where id = ${ideaId}`;
}

const ideaSummaryColumns = (db: Db, me: string) => db`
  i.id::text, i.author_id::text, i.university_id::text, i.title, i.problem, i.skill_ids, i.team_size,
  i.link, i.image_path, i.status,
  coalesce((select sum(v.value)::int from work.idea_votes v where v.idea_id = i.id), 0) as score,
  coalesce((select v.value::int from work.idea_votes v where v.idea_id = i.id and v.user_id = ${me}::uuid), 0) as my_vote,
  (select count(*)::int from work.ventures vt where vt.idea_id = i.id and vt.visibility <> 'unlisted') as teams_count,
  (select count(*)::int from work.idea_comments c where c.idea_id = i.id and c.deleted_at is null) as comments_count,
  i.created_at`;

/** `ListIdeas`: global list of project ideas across every university (signed-in users only). */
export async function listIdeas(
  db: Db,
  me: string | null,
  f: { sort?: string; skillId?: string | null; q?: string | null; limit?: number; offset?: number },
): Promise<IdeaSummaryRow[]> {
  if (!me) throw refused("not_signed_in");
  const sort = normalizeIdeaSort(f.sort);
  const skillId = f.skillId?.trim() || null;
  const q = f.q?.trim() || "";
  const like = q ? containsPattern(q) : null;
  const limit = Math.min(Math.max(f.limit || 20, 1), 50);
  const offset = Math.min(Math.max(f.offset || 0, 0), 500);

  const order =
    sort === "new"
      ? db`i.created_at desc, i.id desc`
      : sort === "top_all"
        ? db`score desc, i.created_at desc, i.id desc`
        : db`(i.created_at >= now() - interval '7 days') desc, score desc, i.created_at desc, i.id desc`;

  return db<IdeaSummaryRow[]>`
    select ${ideaSummaryColumns(db, me)}
      from work.ideas i
     where i.removed_at is null
       and not ${blockedWith(db, me, "i.author_id")}
       and (${skillId}::text is null or ${skillId} = any(i.skill_ids))
       and (${like}::text is null or i.title ilike ${like} or i.problem ilike ${like})
     order by ${order}
     limit ${limit} offset ${offset}`;
}

/** `GetIdea`: one idea with its non-deleted comments (excluding blocked authors) and non-unlisted teams started from it. */
export async function getIdea(db: Db, me: string | null, ideaId: string): Promise<IdeaDetail | null> {
  if (!me) throw refused("not_signed_in");
  const [idea] = await db<IdeaSummaryRow[]>`
    select ${ideaSummaryColumns(db, me)}
      from work.ideas i
     where i.id = ${ideaId} and i.removed_at is null and not ${blockedWith(db, me, "i.author_id")}`;
  if (!idea) return null;

  const [comments, teams] = await Promise.all([
    db<IdeaCommentRow[]>`
      select c.id::text, c.idea_id::text, c.author_id::text, c.parent_id::text, c.body, c.created_at
        from work.idea_comments c
       where c.idea_id = ${ideaId} and c.deleted_at is null and not ${blockedWith(db, me, "c.author_id")}
       order by c.created_at asc, c.id asc`,
    db<IdeaTeamRow[]>`
      select v.id::text as venture_id, v.title, v.status
        from work.ventures v
       where v.idea_id = ${ideaId} and v.visibility <> 'unlisted' and not ${blockedWith(db, me, "v.owner_id")}
       order by v.created_at desc, v.id desc`,
  ]);
  return { idea, comments, teams };
}

/** `VoteIdea`: up (+1), down (-1), or clear (0) vote; never on own idea; rate-limited 60/min. */
export async function voteIdea(
  tx: Tx,
  me: string | null,
  ideaId: string,
  rawValue: number,
  restricted: () => void,
): Promise<{ score: number; myVote: number }> {
  const userId = await requireOnboardedStudent(tx, me);
  const value = validateVoteValue(rawValue);

  const [idea] = await tx<{ id: string; author_id: string }[]>`
    select i.id::text, i.author_id::text from work.ideas i
     where i.id = ${ideaId} and i.removed_at is null and not ${blockedWith(tx, userId, "i.author_id")}`;
  if (!idea) throw refused("idea_not_found");
  if (idea.author_id === userId) throw refused("vote_own_idea");

  if (!(await rateLimit(tx, `idea_vote:${userId}`, 60, 60))) throw refused("rate_limited");

  if (value === 0) {
    await tx`delete from work.idea_votes where idea_id = ${ideaId} and user_id = ${userId}`;
  } else {
    restricted();
    await tx`
      insert into work.idea_votes (idea_id, user_id, value)
      values (${ideaId}, ${userId}, ${value})
      on conflict (idea_id, user_id) do update set value = excluded.value, updated_at = now()`;
  }

  const [agg] = await tx<{ score: number }[]>`
    select coalesce(sum(value), 0)::int as score from work.idea_votes where idea_id = ${ideaId}`;
  return { score: agg!.score, myVote: value };
}

/** `AddIdeaComment`: post a question or 1-level reply on an idea (10s cooldown). */
export async function addIdeaComment(
  tx: Tx,
  me: string | null,
  ideaId: string,
  parentId: string | null,
  body: string,
  restricted: () => void,
): Promise<string> {
  const user = await requireUser(tx, me);
  restricted();
  const trimmed = validateCommentBody(body);

  if (!(await rateLimit(tx, `idea_comment:${user.id}`, 1, 10))) throw refused("comment_rate_limited");

  const [idea] = await tx<{ id: string }[]>`
    select i.id::text from work.ideas i
     where i.id = ${ideaId} and i.removed_at is null and not ${blockedWith(tx, user.id, "i.author_id")}`;
  if (!idea) throw refused("idea_not_found");

  if (parentId) {
    const [parent] = await tx<{ idea_id: string; parent_id: string | null; deleted_at: Date | null }[]>`
      select idea_id::text, parent_id::text, deleted_at from work.idea_comments where id = ${parentId}`;
    if (!parent || parent.idea_id !== ideaId || parent.deleted_at !== null) throw refused("comment_not_found");
    if (parent.parent_id !== null) throw refused("reply_depth");
  }

  const id = uuidv7();
  await tx`
    insert into work.idea_comments (id, idea_id, author_id, parent_id, body)
    values (${id}, ${ideaId}, ${user.id}, ${parentId}, ${trimmed})`;
  return id;
}

/** `DeleteIdeaComment`: comment author or idea author soft-deletes and blanks a comment. */
export async function deleteIdeaComment(tx: Tx, me: string | null, commentId: string): Promise<void> {
  if (!me) throw refused("not_signed_in");
  const [c] = await tx<{ author_id: string; deleted_at: Date | null; idea_author_id: string }[]>`
    select c.author_id::text, c.deleted_at, i.author_id::text as idea_author_id
      from work.idea_comments c join work.ideas i on i.id = c.idea_id
     where c.id = ${commentId} for update of c`;
  if (!c || c.deleted_at !== null) throw refused("comment_not_found");
  if (!canDeleteIdeaComment(me, c.author_id, c.idea_author_id)) throw refused("comment_delete_refused");
  await tx`update work.idea_comments set deleted_at = now(), body = '' where id = ${commentId}`;
}
