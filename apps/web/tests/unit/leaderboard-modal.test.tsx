// @vitest-environment jsdom
import { cleanup, fireEvent, render, screen, waitFor, within } from "@testing-library/react";
import { afterEach, describe, expect, it } from "vitest";
import { LeaderboardInteractiveBoard } from "@/components/ranking/leaderboard-modal";
import { LeaderboardPreviewCard } from "@/components/ranking/leaderboard-preview-card";
import type { BoardMe, BoardRow } from "@/lib/data/ranking";

if (typeof globalThis.ResizeObserver === "undefined") {
  globalThis.ResizeObserver = class ResizeObserver {
    observe() {}
    unobserve() {}
    disconnect() {}
  };
}

const sampleRows: BoardRow[] = [
  {
    position: 1,
    rank: 1,
    weeklyChange: 2,
    username: "zainab",
    name: "Zainab Tariq",
    university: "NUST",
    avatarUrl: null,
    tier: "radiant",
    isMe: false,
  },
  {
    position: 2,
    rank: 2,
    weeklyChange: 1,
    username: "hamza",
    name: "Hamza Ali",
    university: "NUST",
    avatarUrl: null,
    tier: "shine",
    isMe: true,
  },
  {
    position: 3,
    rank: 3,
    weeklyChange: -1,
    username: "sana",
    name: "Sana Malik",
    university: "NUST",
    avatarUrl: null,
    tier: "flare",
    isMe: false,
  },
  {
    position: 4,
    rank: 4,
    weeklyChange: null,
    username: "bilal",
    name: "Bilal Ahmed",
    university: "NUST",
    avatarUrl: null,
    tier: "spark",
    isMe: false,
  },
  {
    position: 5,
    rank: 5,
    weeklyChange: 0,
    username: "ayesha",
    name: "Ayesha Noor",
    university: "NUST",
    avatarUrl: null,
    tier: "spark",
    isMe: false,
  },
];

const sampleMe: BoardMe = {
  optedOut: false,
  scored: true,
  ranked: true,
  held: false,
  total: 420,
  tier: "shine",
  rank: 2,
  weeklyChange: 1,
  size: 24,
};

afterEach(() => {
  cleanup();
});

describe("LeaderboardPreviewCard & LeaderboardModal", () => {
  it("opens the enlarged leaderboard modal on click, renders rows inside role=dialog, and closes via Close button and Escape", async () => {
    render(<LeaderboardPreviewCard rows={sampleRows} me={sampleMe} universityName="NUST" />);

    const trigger = screen.getByTestId("feed-leaderboard-preview");
    expect(trigger).toHaveTextContent("Leaderboard");
    expect(trigger).toHaveTextContent("NUST");
    expect(trigger).toHaveTextContent("Enlarge");
    expect(screen.queryByRole("dialog")).toBeNull();

    // Open by clicking the preview card
    fireEvent.click(trigger);

    const dialog = await screen.findByRole("dialog");
    expect(dialog).toBeInTheDocument();
    expect(within(dialog).getByRole("heading", { name: "NUST leaderboard" })).toBeInTheDocument();
    expect(within(dialog).getByTestId("leaderboard-podium")).toBeInTheDocument();

    const modalTable = within(dialog).getByTestId("leaderboard-modal-table");
    expect(modalTable).toHaveTextContent("Zainab Tariq");
    expect(modalTable).toHaveTextContent("Hamza Ali");
    expect(modalTable).toHaveTextContent("(you)");
    expect(modalTable).toHaveTextContent("Ayesha Noor");

    const fullLink = within(dialog).getByRole("link", { name: /Open full leaderboard/i });
    expect(fullLink).toHaveAttribute("href", "/leaderboard");

    // Close via Close button
    fireEvent.click(within(dialog).getByRole("button", { name: "Close" }));
    await waitFor(() => {
      expect(screen.queryByRole("dialog")).toBeNull();
    });

    // Re-open and close via Escape key
    fireEvent.click(trigger);
    const reopened = await screen.findByRole("dialog");
    fireEvent.keyDown(reopened, { key: "Escape", code: "Escape" });
    await waitFor(() => {
      expect(screen.queryByRole("dialog")).toBeNull();
    });
  });

  it("shows tier progress summary instead of numeric ranks on small university boards", async () => {
    render(
      <LeaderboardPreviewCard
        rows={sampleRows.slice(0, 2)}
        me={{ ...sampleMe, size: 2, rank: 1, tier: "spark" }}
        universityName="LUMS"
      />,
    );

    const trigger = screen.getByTestId("feed-leaderboard-preview");
    expect(trigger).toHaveTextContent("2 of 5 ranked at LUMS so far.");
    expect(trigger).not.toHaveTextContent("#1");

    fireEvent.click(trigger);
    const dialog = await screen.findByRole("dialog");
    expect(within(dialog).getByText(/2 of 5 students ranked so far/i)).toBeInTheDocument();
    expect(within(dialog).queryByTestId("leaderboard-modal-table")).toBeNull();
  });
});

describe("LeaderboardInteractiveBoard", () => {
  it("opens the enlarged board via the Enlarge board button without a spotlight card", async () => {
    render(
      <LeaderboardInteractiveBoard
        rows={sampleRows}
        me={sampleMe}
        scopeLabel="My university"
        universityName="NUST"
        caption="My university leaderboard"
      />,
    );

    expect(screen.getByTestId("leaderboard")).toBeInTheDocument();
    expect(screen.getAllByTestId("leaderboard-row")).toHaveLength(5);

    fireEvent.click(screen.getByRole("button", { name: /Enlarge board/i }));

    const dialog = await screen.findByRole("dialog");
    expect(within(dialog).queryByTestId("leaderboard-spotlight")).toBeNull();
    expect(within(dialog).getByTestId("leaderboard-modal-table")).toHaveTextContent("Zainab Tariq");
    expect(within(dialog).queryByRole("link", { name: /Open full leaderboard/i })).toBeNull();

    fireEvent.keyDown(dialog, { key: "Escape", code: "Escape" });
    await waitFor(() => {
      expect(screen.queryByRole("dialog")).toBeNull();
    });
  });

  it("opens the modal with a Student Spotlight card when clicking a leaderboard row, while keeping direct profile links clickable", async () => {
    render(
      <LeaderboardInteractiveBoard
        rows={sampleRows}
        me={sampleMe}
        scopeLabel="My university"
        universityName="NUST"
        caption="My university leaderboard"
      />,
    );

    // Clicking the profile link inside a row should not pop open the modal (stopPropagation)
    const profileLink = screen.getByRole("link", { name: "Zainab Tariq" });
    expect(profileLink).toHaveAttribute("href", "/profile/zainab");
    fireEvent.click(profileLink);
    expect(screen.queryByRole("dialog")).toBeNull();

    // Clicking the row opens the spotlight modal for that student
    const rows = screen.getAllByTestId("leaderboard-row");
    fireEvent.click(rows[0]!);

    const dialog = await screen.findByRole("dialog");
    const spotlight = within(dialog).getByTestId("leaderboard-spotlight");
    expect(spotlight).toHaveTextContent("Zainab Tariq");
    expect(spotlight).toHaveTextContent("@zainab");
    expect(spotlight).toHaveTextContent("#1");
    expect(spotlight).toHaveTextContent("Radiant");

    const viewProfile = within(spotlight).getByRole("link", { name: /View profile/i });
    expect(viewProfile).toHaveAttribute("href", "/profile/zainab");
  });
});
