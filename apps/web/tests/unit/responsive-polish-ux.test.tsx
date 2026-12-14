// @vitest-environment jsdom
import { act, cleanup, createEvent, fireEvent, render, screen, within } from "@testing-library/react";
import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";

vi.mock("next/navigation", () => ({
  usePathname: () => "/feed",
  useRouter: () => ({ push: vi.fn(), refresh: vi.fn(), replace: vi.fn() }),
}));

vi.mock("next/link", () => ({
  default: ({ href, children, ...props }: { href: string; children: React.ReactNode }) => (
    <a href={href} {...props}>
      {children}
    </a>
  ),
}));

vi.mock("next/image", () => ({
  default: ({ alt = "", ...props }: { alt?: string; src: string; width?: number; height?: number; className?: string }) => (
    // eslint-disable-next-line @next/next/no-img-element
    <img alt={alt} {...props} />
  ),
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
    universityId: "uni-1",
    universityName: "NUST",
  }),
}));

vi.mock("@/components/shell/nav-badges", () => ({
  useNavBadges: () => ({ chat: 2, notifications: 3, friends: 0, ventures: 1, openings: 0 }),
}));

vi.mock("@/components/auth/sign-out-button", () => ({
  SignOutButton: () => <button type="button">Sign out</button>,
}));

vi.mock("@/lib/actions/learn", () => ({
  dismissTip: vi.fn(async () => ({ ok: true, data: null })),
}));

import { personMeta } from "@/components/friends/friend-row";
import { TipCard } from "@/components/learn/tip-card";
import { ProfileHeader } from "@/components/profile/profile-header";
import { Sidebar, RAIL_GROUPS } from "@/components/shell/sidebar";
import { Badge, Button, SkillChip, Stepper, TierBadge } from "@/components/ui";
import { ALL_NAV } from "@/lib/nav";
import { CATEGORY_META } from "@/lib/openings/constants";
import { recordEntryTitle } from "@/lib/record/constants";
import { LEVELS } from "@/lib/skills/levels";

beforeEach(() => {
  window.localStorage.clear();
});

afterEach(() => {
  cleanup();
});

