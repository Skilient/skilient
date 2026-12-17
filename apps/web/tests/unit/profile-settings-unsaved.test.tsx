// @vitest-environment jsdom
import { act, cleanup, fireEvent, render, screen, waitFor } from "@testing-library/react";
import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";
import { UnsavedChangesProvider } from "@/components/ui/unsaved-changes";

class ResizeObserverStub {
  observe() {}
  unobserve() {}
  disconnect() {}
}
if (typeof globalThis.ResizeObserver === "undefined") {
  globalThis.ResizeObserver = ResizeObserverStub as unknown as typeof ResizeObserver;
}

const push = vi.fn();
const refresh = vi.fn();
const updateProfile = vi.fn();

vi.mock("next/navigation", () => ({
  useRouter: () => ({ push, refresh }),
  usePathname: () => "/settings/profile",
}));

vi.mock("@/lib/actions/profile", () => ({
  updateProfile: (...args: unknown[]) => updateProfile(...args),
  checkUsername: vi.fn().mockResolvedValue({ ok: true, data: { available: true } }),
  setProfileImage: vi.fn(),
  removeProfileImage: vi.fn(),
}));

import { ProfileSettingsForm } from "@/app/(app)/settings/profile/profile-settings-form";

const BASE_VALUES = {
  fullName: "Amir Khan",
  username: "amir_khan",
  bio: "CS student",
  department: "Computer Science",
  programme: "BS Computer Science",
  graduationYear: 2027,
  campus: "Islamabad",
  visibility: "university" as const,
  recruiterVisible: false,
  recruiterPortal: false,
  lookingFor: [],
};

describe("ProfileSettingsForm unsaved changes guard (UX-049)", () => {
  afterEach(() => {
    cleanup();
  });

  beforeEach(() => {
    push.mockReset();
    refresh.mockReset();
    updateProfile.mockReset();
  });

  it("warns via ConfirmDialog and beforeunload when navigating away with unsaved edits", () => {
    render(
      <UnsavedChangesProvider showBanner={false}>
        {/* eslint-disable-next-line @next/next/no-html-link-for-pages -- a plain link on purpose: the test drives a full-page navigation */}
        <a href="/settings">Settings</a>
        <ProfileSettingsForm values={BASE_VALUES} universityName="NUST" avatarUrl={null} coverUrl={null} />
      </UnsavedChangesProvider>,
    );

    // Clean form does not block navigation or beforeunload
    const cleanUnload = new Event("beforeunload", { cancelable: true });
    window.dispatchEvent(cleanUnload);
    expect(cleanUnload.defaultPrevented).toBe(false);

    // Editing a field marks the form dirty
    fireEvent.change(screen.getByLabelText("Intro"), { target: { value: "Building distributed systems" } });

    const dirtyUnload = new Event("beforeunload", { cancelable: true });
    window.dispatchEvent(dirtyUnload);
    expect(dirtyUnload.defaultPrevented).toBe(true);

    // Clicking an internal link opens ConfirmDialog instead of navigating silently
    fireEvent.click(screen.getByRole("link", { name: "Settings" }));
    expect(screen.getByRole("dialog")).toHaveTextContent("Leave without saving?");
    expect(push).not.toHaveBeenCalled();

    // Staying closes dialog without leaving
    fireEvent.click(screen.getByRole("button", { name: "Stay" }));
    expect(screen.queryByRole("dialog")).toBeNull();
    expect(push).not.toHaveBeenCalled();

    // Confirming leave navigates to the target link
    fireEvent.click(screen.getByRole("link", { name: "Settings" }));
    fireEvent.click(screen.getByRole("button", { name: "Leave page" }));
    expect(push).toHaveBeenCalledWith("/settings");
  });

  it("shows pending state while saving and clears dirty state on success", async () => {
    let resolveSave!: (value: { ok: true; data: undefined }) => void;
    updateProfile.mockReturnValue(
      new Promise((resolve) => {
        resolveSave = resolve;
      }),
    );

    render(
      <UnsavedChangesProvider showBanner={false}>
        {/* eslint-disable-next-line @next/next/no-html-link-for-pages -- a plain link on purpose: the test drives a full-page navigation */}
        <a href="/settings">Settings</a>
        <ProfileSettingsForm values={BASE_VALUES} universityName="NUST" avatarUrl={null} coverUrl={null} />
      </UnsavedChangesProvider>,
    );

    fireEvent.change(screen.getByLabelText("Intro"), { target: { value: "Updated bio" } });
    fireEvent.click(screen.getByRole("button", { name: "Save changes" }));

    await waitFor(() => {
      const btn = screen.getByRole("button", { name: "Saving…" });
      expect(btn).toBeDisabled();
      expect(btn).toHaveAttribute("aria-busy", "true");
    });

    await act(async () => {
      resolveSave({ ok: true, data: undefined });
    });

    await waitFor(() => {
      expect(screen.getByText("Saved.")).toBeInTheDocument();
    });

    // Clean again after save
    const postSaveUnload = new Event("beforeunload", { cancelable: true });
    window.dispatchEvent(postSaveUnload);
    expect(postSaveUnload.defaultPrevented).toBe(false);
  });
});
