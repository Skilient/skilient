// @vitest-environment jsdom
import { cleanup, fireEvent, render, screen, waitFor } from "@testing-library/react";
import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";

const {
  createPostMock,
  answerSurveyMock,
  addCommentMock,
  loadMentionFriendsMock,
  dismissChecklistMock,
  restoreChecklistMock,
  submitReportMock,
  prepareImagesMock,
  routerRefreshMock,
} = vi.hoisted(() => ({
  createPostMock: vi.fn(),
  answerSurveyMock: vi.fn(),
  addCommentMock: vi.fn(),
  loadMentionFriendsMock: vi.fn(),
  dismissChecklistMock: vi.fn(),
  restoreChecklistMock: vi.fn(),
  submitReportMock: vi.fn(),
  prepareImagesMock: vi.fn(),
  routerRefreshMock: vi.fn(),
}));

vi.mock("next/navigation", () => ({
  useRouter: () => ({ refresh: routerRefreshMock, push: vi.fn() }),
}));

vi.mock("next/link", () => ({
  default: ({ href, children, ...props }: { href: string; children: React.ReactNode }) => (
    <a href={href} {...props}>
      {children}
    </a>
  ),
}));

vi.mock("@/lib/actions/posts", () => ({
  createPost: createPostMock,
  answerSurvey: answerSurveyMock,
  addComment: addCommentMock,
  deleteComment: vi.fn(async () => ({ ok: true, data: null })),
  pinComment: vi.fn(async () => ({ ok: true, data: null })),
  loadMentionFriends: loadMentionFriendsMock,
}));

vi.mock("@/components/posts/view-tracker", () => ({
  ensureViewRecorded: vi.fn(async () => undefined),
}));

vi.mock("@/lib/actions/learn", () => ({
  dismissProgressCard: vi.fn(async () => ({ ok: true, data: null })),
  dismissChecklist: dismissChecklistMock,
  restoreChecklist: restoreChecklistMock,
}));

vi.mock("@/lib/actions/reports", () => ({
  submitReport: submitReportMock,
}));

vi.mock("@/lib/images/downscale", () => ({
  prepareImages: prepareImagesMock,
}));

import { Composer } from "@/components/posts/composer";
import { Comments } from "@/components/posts/comments";
import { SurveyStrip } from "@/components/posts/survey-strip";
import { DismissChecklistButton } from "@/components/home/progress-card-controls";
import { ProgressCard } from "@/components/home/progress-card";
import { ShowChecklistButton } from "@/components/learn/show-checklist-button";
import { ReportButton } from "@/components/reports/report-button";
import { Toaster } from "@/components/ui";
import { feedAudienceNote, feedEmptyState } from "@/lib/posts/feed-empty";
import { applyMention, filterMentionCandidates, findActiveMention } from "@/lib/posts/mentions";

beforeEach(() => {
  localStorage.clear();
  vi.clearAllMocks();
  URL.createObjectURL = vi.fn(() => "blob:mock-photo");
  URL.revokeObjectURL = vi.fn();
});

afterEach(() => {
  cleanup();
});