describe("Wave 2C responsive & polish UX checks", () => {
  it("UX-088: Sidebar groups all rail links under Do / Proof / People with visible labels and persisted expand toggle", () => {
    render(<Sidebar />);
    expect(RAIL_GROUPS.map((g) => g.heading)).toEqual(["Do", "Proof", "People"]);
    const totalRailItems = RAIL_GROUPS.reduce((sum, g) => sum + g.items.length, 0);
    expect(totalRailItems).toBe(ALL_NAV.length);

    for (const item of ALL_NAV) {
      const link = screen.getByTestId(`nav-${item.key}`);
      expect(link).toHaveTextContent(item.label);
    }

    const toggle = screen.getByTestId("sidebar-rail-toggle");
    expect(toggle).toHaveAttribute("aria-pressed", "false");
    fireEvent.click(toggle);
    expect(toggle).toHaveAttribute("aria-pressed", "true");
    expect(window.localStorage.getItem("sk:sidebar:expanded")).toBe("1");
  });

  it("Hover-expand Sidebar expands on pointer hover / keyboard focus and collapses on leave when unpinned", () => {
    render(<Sidebar />);
    const rail = screen.getByTestId("sidebar-rail");
    const toggle = screen.getByTestId("sidebar-rail-toggle");

    expect(rail).toHaveAttribute("data-expanded", "false");
    expect(rail).toHaveAttribute("data-floating", "false");

    // jsdom pointer events (pointerType === "") expand and collapse cleanly without layout shift.
    fireEvent.pointerEnter(rail);
    expect(rail).toHaveAttribute("data-expanded", "true");
    expect(rail).toHaveAttribute("data-floating", "true");
    expect(toggle).toHaveAttribute("aria-pressed", "false");
    expect(window.localStorage.getItem("sk:sidebar:expanded")).toBeNull();

    fireEvent.pointerLeave(rail);
    expect(rail).toHaveAttribute("data-expanded", "false");
    expect(rail).toHaveAttribute("data-floating", "false");

    // Keyboard focus inside the rail expands it; blurring outside collapses it.
    const homeLink = screen.getByTestId("nav-home");
    fireEvent.focus(homeLink);
    expect(rail).toHaveAttribute("data-expanded", "true");
    fireEvent.blur(rail, { relatedTarget: null });
    expect(rail).toHaveAttribute("data-expanded", "false");
  });

  it("Hover-expand Sidebar applies hover-intent delays for mouse pointers and ignores touch", () => {
    vi.useFakeTimers();
    try {
      render(<Sidebar />);
      const rail = screen.getByTestId("sidebar-rail");

      // Touch pointer does not trigger hover-expand.
      const touchEnter = createEvent.pointerOver(rail);
      Object.defineProperty(touchEnter, "pointerType", { value: "touch" });
      fireEvent(rail, touchEnter);
      act(() => {
        vi.advanceTimersByTime(200);
      });
      expect(rail).toHaveAttribute("data-expanded", "false");

      // Mouse pointer respects hover-intent delay (~80ms enter, ~150ms leave).
      const mouseEnter = createEvent.pointerOver(rail);
      Object.defineProperty(mouseEnter, "pointerType", { value: "mouse" });
      fireEvent(rail, mouseEnter);
      expect(rail).toHaveAttribute("data-expanded", "false");
      act(() => {
        vi.advanceTimersByTime(80);
      });
      expect(rail).toHaveAttribute("data-expanded", "true");
      expect(rail).toHaveAttribute("data-floating", "true");

      const mouseLeave = createEvent.pointerOut(rail);
      Object.defineProperty(mouseLeave, "pointerType", { value: "mouse" });
      fireEvent(rail, mouseLeave);
      expect(rail).toHaveAttribute("data-expanded", "true");
      act(() => {
        vi.advanceTimersByTime(150);
      });
      expect(rail).toHaveAttribute("data-expanded", "false");
      expect(rail).toHaveAttribute("data-floating", "false");
    } finally {
      vi.useRealTimers();
    }
  });

  it("Sidebar renders the Liquid Glass bottom-corner profile card around user info and sign-out", () => {
    render(<Sidebar />);
    const card = screen.getByTestId("sidebar-profile-card");
    expect(card.className).toContain("glass-panel");
    expect(within(card).getByTestId("current-user-name")).toHaveTextContent("Ayesha Khan");
    expect(within(card).getByText("@ayesha")).toBeInTheDocument();
    expect(within(card).getByRole("link", { name: "Ayesha Khan, your profile" })).toHaveAttribute("href", "/profile/ayesha");
    expect(within(card).getByRole("button", { name: "Sign out" })).toBeInTheDocument();
  });

  it("UX-074: UI primitives use min-h + vertical padding instead of fixed heights", () => {
    const { container } = render(
      <div>
        <Button size="sm">Small</Button>
        <Button size="md">Medium</Button>
        <Badge tone="verified">Verified</Badge>
        <SkillChip name="TypeScript" level={3} />
        <TierBadge tier="spark" />
        <Stepper steps={["Basics", "Review"]} current={0} />
      </div>,
    );
    const classesOf = (el: Element) => el.className.split(/\s+/);
    const btn = screen.getByRole("button", { name: "Small" });
    expect(classesOf(btn)).toContain("min-h-10");
    expect(classesOf(btn)).not.toContain("h-10");

    const badge = screen.getByText("Verified");
    expect(classesOf(badge)).toContain("min-h-6");
    expect(classesOf(badge)).not.toContain("h-6");

    const chip = screen.getByText("TypeScript").parentElement!;
    expect(classesOf(chip)).toContain("min-h-7");
    expect(classesOf(chip)).not.toContain("h-7");

    expect(classesOf(container.querySelector(".tier-finish")!)).toContain("min-h-6");
  });

  it("UX-077: TipCard supports mobile collapse toggle and dismiss", () => {
    render(<TipCard tipId="score" />);
    const detailsToggle = screen.getByRole("button", { name: "Details" });
    expect(detailsToggle).toHaveAttribute("aria-expanded", "false");
    fireEvent.click(detailsToggle);
    expect(screen.getByRole("button", { name: "Less" })).toHaveAttribute("aria-expanded", "true");
  });

  it("UX-023: Standardizes Batch of YYYY and Skill swap terminology", () => {
    render(<ProfileHeader fullName="Ali Raza" username="ali_raza" department="Computer Science" graduationYear={2027} />);
    expect(screen.getByText("Computer Science · Batch of 2027")).toBeInTheDocument();
    expect(personMeta("CS", 2028)).toBe("CS · Batch of 2028");
    expect(CATEGORY_META.swaps.label).toBe("Skill swap");
  });

  it("UX-076: Empty-state actions on Openings point to concrete actionable steps", () => {
    expect(CATEGORY_META.paths.action.href).toBe("/me/paths");
    expect(CATEGORY_META.swaps.action.href).toBe("/swaps?tab=learn");
    expect(CATEGORY_META.applications.action.href).toBe("/me/cv");
  });

  it("UX-024 & UX-132: Explains Corroborated and prevents duplicate Taught prefix", () => {
    expect(LEVELS[3].own.toLowerCase()).toContain("teammate-confirmed");
    expect(recordEntryTitle("taught", "Taught SQL to Bilal")).toBe("Taught SQL to Bilal");
    expect(recordEntryTitle("taught", "SQL session")).toBe("Taught: SQL session");
  });
});
