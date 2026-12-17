// @vitest-environment jsdom
import { cleanup, fireEvent, render, screen, waitFor } from "@testing-library/react";
import { useState } from "react";
import { renderToString } from "react-dom/server";
import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";

if (typeof globalThis.ResizeObserver === "undefined") {
  globalThis.ResizeObserver = class ResizeObserver {
    observe() {}
    unobserve() {}
    disconnect() {}
  };
}

const { createVentureMock, startVentureFromIdeaMock } = vi.hoisted(() => ({
  createVentureMock: vi.fn(),
  startVentureFromIdeaMock: vi.fn(),
}));

vi.mock("next/navigation", () => ({
  useRouter: () => ({ push: vi.fn(), refresh: vi.fn() }),
  usePathname: () => "/feed",
}));

vi.mock("@/lib/actions/reports", () => ({
  submitReport: vi.fn().mockResolvedValue({ ok: true, data: null }),
}));

vi.mock("@/lib/actions/posts", () => ({
  hidePost: vi.fn().mockResolvedValue({ ok: true, data: null }),
  muteUser: vi.fn().mockResolvedValue({ ok: true, data: null }),
  answerSurvey: vi.fn().mockResolvedValue({ ok: true, data: null }),
}));

vi.mock("@/lib/actions/ranking", () => ({
  setLeaderboardOptOut: vi.fn().mockResolvedValue({ ok: true, data: null }),
}));

vi.mock("@/lib/actions/cv", () => ({
  saveCvSettings: vi.fn().mockResolvedValue({ ok: true, data: null }),
}));

vi.mock("@/lib/actions/ventures", () => ({
  createVenture: createVentureMock,
}));

vi.mock("@/lib/actions/ideas", () => ({
  startVentureFromIdea: startVentureFromIdeaMock,
}));

vi.mock("@/components/posts/view-tracker", () => ({
  ensureViewRecorded: vi.fn().mockResolvedValue(undefined),
}));

vi.mock("@/components/shell/nav-badges", () => ({
  NavBadgesSync: () => null,
  useNavBadges: () => ({ notifications: 0, chat: 0, openings: 0, requests: 0 }),
}));

vi.mock("@/components/shell/sidebar", () => ({
  Sidebar: () => (
    <aside>
      {/* eslint-disable-next-line @next/next/no-html-link-for-pages -- a plain link on purpose: the test drives a full-page navigation */}
      <a href="/feed">Home</a>
    </aside>
  ),
}));

vi.mock("@/components/shell/top-bar", () => ({
  TopBar: () => (
    <header>
      <button type="button">Search or jump to…</button>
    </header>
  ),
}));

vi.mock("@/components/shell/bottom-tabs", () => ({
  BottomTabs: () => null,
}));

vi.mock("@/components/tour/tour-host", () => ({
  TourHost: () => null,
}));

vi.mock("@/components/providers/current-user-provider", () => ({
  useCurrentUser: () => ({
    id: "u1",
    fullName: "Ayesha Khan",
    username: "ayesha",
    avatarUrl: null,
    role: "student",
    status: "active",
    onboardingComplete: true,
    universityId: "uni1",
    universityName: "NUST",
  }),
}));

import { CvSettingsForm } from "@/components/cv/cv-settings-form";
import { SurveyStrip } from "@/components/posts/survey-strip";
import { ViewerActions } from "@/components/posts/viewer-actions";
import { LeaderboardToggle } from "@/components/ranking/leaderboard-toggle";
import { ReportButton } from "@/components/reports/report-button";
import { AppShell } from "@/components/shell/app-shell";
import { SkipLink } from "@/components/shell/skip-link";
import { CommandMenu, commandShortcutMeta, isApplePlatform } from "@/components/ui/command-menu";
import { Dialog, DialogContent } from "@/components/ui/dialog";
import { SkillPicker } from "@/components/ventures/skill-picker";
import { VentureForm } from "@/components/ventures/venture-form";

afterEach(() => {
  cleanup();
});

beforeEach(() => {
  createVentureMock.mockReset();
  startVentureFromIdeaMock.mockReset();
});