describe("Liquid Glass Composer Dialog, Photo CTA, Image-only posts, UX-040 & UX-113", () => {
  it("renders compact bar with 'What's cooking today?' + Post pill, opens dialog on click, and updates audience note", async () => {
    render(<Composer userId="u1" defaultAudience="university" ventures={[]} isStaff={false} />);
    const bar = screen.getByTestId("composer");
    expect(bar.tagName).toBe("BUTTON");
    expect(bar).toHaveTextContent("What's cooking today?");
    expect(bar).toHaveTextContent("Post");
    expect(screen.queryByRole("dialog")).toBeNull();

    fireEvent.click(bar);
    const dialog = await screen.findByRole("dialog", { name: "Create a post" });
    expect(dialog).toBeInTheDocument();
    expect(screen.getByTestId("composer-submit-hint")).toHaveTextContent("Write something or add a photo to post.");
    expect(screen.getByRole("button", { name: /^Post$/ })).toBeDisabled();
    expect(screen.getByTestId("composer-audience-note")).toHaveTextContent("Visible only to students at your university.");

    // Switch audience to Global (UX-040)
    fireEvent.click(screen.getByRole("radio", { name: "Global" }));
    expect(screen.getByTestId("composer-audience-note")).toHaveTextContent("Visible to students across all universities on Skilient.");

    // Close dialog when empty
    fireEvent.click(screen.getByRole("button", { name: "Close" }));
    await waitFor(() => {
      expect(screen.queryByRole("dialog")).toBeNull();
    });
    expect(screen.queryByTestId("composer-draft-badge")).toBeNull();
  });

  it("allows image-only posts inside the dialog and closes on submit", async () => {
    const file = new File(["fake-jpeg"], "campus.jpg", { type: "image/jpeg" });
    prepareImagesMock.mockResolvedValueOnce([file]);
    createPostMock.mockResolvedValueOnce({ ok: true, data: { id: "post-1" } });

    render(<Composer userId="u1" defaultAudience="university" ventures={[]} isStaff={false} />);
    fireEvent.click(screen.getByTestId("composer"));
    await screen.findByRole("dialog", { name: "Create a post" });

    const input = screen.getByTestId("post-images") as HTMLInputElement;
    fireEvent.change(input, { target: { files: [file] } });

    await waitFor(() => {
      expect(screen.getByTestId("composer-photo-tray")).toHaveTextContent("1 photo ready to post");
    });

    const postBtn = screen.getByRole("button", { name: /^Post$/ });
    expect(postBtn).not.toBeDisabled();

    fireEvent.click(postBtn);
    await waitFor(() => {
      expect(createPostMock).toHaveBeenCalledTimes(1);
    });
    const fd = createPostMock.mock.calls[0]![0] as FormData;
    expect(JSON.parse(String(fd.get("data")))).toMatchObject({ type: "general", body: "" });
    expect(fd.getAll("images")).toHaveLength(1);
    await waitFor(() => {
      expect(screen.queryByRole("dialog")).toBeNull();
    });
    expect(routerRefreshMock).toHaveBeenCalledTimes(1);
  });

  it("preserves unsaved draft on close and shows Draft saved indicator on the compact bar", async () => {
    render(<Composer userId="u1" defaultAudience="university" ventures={[]} isStaff={false} />);
    fireEvent.click(screen.getByTestId("composer"));
    await screen.findByRole("dialog", { name: "Create a post" });

    const textarea = screen.getByLabelText("What's on your mind?");
    fireEvent.change(textarea, { target: { value: "Shipping our campus robotics demo tonight!" } });

    fireEvent.click(screen.getByRole("button", { name: "Close" }));
    await waitFor(() => {
      expect(screen.queryByRole("dialog")).toBeNull();
    });

    const bar = screen.getByTestId("composer");
    expect(bar).toHaveTextContent("What's cooking today?");
    expect(screen.getByTestId("composer-draft-badge")).toHaveTextContent("Draft saved");
    expect(localStorage.getItem("sk:draft:u1")).toContain("Shipping our campus robotics demo tonight!");

    // Reopening restores the draft text inside the dialog
    fireEvent.click(bar);
    await screen.findByRole("dialog", { name: "Create a post" });
    expect(screen.getByLabelText("What's on your mind?")).toHaveValue("Shipping our campus robotics demo tonight!");
  });
});

describe("UX-037 & UX-038: SurveyStrip chosen answer and 10-minute window", () => {
  it("shows chosen Yes/No answer, Change button, and 10-minute finality note", async () => {
    answerSurveyMock.mockResolvedValueOnce({ ok: true, data: null });
    render(
      <SurveyStrip
        postId="00000000-0000-0000-0000-000000000001"
        survey={{ question: "Helpful?", myAnswer: null, canChange: true }}
        shownAt={0}
        qualified
        publicLine={<span>4 people found this helpful</span>}
      />,
    );

    fireEvent.click(screen.getByRole("button", { name: "Yes: Helpful?" }));
    await waitFor(() => {
      expect(screen.getByTestId("survey-my-answer")).toHaveTextContent("You said Yes");
    });
    expect(screen.getByRole("button", { name: "Change" })).toBeTruthy();
    expect(screen.getByTestId("survey-window-note")).toHaveTextContent("Answers are final after 10 minutes");
  });

  it("renders 'You said No' when myAnswer is false", () => {
    render(
      <SurveyStrip
        postId="00000000-0000-0000-0000-000000000002"
        survey={{ question: "Helpful?", myAnswer: false, canChange: true }}
        shownAt={0}
        qualified
        publicLine={null}
      />,
    );
    expect(screen.getByTestId("survey-my-answer")).toHaveTextContent("You said No");
    expect(screen.getByTestId("survey-window-note")).toHaveTextContent("Answers are final after 10 minutes");
  });
});

describe("UX-039: Checklist Undo toast and Settings restore", () => {
  it("shows Undo toast when hiding checklist and restores on Undo", async () => {
    dismissChecklistMock.mockResolvedValueOnce({ ok: true, data: null });
    restoreChecklistMock.mockResolvedValueOnce({ ok: true, data: null });

    render(
      <Toaster>
        <DismissChecklistButton />
      </Toaster>,
    );

    fireEvent.click(screen.getByRole("button", { name: "Hide checklist" }));
    await waitFor(() => {
      expect(screen.getByText("Getting started checklist hidden")).toBeTruthy();
    });
    fireEvent.click(screen.getByRole("button", { name: "Undo" }));
    await waitFor(() => {
      expect(restoreChecklistMock).toHaveBeenCalledTimes(1);
    });
  });

  it("Settings Show getting started checklist restores the checklist", async () => {
    restoreChecklistMock.mockResolvedValueOnce({ ok: true, data: null });
    render(
      <Toaster>
        <ShowChecklistButton />
      </Toaster>,
    );
    fireEvent.click(screen.getByTestId("show-checklist"));
    await waitFor(() => {
      expect(restoreChecklistMock).toHaveBeenCalledTimes(1);
    });
  });
});

