// @vitest-environment jsdom
import { cleanup, fireEvent, render, screen } from "@testing-library/react";
import { afterEach, describe, expect, it, vi } from "vitest";

vi.mock("next/navigation", () => ({
  useRouter: () => ({ refresh: vi.fn(), push: vi.fn() }),
}));
vi.mock("@/lib/actions/chat", () => ({
  openDm: vi.fn(async () => ({ ok: true, data: null })),
}));
vi.mock("@/lib/actions/friends", () => ({
  sendFriendRequest: vi.fn(async () => ({ ok: true, data: null })),
  cancelFriendRequest: vi.fn(async () => ({ ok: true, data: null })),
  respondFriendRequest: vi.fn(async () => ({ ok: true, data: null })),
  unfriend: vi.fn(async () => ({ ok: true, data: null })),
  blockUser: vi.fn(async () => ({ ok: true, data: null })),
  unblockUser: vi.fn(async () => ({ ok: true, data: null })),
}));

import { ProfileFriendActions } from "@/components/friends/profile-friend-actions";
import { ProfileViewAs } from "@/components/profile/profile-view-as";
import { canAudienceViewFullProfile, restrictedProfileNote } from "@/lib/profile/visibility-copy";

afterEach(cleanup);

describe("Profile stranger and friend actions (UX-034, UX-035)", () => {
  it("shows a disabled Message button with friends-only hint for strangers (UX-034)", () => {
    render(<ProfileFriendActions username="hamza" fullName="Hamza Khan" state="none" requestId={null} />);
    const messageBtn = screen.getByTestId("disabled-message-btn") as HTMLButtonElement;
    expect(messageBtn.disabled).toBe(true);
    expect(screen.getByTestId("message-friends-only-hint").textContent).toContain("Only friends can message. Add friend first.");
  });

  it("hides Unfriend and Block inside a compact overflow menu on friend profiles (UX-035)", () => {
    render(<ProfileFriendActions username="hamza" fullName="Hamza Khan" state="friends" requestId={null} />);
    expect(screen.getByRole("button", { name: "Message" })).toBeTruthy();
    expect(screen.queryByRole("menuitem", { name: "Unfriend" })).toBeNull();
    expect(screen.queryByRole("menuitem", { name: "Block" })).toBeNull();

    fireEvent.click(screen.getByTestId("friend-overflow-trigger"));
    expect(screen.getByRole("menuitem", { name: "Unfriend" })).toBeTruthy();
    expect(screen.getByRole("menuitem", { name: "Block" })).toBeTruthy();
  });
});

describe("Restricted profile visibility copy (UX-052)", () => {
  it("matches the actual friends-only vs university-only visibility setting", () => {
    expect(restrictedProfileNote("Aisha Ali", "friends")).toBe("Aisha Ali shares their full profile with friends only.");
    expect(restrictedProfileNote("Aisha Ali", "university")).toBe("Aisha Ali shares their full profile with students at their university only.");
    expect(restrictedProfileNote("Aisha Ali", null)).toContain("university or friends");
  });
});

describe("Profile View as preview switcher (UX-155)", () => {
  it("computes full vs restricted visibility per audience", () => {
    expect(canAudienceViewFullProfile("friends", "own")).toBe(true);
    expect(canAudienceViewFullProfile("friends", "friend")).toBe(true);
    expect(canAudienceViewFullProfile("friends", "university")).toBe(false);
    expect(canAudienceViewFullProfile("friends", "anyone")).toBe(false);
    expect(canAudienceViewFullProfile("university", "university")).toBe(true);
    expect(canAudienceViewFullProfile("university", "anyone")).toBe(false);
    expect(canAudienceViewFullProfile("global", "anyone")).toBe(true);
  });

  it("switches between owner, visitor and restricted previews", () => {
    render(
      <ProfileViewAs
        visibility="friends"
        ownerHeader={<div>OWNER_HEADER</div>}
        visitorHeader={<div>VISITOR_HEADER</div>}
        restrictedHeader={<div>RESTRICTED_HEADER</div>}
        tabs={<div>TABS</div>}
      >
        <div>BODY</div>
      </ProfileViewAs>,
    );
    expect(screen.getByText("OWNER_HEADER")).toBeTruthy();
    expect(screen.getByText("BODY")).toBeTruthy();

    fireEvent.click(screen.getByRole("button", { name: "Friend" }));
    expect(screen.getByText("VISITOR_HEADER")).toBeTruthy();
    expect(screen.getByText("BODY")).toBeTruthy();

    fireEvent.click(screen.getByRole("button", { name: "Anyone" }));
    expect(screen.getByText("RESTRICTED_HEADER")).toBeTruthy();
    expect(screen.queryByText("BODY")).toBeNull();
  });
});
