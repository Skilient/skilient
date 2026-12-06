// @vitest-environment jsdom
import { act, cleanup, fireEvent, render, screen, waitFor } from "@testing-library/react";
import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";

const saveProfileStep = vi.fn();
const checkUsername = vi.fn();

vi.mock("@/lib/actions/onboarding", () => ({
  saveProfileStep: (...args: unknown[]) => saveProfileStep(...args),
  saveUniversityStep: vi.fn(),
  saveGithubStep: vi.fn(),
  saveSkillsStep: vi.fn(),
  saveLookingForStep: vi.fn(),
  finishOnboarding: vi.fn(),
}));

vi.mock("@/lib/actions/profile", () => ({
  checkUsername: (...args: unknown[]) => checkUsername(...args),
  setProfileImage: vi.fn(),
  removeProfileImage: vi.fn(),
}));

vi.mock("next/navigation", () => ({
  useRouter: () => ({ push: vi.fn(), refresh: vi.fn() }),
}));

import { ProfileStep, profileDraftKey } from "@/app/(app)/onboarding/[step]/steps";

describe("Onboarding ProfileStep draft persistence (UX-043)", () => {
  afterEach(() => {
    cleanup();
  });

  beforeEach(() => {
    window.sessionStorage.clear();
    saveProfileStep.mockReset();
    checkUsername.mockReset();
    checkUsername.mockResolvedValue({ ok: true, data: { available: true } });
  });

  it("preserves unsaved username and intro across unmount/remount (Back and return) and scopes by user", () => {
    const { unmount } = render(
      <ProfileStep userId="user-1" fullName="Sara Khan" username={null} bio={null} avatarUrl={null} />,
    );

    const usernameInput = screen.getByLabelText("Username") as HTMLInputElement;
    const bioInput = screen.getByLabelText("One-line intro (optional)") as HTMLTextAreaElement;

    fireEvent.change(usernameInput, { target: { value: "sara_dev" } });
    fireEvent.change(bioInput, { target: { value: "Building a campus transit tracker" } });

    expect(usernameInput.value).toBe("sara_dev");
    expect(bioInput.value).toBe("Building a campus transit tracker");
    expect(window.sessionStorage.getItem(profileDraftKey("user-1"))).not.toBeNull();

    // Simulate clicking Back (leaving /onboarding/profile) and returning
    unmount();

    const returned = render(
      <ProfileStep userId="user-1" fullName="Sara Khan" username={null} bio={null} avatarUrl={null} />,
    );
    expect((screen.getByLabelText("Username") as HTMLInputElement).value).toBe("sara_dev");
    expect((screen.getByLabelText("One-line intro (optional)") as HTMLTextAreaElement).value).toBe("Building a campus transit tracker");
    returned.unmount();

    // Another user does not see user-1's draft
    render(<ProfileStep userId="user-2" fullName="Bilal Ali" username={null} bio={null} avatarUrl={null} />);
    expect((screen.getByLabelText("Username") as HTMLInputElement).value).toBe("");
    expect((screen.getByLabelText("One-line intro (optional)") as HTMLTextAreaElement).value).toBe("");
  });

  it("keeps the draft on validation failure and clears it on successful submit", async () => {
    saveProfileStep.mockResolvedValueOnce({
      ok: false,
      code: "username_taken",
      message: "That username is taken.",
      fields: { username: "That username is taken. Try another." },
    });

    render(<ProfileStep userId="user-1" fullName="Sara Khan" username={null} bio={null} avatarUrl={null} />);
    fireEvent.change(screen.getByLabelText("Username"), { target: { value: "taken_name" } });
    fireEvent.change(screen.getByLabelText("One-line intro (optional)"), { target: { value: "My intro" } });

    fireEvent.click(screen.getByRole("button", { name: "Continue" }));
    await waitFor(() => {
      expect(screen.getByText("That username is taken. Try another.")).toBeInTheDocument();
      expect(screen.getByRole("button", { name: "Continue" })).toBeEnabled();
    });
    // Draft stays intact after failure
    expect(window.sessionStorage.getItem(profileDraftKey("user-1"))).toContain("taken_name");

    // Successful submit (or redirect returning undefined) clears the draft
    saveProfileStep.mockResolvedValueOnce({ ok: true, data: undefined });
    await act(async () => {
      fireEvent.click(screen.getByRole("button", { name: "Continue" }));
    });
    await waitFor(() => {
      expect(window.sessionStorage.getItem(profileDraftKey("user-1"))).toBeNull();
    });
  });
});