describe("UX-084: ProgressCard next step lands on actionable destination", () => {
  it("falls back from /me/score to first incomplete checklist item", () => {
    render(
      <ProgressCard
        card={{
          dismissed: false,
          scored: true,
          tier: "spark",
          points: 40,
          action: { key: "points", title: "Earn 60 more points to reach Flare", body: "Keep building.", href: "/me/score" },
          todo: { total: 0, requests: 0, applications: 0, invites: 0, confirm: 0, endorse: 0 },
          checklist: {
            done: 1,
            total: 2,
            dismissed: false,
            items: [
              { key: "profile", label: "Finish your profile", href: "/settings/profile", done: true, points: null, note: null },
              { key: "github", label: "Connect GitHub", href: "/settings/github", done: false, points: null, note: null },
            ],
          },
        }}
      />,
    );
    const link = screen.getByRole("link", { name: /Take this step/ });
    expect(link.getAttribute("href")).toBe("/settings/github");
    expect(screen.getByRole("link", { name: "Score breakdown" }).getAttribute("href")).toBe("/me/score");
  });
});

describe("UX-085: Comment @-mention autocomplete", () => {
  it("parses and applies mentions accurately", () => {
    const active = findActiveMention("Great work @al", 14);
    expect(active).toEqual({ start: 11, end: 14, query: "al" });
    expect(findActiveMention("email@example.com", 17)).toBeNull();
    const filtered = filterMentionCandidates(
      [
        { username: "ali_dev", name: "Ali Khan", avatarUrl: null, source: "thread" },
        { username: "sara", name: "Sara Ahmed", avatarUrl: null, source: "friend" },
      ],
      "al",
    );
    expect(filtered.map((c) => c.username)).toEqual(["ali_dev"]);
    expect(applyMention("Great work @al", active!, "ali_dev")).toEqual({ text: "Great work @ali_dev ", caret: 20 });
  });

  it("suggests thread participants and friends on @ and inserts selected username", async () => {
    loadMentionFriendsMock.mockResolvedValueOnce({
      ok: true,
      data: [{ username: "zara_k", name: "Zara Khan", avatarUrl: null, source: "friend" }],
    });

    render(
      <Comments
        postId="00000000-0000-0000-0000-000000000001"
        isPostAuthor={false}
        comments={[
          {
            id: "c1",
            parentId: null,
            body: "Nice launch!",
            createdAt: "2026-12-01T10:00:00Z",
            timeLabel: "1h",
            pinned: false,
            deleted: false,
            isMine: false,
            canDelete: false,
            author: { name: "Bilal Tariq", username: "bilal_t", avatarUrl: null },
          },
        ]}
      />,
    );

    const box = screen.getByLabelText("Add a comment") as HTMLTextAreaElement;
    fireEvent.change(box, { target: { value: "Thanks @", selectionStart: 8 } });

    await waitFor(() => {
      expect(screen.getByTestId("mention-suggestions")).toHaveTextContent("@bilal_t");
      expect(screen.getByTestId("mention-suggestions")).toHaveTextContent("@zara_k");
    });

    fireEvent.click(screen.getByText("Zara Khan"));
    expect(box.value).toBe("Thanks @zara_k ");
  });
});

describe("UX-110 & UX-040: Feed empty states and audience notes", () => {
  it("returns tailored copy and CTA per filter", () => {
    expect(feedEmptyState("global", "shipped")).toMatchObject({ title: "No shipped projects yet", ctaHref: "/ventures" });
    expect(feedEmptyState("university", "events")).toMatchObject({ title: "No events posted yet", ctaHref: "/events" });
    expect(feedEmptyState("university", "societies")).toMatchObject({ title: "No society posts yet", ctaHref: "/societies" });
    expect(feedEmptyState("global", "announcements")).toMatchObject({ title: "No announcements yet", ctaHref: "/feed?tab=global" });
    expect(feedAudienceNote("university")).toContain("your university");
    expect(feedAudienceNote("global")).toContain("every university");
  });
});

describe("UX-111: Report sheet confirmation timeline & outcome", () => {
  it("shows 2-day review timeline and notification copy after submit", async () => {
    submitReportMock.mockResolvedValueOnce({ ok: true, data: null });
    render(<ReportButton targetType="post" targetId="00000000-0000-0000-0000-000000000001" />);

    fireEvent.click(screen.getByRole("button", { name: "Report" }));
    fireEvent.click(screen.getByLabelText("Spam"));
    fireEvent.click(screen.getByRole("button", { name: "Send report" }));

    await waitFor(() => {
      expect(screen.getByRole("status")).toHaveTextContent("Thanks — we usually review reports within 2 days and notify you of the outcome.");
    });
  });
});