describe("UX-021: Report sheet and dialog focus return", () => {
  it("returns focus to the standalone Report button on Escape instead of the top search box", async () => {
    render(
      <div>
        <button type="button">Search or jump to…</button>
        <ReportButton targetType="post" targetId="post-1" />
      </div>,
    );

    const reportBtn = screen.getByRole("button", { name: "Report" });
    reportBtn.focus();
    fireEvent.click(reportBtn);

    const dialog = await screen.findByRole("dialog", { name: "Report this post" });
    expect(dialog).toBeInTheDocument();

    fireEvent.keyDown(dialog, { key: "Escape" });
    await waitFor(() => {
      expect(screen.queryByRole("dialog")).not.toBeInTheDocument();
      expect(document.activeElement).toBe(reportBtn);
    });
  });

  it("returns focus to the Post ⋯ trigger when Esc dismisses the Report sheet opened from the menu", async () => {
    render(
      <div>
        <button type="button">Search or jump to…</button>
        <ViewerActions postId="post-1" authorUsername="ali" authorName="Ali Khan" onChange={vi.fn()} />
      </div>,
    );

    const moreBtn = screen.getByRole("button", { name: "More for this post" });
    fireEvent.click(moreBtn);

    const reportItem = screen.getByRole("menuitem", { name: "Report" });
    fireEvent.click(reportItem);

    const dialog = await screen.findByRole("dialog", { name: "Report this post" });
    fireEvent.keyDown(dialog, { key: "Escape" });

    await waitFor(() => {
      expect(screen.queryByRole("dialog")).not.toBeInTheDocument();
      expect(document.activeElement).toBe(moreBtn);
    });
  });

  it("restores focus on Escape for controlled dialogs opened without DialogTrigger", async () => {
    function ControlledDialog() {
      const [open, setOpen] = useState(false);
      return (
        <div>
          <button type="button">Top search</button>
          <button type="button" onClick={() => setOpen(true)}>
            Open sheet
          </button>
          <Dialog open={open} onOpenChange={setOpen}>
            <DialogContent title="Details">
              <p>Body</p>
            </DialogContent>
          </Dialog>
        </div>
      );
    }

    render(<ControlledDialog />);
    const openBtn = screen.getByRole("button", { name: "Open sheet" });
    openBtn.focus();
    fireEvent.click(openBtn);

    const dialog = await screen.findByRole("dialog", { name: "Details" });
    fireEvent.keyDown(dialog, { key: "Escape" });

    await waitFor(() => {
      expect(screen.queryByRole("dialog")).not.toBeInTheDocument();
      expect(document.activeElement).toBe(openBtn);
    });
  });
});

describe("UX-044: Skip link in app shell", () => {
  it("renders Skip to content as the first focusable element and focuses the main landmark", async () => {
    const { container } = render(
      <AppShell tour={{ started: false, step: 0, completed: true, skipped: false }}>
        <main>
          <h1>Home</h1>
        </main>
      </AppShell>,
    );

    const firstFocusable = container.querySelector<HTMLElement>("a, button");
    expect(firstFocusable).toHaveAttribute("data-testid", "skip-to-content");
    expect(firstFocusable).toHaveTextContent("Skip to content");
    expect(firstFocusable).toHaveAttribute("href", "#main-content");

    const main = container.querySelector("main")!;
    await waitFor(() => {
      expect(main).toHaveAttribute("id", "main-content");
      expect(main).toHaveAttribute("tabindex", "-1");
    });

    fireEvent.click(firstFocusable!);
    expect(document.activeElement).toBe(main);
  });

  it("SkipLink directly focuses an existing #main-content landmark", () => {
    render(
      <div>
        <SkipLink />
        <main id="main-content" tabIndex={-1}>
          Content
        </main>
      </div>,
    );

    const skip = screen.getByRole("link", { name: "Skip to content" });
    fireEvent.click(skip);
    expect(document.activeElement).toBe(screen.getByRole("main"));
  });
});

