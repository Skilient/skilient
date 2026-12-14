// @vitest-environment jsdom
import { cleanup, fireEvent, render, screen, waitFor } from "@testing-library/react";
import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";
import { Toaster } from "@/components/ui/toast";
import type { PostCardData } from "@/lib/data/posts";

const getPostInsights = vi.fn();
const loadShareTargets = vi.fn();
const sharePost = vi.fn();
const undoShare = vi.fn();
const writeText = vi.fn();

vi.mock("next/navigation", () => ({
  useRouter: () => ({ push: vi.fn(), refresh: vi.fn() }),
}));

vi.mock("@/lib/actions/posts", () => ({
  getPostInsights: (...args: unknown[]) => getPostInsights(...args),
  editPost: vi.fn(),
  deletePost: vi.fn(),
  hidePost: vi.fn(),
  votePoll: vi.fn(),
  rsvpEvent: vi.fn(),
  answerSurvey: vi.fn(),
  recordPostViews: vi.fn(),
}));

vi.mock("@/lib/actions/community", () => ({
  loadShareTargets: (...args: unknown[]) => loadShareTargets(...args),
  sharePost: (...args: unknown[]) => sharePost(...args),
  undoShare: (...args: unknown[]) => undoShare(...args),
}));

vi.mock("@/lib/actions/friends", () => ({
  muteUser: vi.fn(),
}));

vi.mock("@/lib/actions/reports", () => ({
  submitReport: vi.fn(),
}));

import { InsightsButton } from "@/components/posts/insights-button";
import { PostCard } from "@/components/posts/post-card";
import { ShareSheet } from "@/components/posts/share-sheet";

const POST_ID = "019a0000-0000-7000-8000-000000000001";

const makePost = (over: Partial<PostCardData> = {}): PostCardData => ({
  id: POST_ID,
  type: "general",
  audience: "global",
  body: "Hello Pakistani university builders!",
  createdAt: "2026-12-06T10:00:00Z",
  timeLabel: "2h",
  editedAt: null,
  pinnedUntil: null,
  pinned: false,
  author: { username: "aisha", name: "Aisha Khan", avatarUrl: null, tier: null },
  isMine: false,
  canEdit: false,
  images: [],
  event: null,
  poll: null,
  venture: null,
  society: null,
  commentCount: 3,
  link: null,
  authorMuted: false,
  survey: null,
  publicLine: [],
  ...over,
});

