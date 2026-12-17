import "server-only";

import type { IdeaSummary } from "@skilient/contracts/work/v1/work_pb";
import { cardsFor } from "@/lib/data/person-cards";
import { shortTime } from "@/lib/format/time";
import { people } from "@/lib/services/people";
import { work } from "@/lib/services/work";

export type IdeaSort = "top_week" | "top_all" | "new";

export interface Idea {
  id: string;
  authorId: string;
  authorName: string;
  authorUsername: string | null;
  authorLine: string;
  university: string;
  title: string;
  brief: string;
  problem: string;
  teamSize: number;
  link: string | null;
  status: "open" | "closed";
  isOpen: boolean;
  score: number;
  myVote: -1 | 0 | 1;
  teams: number;
  commentsCount: number;
  createdAt: string;
  timeLabel: string;
  skills: { id: string; name: string }[];
}

export interface IdeaCommentView {
  id: string;
  ideaId: string;
  authorId: string;
  authorName: string;
  authorUsername: string | null;
  parentId: string | null;
  body: string;
  createdAt: string;
  timeLabel: string;
}

export interface IdeaDetailView extends Idea {
  comments: IdeaCommentView[];
  ventures: { ventureId: string; title: string; status: string }[];
}

async function hydrateIdeas(rows: readonly IdeaSummary[]): Promise<Idea[]> {
  if (!rows.length) return [];
  const authorIds = [...new Set(rows.map((r) => r.authorId).filter(Boolean))];
  const skillIds = [...new Set(rows.flatMap((r) => r.skillIds))];
  const [cards, unis, skillsRes] = await Promise.all([
    cardsFor(authorIds),
    (await people()).listUniversities({}).catch(() => ({ universities: [] })),
    skillIds.length ? (await work()).skillCatalogue({ skillIds }) : Promise.resolve({ skills: [] }),
  ]);
  const uniNames = new Map(unis.universities.map((u) => [u.id, u.name]));
  const skillMap = new Map(skillsRes.skills.map((s) => [s.id, s.name]));

  return rows.map((r) => {
    const card = cards.get(r.authorId);
    const uni = uniNames.get(r.universityId) ?? "";
    return {
      id: r.id,
      authorId: r.authorId,
      authorName: card?.name ?? "A Skilient student",
      authorUsername: card?.username ?? null,
      authorLine: uni || "Student",
      university: uni,
      title: r.title,
      brief: r.problem,
      problem: r.problem,
      teamSize: r.teamSize || 4,
      link: r.link || null,
      status: r.status === "closed" ? "closed" : "open",
      isOpen: r.status !== "closed",
      score: r.score,
      myVote: r.myVote === 1 ? 1 : r.myVote === -1 ? -1 : 0,
      teams: r.teamsCount,
      commentsCount: r.commentsCount,
      createdAt: r.createdAt,
      timeLabel: r.createdAt ? shortTime(r.createdAt) : "",
      skills: r.skillIds.filter((id) => skillMap.has(id)).map((id) => ({ id, name: skillMap.get(id)! })),
    };
  });
}

export async function getIdeas(opts: { sort?: IdeaSort; skill?: string; q?: string; limit?: number; offset?: number } = {}): Promise<Idea[]> {
  const res = await (await work()).listIdeas({
    sort: opts.sort ?? "top_week",
    skillId: opts.skill ?? "",
    q: opts.q ?? "",
    limit: opts.limit ?? 50,
    offset: opts.offset ?? 0,
  });
  return hydrateIdeas(res.ideas);
}

export async function getIdea(id: string): Promise<IdeaDetailView | null> {
  if (!/^[0-9a-f-]{36}$/.test(id)) return null;
  const res = await (await work()).getIdea({ ideaId: id }).catch(() => null);
  if (!res?.idea) return null;
  const [hydrated] = await hydrateIdeas([res.idea]);
  if (!hydrated) return null;
  const commentAuthorIds = [...new Set(res.comments.map((c) => c.authorId).filter(Boolean))];
  const cards = commentAuthorIds.length ? await cardsFor(commentAuthorIds) : new Map();
  return {
    ...hydrated,
    comments: res.comments.map((c) => {
      const card = cards.get(c.authorId);
      return {
        id: c.id,
        ideaId: c.ideaId,
        authorId: c.authorId,
        authorName: card?.name ?? "A Skilient student",
        authorUsername: card?.username ?? null,
        parentId: c.parentId || null,
        body: c.body,
        createdAt: c.createdAt,
        timeLabel: c.createdAt ? shortTime(c.createdAt) : "",
      };
    }),
    ventures: res.teams.map((t) => ({ ventureId: t.ventureId, title: t.title, status: t.status })),
  };
}
