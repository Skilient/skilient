// @vitest-environment jsdom
import { cleanup, fireEvent, render, screen, waitFor, within } from "@testing-library/react";
import { afterEach, describe, expect, it, vi } from "vitest";
import type { PathCard } from "@/lib/data/growth";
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
const followPath = vi.fn();
const saveSwapWant = vi.fn();
const requestSwap = vi.fn();
const saveIdea = vi.fn();

vi.mock("next/navigation", () => ({
  useRouter: () => ({ push: vi.fn(), refresh: vi.fn() }),
}));

vi.mock("@/lib/actions/github", () => ({
  setRepoExcluded: (...args: unknown[]) => setRepoExcluded(...args),
}));

vi.mock("@/lib/actions/growth", () => ({
  followPath: (...args: unknown[]) => followPath(...args),
  saveSwapWant: (...args: unknown[]) => saveSwapWant(...args),
  requestSwap: (...args: unknown[]) => requestSwap(...args),
  proposeSwapSession: vi.fn(),
  confirmSwapSession: vi.fn(),
  reviewTask: vi.fn(),
}));

vi.mock("@/lib/actions/skills", () => ({
  loadSkillEvidence: vi.fn().mockResolvedValue({ ok: true, data: { commits: [], excluded: [], prs: [], contributions: [], endorsements: [] } }),
}));

vi.mock("@/lib/actions/teach", () => ({
  saveIdea: (...args: unknown[]) => saveIdea(...args),
}));

import { RepoList } from "@/components/github/repo-list";
import { PathCards } from "@/components/growth/path-cards";
import { ReviewForm } from "@/components/growth/review-form";
import { RequestSwapButton, WantForm } from "@/components/growth/swap-forms";
import { SkillList } from "@/components/skills/skill-list";
import { IdeaForm } from "@/components/teach/idea-form";
import { recordEntryTitle } from "@/lib/record/constants";
import { LEVELS } from "@/lib/skills/levels";

afterEach(() => {
  cleanup();
  vi.clearAllMocks();
});