describe("PostCard Copy link, read-only preview, UX-114 share toast, and UX-086 insights", () => {
  beforeEach(() => {
    getPostInsights.mockReset();
    loadShareTargets.mockReset();
    sharePost.mockReset();
    undoShare.mockReset();
    writeText.mockReset();
    writeText.mockResolvedValue(undefined);
    Object.defineProperty(navigator, "clipboard", {
      value: { writeText },
      configurable: true,
    });
  });

  afterEach(() => {
    cleanup();
  });

  it("Copy link copies canonical /post/[id] URL and shows a confirmation toast", async () => {
    render(
      <Toaster>
        <PostCard post={makePost()} />
      </Toaster>,
    );
    fireEvent.click(screen.getByTestId("post-copy-link"));
    await waitFor(() => {
      expect(writeText).toHaveBeenCalledWith(`${window.location.origin}/post/${POST_ID}`);
    });
    expect(await screen.findByText("Link copied")).toBeInTheDocument();
  });

  it("readOnly mode hides all interactive controls (comments, share, survey, RSVP, poll vote, apply, profile links)", () => {
    const post = makePost({
      type: "invite",
      author: { username: null, name: "Aisha Khan", avatarUrl: null },
      survey: { question: "Was this informative?", myAnswer: null, canChange: false },
      publicLine: [{ phrase: "find this informative", count: 4 }],
      event: {
        startsAt: "2026-12-20T14:00:00Z",
        startsLabel: "20 Dec, 19:00",
        past: false,
        place: "Main Auditorium",
        url: null,
        going: 12,
        interested: 5,
        mine: null,
      },
      poll: {
        closesAt: "2026-12-10T14:00:00Z",
        closesLabel: "in 4 days",
        closed: false,
        myVote: null,
        total: 9,
        options: [
          { position: 1, label: "Rust", votes: null },
          { position: 2, label: "Go", votes: null },
        ],
      },
      venture: {
        id: "v1",
        title: "Campus Bus Tracker",
        type: "project",
        status: "recruiting",
        members: 2,
        teamSize: 5,
        isMember: false,
        myApplication: null,
        roles: [{ title: "Backend", open: 1 }],
        team: null,
      },
    });
    render(
      <Toaster>
        <PostCard post={post} readOnly />
      </Toaster>,
    );

    expect(screen.getByText("Aisha Khan")).toBeInTheDocument();
    expect(screen.getByText("Hello Pakistani university builders!")).toBeInTheDocument();
    expect(screen.getByText("4 people find this informative")).toBeInTheDocument();
    expect(screen.getByText("Campus Bus Tracker")).toBeInTheDocument();
    expect(screen.getByText("Main Auditorium")).toBeInTheDocument();
    expect(screen.getByText("Rust")).toBeInTheDocument();
    expect(screen.getByTestId("post-copy-link")).toBeInTheDocument();

    // Every signed-in interactive control is absent in readOnly preview mode.
    expect(screen.queryByTestId("post-share")).toBeNull();
    expect(screen.queryByRole("link", { name: /comment/i })).toBeNull();
    expect(screen.queryByRole("button", { name: /^going$/i })).toBeNull();
    expect(screen.queryByRole("button", { name: /^interested$/i })).toBeNull();
    expect(screen.queryByRole("button", { name: "Rust" })).toBeNull();
    expect(screen.queryByRole("link", { name: /^apply$/i })).toBeNull();
    expect(screen.queryByText("Was this informative?")).toBeNull();
    expect(screen.queryByRole("link", { name: "Aisha Khan" })).toBeNull();
    expect(screen.queryByRole("link", { name: "Campus Bus Tracker" })).toBeNull();
  });

  it("renders image-only posts cleanly when body is empty", () => {
    const post = makePost({
      body: "",
      images: [{ url: "https://media.example.test/post-media/u1/img.webp", width: 800, height: 600 }],
    });
    render(<PostCard post={post} readOnly />);
    expect(screen.getByText("Open photo 1 of 1")).toBeInTheDocument();
    // The photo opens the viewer (scope 7), never the stored file in a new tab.
    const link = screen.getByRole("link", { name: "Open photo 1 of 1" });
    expect(link).toHaveAttribute("href", `/post/${post.id}/photo/1`);
    expect(link).not.toHaveAttribute("target");
  });

  it("UX-114: ShareSheet status shows plain 'Sent to <name>' + Undo with no clock timestamp", async () => {
    loadShareTargets.mockResolvedValue({
      ok: true,
      data: [{ id: "t1", type: "dm", title: "Hira", avatarUrl: null }],
    });
    sharePost.mockResolvedValue({ ok: true, data: ["m1"] });

    render(
      <Toaster>
        <ShareSheet postId={POST_ID} />
      </Toaster>,
    );

    fireEvent.click(screen.getByTestId("post-share"));
    const checkbox = await screen.findByLabelText(/Hira/);
    fireEvent.click(checkbox);
    fireEvent.click(screen.getByTestId("share-send"));

    const status = await screen.findByTestId("share-status");
    await waitFor(() => {
      expect(status).toHaveTextContent("Sent to Hira");
    });
    expect(screen.getByRole("button", { name: "Undo" })).toBeInTheDocument();
    // Must not show any HH:MM clock timestamp or separator dot that looks like a countdown.
    expect(status.textContent).not.toMatch(/\d{1,2}:\d{2}/);
    expect(status.textContent).not.toContain("·");
  });

  it("UX-086: own post on /post/[id] shows public summary (or threshold message) before Student Pro insights description", async () => {
    getPostInsights.mockResolvedValue({ ok: false, code: "forbidden", message: "Post insights come with Student Pro." });

    const { rerender } = render(
      <PostCard post={makePost({ isMine: true, publicLine: [] })} showCommentsLink={false} showOwnSurveySummary />,
    );
    expect(screen.getByTestId("public-line-empty")).toHaveTextContent("Public summary appears after 3 answers.");

    fireEvent.click(screen.getByRole("button", { name: /insights/i }));
    const publicSummary = await screen.findByTestId("insights-public-summary");
    const upgrade = await screen.findByTestId("insights-upgrade");
    expect(publicSummary).toHaveTextContent("Public summary appears after 3 answers.");
    expect(upgrade).toHaveTextContent("Student Pro");
    // Verify DOM order: public summary precedes the Student Pro insights description.
    expect(publicSummary.compareDocumentPosition(upgrade) & Node.DOCUMENT_POSITION_FOLLOWING).toBeTruthy();

    cleanup();
    render(
      <InsightsButton postId={POST_ID} publicLine={[{ phrase: "find this informative", count: 5 }]} />,
    );
    fireEvent.click(screen.getByRole("button", { name: /insights/i }));
    const populatedSummary = await screen.findByTestId("insights-public-summary");
    const upgrade2 = await screen.findByTestId("insights-upgrade");
    expect(populatedSummary).toHaveTextContent("5 people find this informative");
    expect(populatedSummary.compareDocumentPosition(upgrade2) & Node.DOCUMENT_POSITION_FOLLOWING).toBeTruthy();
    void rerender;
  });
});