describe("UX-050: Privacy & CV switch accessible names", () => {
  it("gives the leaderboard switch an explicit accessible name via aria-labelledby", () => {
    render(<LeaderboardToggle initialOptOut={false} />);
    const sw = screen.getByRole("switch", { name: "Show me on leaderboards" });
    expect(sw).toBeInTheDocument();
    expect(sw).toHaveAttribute("aria-labelledby");
    expect(sw).toHaveAttribute("aria-describedby");
    const labelId = sw.getAttribute("aria-labelledby")!;
    expect(document.getElementById(labelId)?.textContent).toBe("Show me on leaderboards");
  });

  it("gives CV settings switches explicit accessible names and >=24px reorder buttons (UX-050, UX-080)", () => {
    render(
      <CvSettingsForm
        initial={{ sections: ["projects", "skills"], showPercentile: true, showEmail: false, visibility: "link" }}
        applyLabel="1 Jan"
      />,
    );

    const pct = screen.getByRole("switch", { name: "Show my percentile (top N%)" });
    const email = screen.getByRole("switch", { name: "Show my university email" });
    expect(pct).toHaveAttribute("aria-labelledby");
    expect(email).toHaveAttribute("aria-labelledby");

    const moveDown = screen.getByRole("button", { name: "Move Projects down" });
    expect(moveDown.className).toContain("size-8");
  });
});

describe("UX-080: Tap targets >= 24px", () => {
  it("sizes SkillPicker chip remove buttons and compact Report triggers to at least 24px", () => {
    render(
      <div>
        <SkillPicker id="skills" label="Skills" options={[{ id: "react", name: "React" }]} value={["react"]} onChange={vi.fn()} max={5} />
        <ReportButton targetType="comment" targetId="c1" compact />
      </div>,
    );

    const removeBtn = screen.getByRole("button", { name: "Remove React" });
    expect(removeBtn.className).toContain("size-[24px]");

    const compactReport = screen.getByRole("button", { name: "Report" });
    expect(compactReport.className).toContain("min-h-[24px]");
    expect(compactReport.className).toContain("min-w-[24px]");
  });
});

describe("UX-112: Post survey strip screen-reader context", () => {
  it("labels Yes and No buttons with the survey question and groups them", () => {
    const question = "Did this post show real project work?";
    render(
      <SurveyStrip
        postId="p1"
        survey={{ question, myAnswer: null, canChange: true }}
        shownAt={0}
        qualified
        publicLine={null}
      />,
    );

    expect(screen.getByRole("group", { name: question })).toBeInTheDocument();
    expect(screen.getByRole("button", { name: `Yes: ${question}` })).toBeInTheDocument();
    expect(screen.getByRole("button", { name: `No: ${question}` })).toBeInTheDocument();
  });
});

describe("UX-122: Command menu shortcut label matches visible hint", () => {
  it("derives visible hint, aria-label, and aria-keyshortcuts from the same platform check", () => {
    expect(isApplePlatform("Linux x86_64", "Mozilla/5.0 (X11; Linux x86_64)")).toBe(false);
    expect(isApplePlatform("Win32", "Mozilla/5.0 (Windows NT 10.0)")).toBe(false);
    expect(isApplePlatform("MacIntel", "Mozilla/5.0 (Macintosh)")).toBe(true);

    expect(commandShortcutMeta(false)).toEqual({
      hint: "Ctrl K",
      ariaLabel: "Search or jump to… Ctrl K",
      keyShortcut: "Control+K",
    });
    expect(commandShortcutMeta(true)).toEqual({
      hint: "⌘K",
      ariaLabel: "Search or jump to… ⌘K",
      keyShortcut: "Meta+K",
    });
    expect(commandShortcutMeta(null)).toEqual({
      hint: null,
      ariaLabel: "Search or jump to…",
      keyShortcut: undefined,
    });
  });

  it("announces Ctrl K on Linux and never leaks ⌘K on Linux or SSR", () => {
    const ssrHtml = renderToString(<CommandMenu items={[]} />);
    expect(ssrHtml).not.toContain("⌘K");

    const origPlatform = Object.getOwnPropertyDescriptor(Navigator.prototype, "platform");
    Object.defineProperty(Navigator.prototype, "platform", { configurable: true, get: () => "Linux x86_64" });
    try {
      const { unmount } = render(<CommandMenu items={[]} />);
      const trigger = screen.getByTestId("command-trigger");
      expect(trigger).toHaveAttribute("aria-label", "Search or jump to… Ctrl K");
      expect(trigger).toHaveAttribute("aria-keyshortcuts", "Control+K");
      expect(trigger.querySelector("kbd")?.textContent).toBe("Ctrl K");
      expect(trigger.textContent).not.toContain("⌘K");
      unmount();

      Object.defineProperty(Navigator.prototype, "platform", { configurable: true, get: () => "MacIntel" });
      render(<CommandMenu items={[]} />);
      const macTrigger = screen.getByTestId("command-trigger");
      expect(macTrigger).toHaveAttribute("aria-label", "Search or jump to… ⌘K");
      expect(macTrigger).toHaveAttribute("aria-keyshortcuts", "Meta+K");
      expect(macTrigger.querySelector("kbd")?.textContent).toBe("⌘K");
    } finally {
      if (origPlatform) Object.defineProperty(Navigator.prototype, "platform", origPlatform);
    }
  });
});

