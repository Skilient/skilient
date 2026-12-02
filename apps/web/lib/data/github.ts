import "server-only";

import { work } from "@/lib/services/work";

type SyncStatus = "queued" | "running" | "done" | "failed" | "cancelled";
type RepoKind = "owned" | "collaborator" | "fork" | "template";

export interface GithubSync {
  status: SyncStatus;
  stage: string | null;
  reposTotal: number;
  reposDone: number;
  commitsAnalysed: number;
  skillsFound: number;
  createdAt: string;
  finishedAt: string | null;
}

export interface GithubRepoRow {
  repoId: number;
  fullName: string;
  private: boolean;
  kind: RepoKind | null;
  excluded: boolean;
}

export interface GithubOverview {
  account: { login: string; connectedAt: string; revoked: boolean } | null;
  sync: GithubSync | null;
  repos: GithubRepoRow[];
}

/** The signed-in student's own GitHub connection, sync and repositories, from work's GithubOverview. */
export async function getGithubOverview(_userId?: string, withRepos = true): Promise<GithubOverview> {
  const r = await (await work()).githubOverview({ withRepos });
  return {
    account: r.connected || r.login ? { login: r.login, connectedAt: r.connectedAt, revoked: Boolean(r.revokedAt) } : null,
    sync: r.sync
      ? {
          status: r.sync.status as SyncStatus,
          stage: r.sync.stage || null,
          reposTotal: r.sync.reposTotal,
          reposDone: r.sync.reposDone,
          commitsAnalysed: r.sync.commitsAnalysed,
          skillsFound: r.sync.skillsFound,
          createdAt: r.sync.createdAt,
          finishedAt: r.sync.finishedAt || null,
        }
      : null,
    repos: r.repos
      .map((x) => ({ repoId: Number(x.repoId), fullName: x.fullName, private: x.private, kind: (x.kind || null) as RepoKind | null, excluded: x.excluded }))
      .sort((a, b) => a.fullName.localeCompare(b.fullName)),
  };
}

/** Messages for the `?github=` outcome the callback redirects with. */
export const GITHUB_OUTCOMES: Record<string, { tone: "success" | "error"; message: string }> = {
  linked: { tone: "success", message: "GitHub connected. We're reading your repositories now." },
  clash: {
    tone: "error",
    message:
      "That GitHub account is already linked to another Skilient account. We've flagged it for our trust team; if it's yours, contact support.",
  },
  other_account: {
    tone: "error",
    message: "You signed in to a different GitHub account. Disconnect the current one first, then connect the other.",
  },
  denied: { tone: "error", message: "GitHub wasn't connected: the request was cancelled on GitHub." },
  state: { tone: "error", message: "That GitHub link expired or was opened in another account. Start again below." },
  expired: { tone: "error", message: "That GitHub link expired. Start again below." },
  rate_limited: { tone: "error", message: "Too many attempts. Try again in an hour." },
  failed: { tone: "error", message: "Couldn't connect GitHub. Try again in a minute." },
};