describe("UX-058 / UX-131 / UX-133: PathCards", () => {
  const roles: PathCard[] = [
    { role: "backend", name: "Backend", pictogram: "server", source: "data", seniors: 24, following: true, total: 8, proved: 3, nextSkill: "sql", nextName: "SQL" },
    { role: "frontend", name: "Frontend", pictogram: "browser", source: "starter", seniors: null, following: true, total: 6, proved: 1, nextSkill: "react", nextName: "React" },
    { role: "devops", name: "DevOps", pictogram: "cloud", source: "starter", seniors: null, following: false, total: 5, proved: 0, nextSkill: "docker", nextName: "Docker" },
  ];

  it("shows Open links on unselected cards, pressed neu-well on selected card (no focus-ring outline), and disabled Follow with limit hint at 2 max", () => {
    render(<PathCards roles={roles} current="backend" maxFollows={2} />);

    // Selected card uses pressed surface, never focus-ring class
    const cards = screen.getAllByTestId("path-card");
    expect(cards[0].className).toContain("neu-well");
    expect(cards[0].className).not.toContain("focus-ring");
    expect(screen.getByTestId("viewing-backend")).toHaveTextContent("Viewing");

    // Unselected cards have clear clickable Open affordance
    const openDevops = screen.getByTestId("open-devops");
    expect(openDevops).toHaveTextContent("Open");
    expect(openDevops.getAttribute("href")).toBe("/me/paths?role=devops");

    // Follow button stays visible & disabled at maxFollows with inline hint
    const followDevops = screen.getByTestId("follow-devops");
    expect(followDevops).toBeDisabled();
    expect(screen.getByText("Unfollow one first (2 max)")).toBeInTheDocument();
  });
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
      aiAssisted: false,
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

describe("UX-154 & UX-063: Swaps WantForm combobox and RequestSwapButton preferred times", () => {
  it("filters 150+ skills via searchable type-ahead combobox instead of native select", async () => {
    saveSwapWant.mockResolvedValue({ ok: true, data: null });
    const skills = [
      ...Array.from({ length: 150 }, (_, i) => ({ id: `skill-${i}`, name: `Skill ${i}` })),
      { id: "kotlin", name: "Kotlin" },
      { id: "sql", name: "SQL" },
    ];
    render(<WantForm skills={skills} />);

    const combo = screen.getByTestId("want-skill");
    expect(combo.tagName).toBe("INPUT");
    expect(combo).toHaveAttribute("role", "combobox");

    fireEvent.focus(combo);
    fireEvent.change(combo, { target: { value: "kot" } });

    const option = screen.getByRole("option", { name: "Kotlin" });
    expect(option).toBeInTheDocument();
    fireEvent.click(option);

    expect(combo).toHaveValue("Kotlin");
    fireEvent.click(screen.getByTestId("want-add"));
    await waitFor(() => expect(saveSwapWant).toHaveBeenCalledWith({ skill: "kotlin", on: true }));
  });

  it("requires preferred times with a clear inline error before submitting swap request", async () => {
    requestSwap.mockResolvedValue({ ok: true, data: "swap-1" });
    render(<RequestSwapButton teacher="ayesha_dev" teacherName="Ayesha Khan" skill="sql" skillName="SQL" offerable={[]} />);

    fireEvent.click(screen.getByTestId("swap-ask"));
    fireEvent.click(screen.getByTestId("swap-send"));

    expect(screen.getByText("Add at least one time that suits you.")).toBeInTheDocument();
    expect(requestSwap).not.toHaveBeenCalled();

    fireEvent.change(screen.getByTestId("swap-times"), { target: { value: "Weekday evenings" } });
    expect(screen.queryByText("Add at least one time that suits you.")).not.toBeInTheDocument();

    fireEvent.click(screen.getByTestId("swap-send"));
    await waitFor(() =>
      expect(requestSwap).toHaveBeenCalledWith({
        teacher: "ayesha_dev",
        skill: "sql",
        note: "",
        times: "Weekday evenings",
        offer: "",
      }),
    );
  });
});

describe("UX-132: recordEntryTitle avoids duplicate kind prefix", () => {
  it("does not double-prefix Taught entries while preserving prefix for other entries", () => {
    expect(recordEntryTitle("taught", "Taught SQL to Ayesha")).toBe("Taught SQL to Ayesha");
    expect(recordEntryTitle("taught", "SQL")).toBe("Taught: SQL");
    expect(recordEntryTitle("attended", "Spring Hackathon")).toBe("Attended: Spring Hackathon");
    expect(recordEntryTitle("proof_task", "Build a REST API")).toBe("Proof task: Build a REST API");
  });
});

describe("UX-062: ReviewForm checking guidance", () => {
  it("shows a 1-line guide explaining how to check the repository against the checklist", () => {
    render(<ReviewForm reviewId="rev-1" checklist={["Has unit tests", "Handles errors", "Uses strict types"]} />);
    expect(screen.getByText(/Read the code in the linked repository against each item below/i)).toBeInTheDocument();
  });
});

describe("UX-134: IdeaForm groups fields into semantic fieldsets", () => {
  it("groups the 11 project idea fields under Basics, Scope & skills, and Supervision & visibility", () => {
    const { container } = render(<IdeaForm skills={[{ id: "typescript", name: "TypeScript" }]} />);
    const fieldsets = container.querySelectorAll("fieldset");
    expect(fieldsets).toHaveLength(3);

    expect(within(fieldsets[0]).getByRole("heading", { name: "Basics" })).toBeInTheDocument();
    expect(within(fieldsets[0]).getByLabelText("Title")).toBeInTheDocument();
    expect(within(fieldsets[0]).getByLabelText("Brief")).toBeInTheDocument();
    expect(within(fieldsets[0]).getByLabelText("Deliverables")).toBeInTheDocument();

    expect(within(fieldsets[1]).getByRole("heading", { name: "Scope & skills" })).toBeInTheDocument();
    expect(within(fieldsets[1]).getByLabelText("Difficulty")).toBeInTheDocument();
    expect(within(fieldsets[1]).getByLabelText("Team size")).toBeInTheDocument();
    expect(within(fieldsets[1]).getByLabelText("Duration (weeks)")).toBeInTheDocument();

    expect(within(fieldsets[2]).getByRole("heading", { name: "Supervision & visibility" })).toBeInTheDocument();
    expect(within(fieldsets[2]).getByLabelText("Most teams")).toBeInTheDocument();
    expect(within(fieldsets[2]).getByLabelText("Deadline (optional)")).toBeInTheDocument();
    expect(within(fieldsets[2]).getByLabelText("Course label (optional)")).toBeInTheDocument();
    expect(within(fieldsets[2]).getByLabelText("Who can see it")).toBeInTheDocument();
  });
});