describe("UX-145: /ventures/new moves focus to first invalid field", () => {
  it("focuses the title field when title validation fails", async () => {
    createVentureMock.mockResolvedValue({
      ok: false,
      code: "invalid_input",
      message: "Check the highlighted fields.",
      fields: {
        title: "Give it a title of at least 3 characters.",
        description: "Describe what you're building.",
      },
    });

    render(<VentureForm skills={[]} defaultType="project" />);
    const submit = screen.getByRole("button", { name: "Create project" });
    submit.focus();
    fireEvent.click(submit);

    const title = screen.getByLabelText("Title");
    await waitFor(() => {
      expect(title).toHaveAttribute("aria-invalid", "true");
      expect(document.activeElement).toBe(title);
    });
  });

  it("focuses the description field when title is valid and description fails", async () => {
    createVentureMock.mockResolvedValue({
      ok: false,
      code: "invalid_input",
      message: "Check the highlighted fields.",
      fields: {
        description: "Describe what you're building.",
      },
    });

    render(<VentureForm skills={[]} defaultType="project" />);
    const submit = screen.getByRole("button", { name: "Create project" });
    submit.focus();
    fireEvent.click(submit);

    const description = screen.getByLabelText("What are you building?");
    await waitFor(() => {
      expect(description).toHaveAttribute("aria-invalid", "true");
      expect(document.activeElement).toBe(description);
    });
  });
});

describe("UX-151: Post ⋯ menu arrow-key roving focus", () => {
  it("supports role=menu/menuitem, ArrowDown/ArrowUp/Home/End roving focus, and Esc focus return", () => {
    render(<ViewerActions postId="p1" authorUsername="ali" authorName="Ali Khan" onChange={vi.fn()} />);

    const trigger = screen.getByRole("button", { name: "More for this post" });
    expect(trigger).toHaveAttribute("aria-haspopup", "menu");
    expect(trigger).toHaveAttribute("aria-expanded", "false");

    // ArrowDown on trigger opens the menu and focuses the first item.
    trigger.focus();
    fireEvent.keyDown(trigger, { key: "ArrowDown" });

    const menu = screen.getByRole("menu");
    const items = screen.getAllByRole("menuitem");
    expect(items.map((el) => el.textContent?.trim())).toEqual(["Not for me", "Mute Ali", "Report"]);
    expect(document.activeElement).toBe(items[0]);
    expect(items[0]).toHaveAttribute("tabindex", "0");
    expect(items[1]).toHaveAttribute("tabindex", "-1");

    // ArrowDown advances and wraps.
    fireEvent.keyDown(menu, { key: "ArrowDown" });
    expect(document.activeElement).toBe(items[1]);
    fireEvent.keyDown(menu, { key: "ArrowDown" });
    expect(document.activeElement).toBe(items[2]);
    fireEvent.keyDown(menu, { key: "ArrowDown" });
    expect(document.activeElement).toBe(items[0]);

    // ArrowUp wraps to the last item; Home and End jump to first and last.
    fireEvent.keyDown(menu, { key: "ArrowUp" });
    expect(document.activeElement).toBe(items[2]);
    fireEvent.keyDown(menu, { key: "Home" });
    expect(document.activeElement).toBe(items[0]);
    fireEvent.keyDown(menu, { key: "End" });
    expect(document.activeElement).toBe(items[2]);

    // Escape closes the menu and returns focus to the ⋯ trigger.
    fireEvent.keyDown(menu, { key: "Escape" });
    expect(trigger).toHaveAttribute("aria-expanded", "false");
    expect(document.activeElement).toBe(trigger);
  });
});
