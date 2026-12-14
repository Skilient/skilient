import "server-only";

import type { Audience, Difficulty } from "@/lib/ideas/constants";

/**
 * Project ideas. They came from the faculty portal, which was removed (December 2026 rework, part 1); part 4 lets any
 * student post one (docs/scope-2026-12-rework.md, section 6). Until then no service owns ideas and every read is empty.
 */
export interface Idea {
  id: string;
  authorName: string;
  authorLine: string;
  university: string;
  title: string;
  brief: string;
  difficulty: Difficulty;
  teamSize: number;
  durationWeeks: number;
  deliverables: string;
  maxTeams: number;
  deadline: string | null;
  deadlineLabel: string | null;
  audience: Audience;
  status: "open" | "closed";
  teams: number;
  isOpen: boolean;
  skills: { id: string; name: string }[];
}

export async function getIdeas(...args: unknown[]): Promise<Idea[]> {
  void args;
  return [];
}

export async function getIdea(...args: unknown[]): Promise<Idea | null> {
  void args;
  return null;
}
