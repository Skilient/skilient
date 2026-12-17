// @vitest-environment jsdom
import { cleanup, render, screen } from "@testing-library/react";
import { afterEach, describe, expect, it } from "vitest";
import { LeaderboardPlace, MIN_RANKED_FOR_BOARD, smallBoardMessage } from "@/components/ranking/leaderboard-place";
import type { BoardMe } from "@/lib/data/ranking";

const baseMe: BoardMe = {
  optedOut: false,
  scored: true,
  ranked: true,
  held: false,
  total: 240,
  tier: "spark",
  rank: 1,
  weeklyChange: 0,
  size: 1,
};

describe("Small leaderboards show tier ladder instead of #1 of 1 (UX-107)", () => {
  afterEach(() => {
    cleanup();
  });

  it("hides #1 of 1 and shows the tier ladder with a plain threshold note when fewer than 5 students are ranked", () => {
    render(<LeaderboardPlace me={{ ...baseMe, size: 1, rank: 1 }} scope="university" universityName="NUST" hasFilters={false} />);

    expect(screen.getByTestId("small-board-ladder")).toBeInTheDocument();
    expect(screen.queryByTestId("my-place")).toBeNull();
    expect(screen.queryByText(/#1/)).toBeNull();
    expect(screen.queryByText(/of 1 on this board/i)).toBeNull();
    expect(screen.getByTestId("small-board-note")).toHaveTextContent(
      `Rankings open once at least ${MIN_RANKED_FOR_BOARD} students at NUST are ranked. 1 of ${MIN_RANKED_FOR_BOARD} ranked so far.`,
    );
    expect(screen.getAllByText("Spark").length).toBeGreaterThanOrEqual(2);
    expect(screen.getByText("2 of 6 tiers reached")).toBeInTheDocument();
  });

  it("also hides ranks at 4 ranked students and shows exact filter/global messages", () => {
    expect(smallBoardMessage("university", "LUMS", false)).toBe("Rankings open once at least 5 students at LUMS are ranked.");
    expect(smallBoardMessage("university", "LUMS", true)).toBe("Rankings open once at least 5 students at LUMS match these filters.");
    expect(smallBoardMessage("global", "LUMS", false)).toBe("Rankings open once at least 5 students on Skilient are ranked.");

    render(<LeaderboardPlace me={{ ...baseMe, size: 4, rank: 2 }} scope="global" universityName="LUMS" hasFilters={false} />);
    expect(screen.getByTestId("small-board-ladder")).toBeInTheDocument();
    expect(screen.queryByTestId("my-place")).toBeNull();
  });

  it("shows normal #rank of size banner once at least 5 students are ranked", () => {
    render(<LeaderboardPlace me={{ ...baseMe, size: 5, rank: 2, weeklyChange: 1 }} scope="university" universityName="NUST" hasFilters={false} />);

    expect(screen.queryByTestId("small-board-ladder")).toBeNull();
    const banner = screen.getByTestId("my-place");
    expect(banner).toHaveTextContent("#2");
    expect(banner).toHaveTextContent("of 5 on this board");
    expect(banner).toHaveTextContent("240 points: see how");
  });
});
