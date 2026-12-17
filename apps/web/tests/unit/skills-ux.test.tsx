// @vitest-environment jsdom
import { cleanup, fireEvent, render, screen, waitFor } from "@testing-library/react";
import { afterEach, describe, expect, it, vi } from "vitest";
import type { GithubRepoRow } from "@/lib/data/github";
import type { ProfileSkill } from "@/lib/data/skills";

if (typeof globalThis.ResizeObserver === "undefined") {
  globalThis.ResizeObserver = class ResizeObserver {
    observe() {}
    unobserve() {}
    disconnect() {}
  };
}

const setRepoExcluded = vi.fn();

vi.mock("next/navigation", () => ({
  useRouter: () => ({ push: vi.fn(), refresh: vi.fn() }),
}));

vi.mock("@/lib/actions/github", () => ({
  setRepoExcluded: (...args: unknown[]) => setRepoExcluded(...args),
}));

vi.mock("@/lib/actions/skills", () => ({
  loadSkillEvidence: vi.fn().mockResolvedValue({ ok: true, data: { commits: [], excluded: [], prs: [], contributions: [], endorsements: [] } }),
}));

import { RepoList } from "@/components/github/repo-list";
import { SkillList } from "@/components/skills/skill-list";
import { recordEntryTitle } from "@/lib/record/constants";
import { LEVELS } from "@/lib/skills/levels";

afterEach(() => {
  cleanup();
  vi.clearAllMocks();
});

describe("UX-130: Skill drawer level rules person consistency", () => {
  it("uses second person consistently in ownRule and renders ownRule in owner drawer", () => {
    for (const lvl of [1, 2, 3, 4] as const) {
      expect(LEVELS[lvl].ownRule).toMatch(/\byou(?:r|rs)?\b/i);
      expect(LEVELS[lvl].ownRule).not.toMatch(/\b(?:they|their)\b/i);
    }

    const skill: ProfileSkill = {
      id: "typescript",
      name: "TypeScript",
      category: "language",
      level: 2,
      peerVerified: false,
      lastUsedAt: "2026-12-04T10:00:00.000Z",
      lastUsedLabel: "2 days ago",
      stats: { activeDays: 5, lines: 420, hits: 0, repos: 2, aiLines: 0 },
    };

    render(<SkillList skills={[skill]} isOwner ownerName="Ayesha" />);
    fireEvent.click(screen.getByRole("button", { name: /TypeScript/i }));

    expect(screen.getByText(LEVELS[1].ownRule)).toBeInTheDocument();
    expect(screen.getByText(LEVELS[2].ownRule)).toBeInTheDocument();
    expect(screen.queryByText(/repository they own/i)).not.toBeInTheDocument();
  });
});

describe("UX-092: RepoList confirm dialog before excluding", () => {
  const repos: GithubRepoRow[] = [
    { repoId: 101, fullName: "ayesha/api-server", private: false, kind: "owned", excluded: false },
    { repoId: 102, fullName: "ayesha/old-demo", private: true, kind: "owned", excluded: true },
  ];

  it("opens ConfirmDialog before excluding a repo and cancels cleanly without calling server action", async () => {
    setRepoExcluded.mockResolvedValue({ ok: true, data: null });
    render(<RepoList repos={repos} />);

    const activeSwitch = screen.getByRole("switch", { name: "ayesha/api-server" });
    expect(activeSwitch).toHaveAttribute("aria-checked", "true");

    fireEvent.click(activeSwitch);
    const dialog = screen.getByTestId("exclude-repo-dialog");
    expect(dialog).toBeInTheDocument();
    expect(dialog).toHaveTextContent(
      "Excluding ayesha/api-server removes its commits from your verified skills and may lower or remove skills proved only by this repo.",
    );
    expect(setRepoExcluded).not.toHaveBeenCalled();

    // Cancel keeps switch checked
    fireEvent.click(screen.getByTestId("confirm-dialog-cancel"));
    expect(activeSwitch).toHaveAttribute("aria-checked", "true");
    expect(setRepoExcluded).not.toHaveBeenCalled();

    // Re-open and confirm calls setRepoExcluded
    fireEvent.click(activeSwitch);
    fireEvent.click(screen.getByTestId("confirm-dialog-confirm"));
    await waitFor(() => expect(setRepoExcluded).toHaveBeenCalledTimes(1));
    const fd = setRepoExcluded.mock.calls[0][0] as FormData;
    expect(fd.get("repoId")).toBe("101");
    expect(fd.get("excluded")).toBe("true");
  });

  it("re-includes an excluded repo immediately without confirmation", async () => {
    setRepoExcluded.mockResolvedValue({ ok: true, data: null });
    render(<RepoList repos={repos} />);

    const excludedSwitch = screen.getByRole("switch", { name: "ayesha/old-demo" });
    fireEvent.click(excludedSwitch);
    await waitFor(() => expect(setRepoExcluded).toHaveBeenCalledTimes(1));
    expect(screen.queryByTestId("exclude-repo-dialog")).not.toBeInTheDocument();
  });
});

describe("UX-132: recordEntryTitle avoids duplicate kind prefix", () => {
  it("prefixes an entry's title with its kind once", () => {
    expect(recordEntryTitle("attended", "Spring Hackathon")).toBe("Attended: Spring Hackathon");
  });
});
