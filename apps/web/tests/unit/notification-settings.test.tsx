// @vitest-environment jsdom
import { act, cleanup, fireEvent, render, screen, waitFor, within } from "@testing-library/react";
import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";
import { NotificationPrefsList } from "@/components/notifications/notification-prefs";
import { Toaster, useToast } from "@/components/ui/toast";
import { DEFAULT_PORTALS } from "@/lib/auth/gate";
import type { NotificationSetting } from "@/lib/data/notifications";
import { filterNotificationCategories, isNotificationCategoryVisible } from "@/lib/notifications/categories";

const setNotificationPref = vi.fn();
vi.mock("@/lib/actions/notifications", () => ({
  setNotificationPref: (...args: unknown[]) => setNotificationPref(...args),
}));

const ALL_CATEGORIES = [
  "friend_requests",
  "applications",
  "invites",
  "ownership",
  "team",
  "comments",
  "mentions",
  "messages",
  "account",
  "feedback",
  "trust",
  "faculty",
  "contact_requests",
  "job_updates",
  "recruiting",
  "university",
  "societies",
  "record",
  "growth",
  "billing",
].map((category) => ({ category }));

const SAMPLE_SETTINGS: NotificationSetting[] = [
  {
    category: "friend_requests",
    label: "Friend requests",
    description: "Someone asks to be your friend.",
    channel: "instant_email",
    allowInstant: true,
  },
  {
    category: "team",
    label: "Your teams",
    description: "People joining or leaving your ventures.",
    channel: "off",
    allowInstant: false,
  },
  {
    category: "comments",
    label: "Comments",
    description: "Comments on your posts and replies.",
    channel: "digest",
    allowInstant: false,
  },
  {
    category: "billing",
    label: "Billing",
    description: "Receipts and invoices.",
    channel: "instant_email",
    allowInstant: true,
  },
];

function DedupeHarness() {
  const toast = useToast();
  return (
    <div>
      <button
        type="button"
        onClick={() => {
          for (let i = 1; i <= 19; i += 1) {
            toast({ dedupeKey: "prefs", title: "Saved", description: `Update ${i}`, tone: "success" });
          }
        }}
      >
        Burst deduped
      </button>
      <button
        type="button"
        onClick={() => {
          toast({ title: "Notice A" });
          toast({ title: "Notice B" });
        }}
      >
        Push distinct
      </button>
    </div>
  );
}

afterEach(cleanup);

describe("notification category portal gating (UX-048)", () => {
  it("hides recruiter and university categories under the student-first default", () => {
    const visible = filterNotificationCategories(ALL_CATEGORIES, DEFAULT_PORTALS).map((c) => c.category);
    expect(visible).not.toContain("contact_requests");
    expect(visible).not.toContain("job_updates");
    expect(visible).not.toContain("recruiting");
    expect(visible).not.toContain("university");
    expect(visible).toContain("faculty");
    expect(visible).toContain("friend_requests");
    expect(visible).toContain("applications");
    expect(visible).toContain("societies");
    expect(visible).toContain("record");
    expect(visible).toContain("growth");
    expect(visible).toContain("billing");
  });

  it("shows recruiter categories when the recruiter portal is enabled", () => {
    const portals = { recruiter: true, university: false, faculty: true };
    const visible = filterNotificationCategories(ALL_CATEGORIES, portals).map((c) => c.category);
    expect(visible).toContain("contact_requests");
    expect(visible).toContain("job_updates");
    expect(visible).toContain("recruiting");
    expect(visible).not.toContain("university");
  });

  it("gates university and faculty categories by their respective flags", () => {
    expect(isNotificationCategoryVisible("university", { recruiter: false, university: true, faculty: true })).toBe(true);
    expect(isNotificationCategoryVisible("faculty", { recruiter: false, university: false, faculty: false })).toBe(false);
  });
});

describe("Toaster dedupeKey (UX-048)", () => {
  it("replaces active toasts sharing a dedupeKey instead of stacking 19 duplicates", () => {
    render(
      <Toaster>
        <DedupeHarness />
      </Toaster>,
    );

    fireEvent.click(screen.getByRole("button", { name: "Burst deduped" }));
    expect(screen.getAllByTestId("toast-card")).toHaveLength(1);
    expect(within(screen.getByTestId("toast-card")).getByText("Saved")).toBeTruthy();
    expect(within(screen.getByTestId("toast-card")).getByText("Update 19")).toBeTruthy();
    expect(screen.queryByText("Update 1")).toBeNull();

    fireEvent.click(screen.getByRole("button", { name: "Push distinct" }));
    expect(screen.getAllByTestId("toast-card")).toHaveLength(3);
    expect(screen.getByText("Notice A")).toBeTruthy();
    expect(screen.getByText("Notice B")).toBeTruthy();
  });
});

describe("NotificationPrefsList coalesced saving (UX-048)", () => {
  beforeEach(() => {
    setNotificationPref.mockReset();
  });

  it("coalesces multiple preference changes into one Saved toast and a single active row status", async () => {
    setNotificationPref.mockResolvedValue({ ok: true, data: null });

    render(
      <Toaster>
        <NotificationPrefsList settings={SAMPLE_SETTINGS} />
      </Toaster>,
    );

    const friends = screen.getByTestId("pref-friend_requests");
    const team = screen.getByTestId("pref-team");
    const comments = screen.getByTestId("pref-comments");

    await act(async () => {
      fireEvent.click(within(friends).getByRole("radio", { name: "Daily digest" }));
    });
    await waitFor(() => {
      expect(within(friends).getByRole("status").textContent).toBe("Saved: daily digest for friend requests.");
    });
    expect(screen.getAllByTestId("toast-card")).toHaveLength(1);

    await act(async () => {
      fireEvent.click(within(team).getByRole("radio", { name: "Daily digest" }));
    });
    await waitFor(() => {
      expect(within(team).getByRole("status").textContent).toBe("Saved: daily digest for your teams.");
    });
    expect(within(friends).getByRole("status").textContent).toBe("");
    expect(screen.getAllByTestId("toast-card")).toHaveLength(1);
    expect(within(screen.getByTestId("toast-card")).getByText("2 notification preferences updated.")).toBeTruthy();

    await act(async () => {
      fireEvent.click(within(comments).getByRole("radio", { name: "Off" }));
    });
    await waitFor(() => {
      expect(within(comments).getByRole("status").textContent).toBe("Saved: off for comments.");
    });
    expect(within(team).getByRole("status").textContent).toBe("");
    expect(screen.getAllByTestId("toast-card")).toHaveLength(1);
    expect(within(screen.getByTestId("toast-card")).getByText("3 notification preferences updated.")).toBeTruthy();
    expect(setNotificationPref).toHaveBeenCalledTimes(3);
  });

  it("rolls back and shows an inline error when saving fails without showing a Saved toast", async () => {
    setNotificationPref.mockResolvedValue({ ok: false, code: "server_error", message: "Could not save." });

    render(
      <Toaster>
        <NotificationPrefsList settings={SAMPLE_SETTINGS} />
      </Toaster>,
    );

    const friends = screen.getByTestId("pref-friend_requests");
    await act(async () => {
      fireEvent.click(within(friends).getByRole("radio", { name: "Off" }));
    });

    await waitFor(() => {
      expect(within(friends).getByText("Could not save.")).toBeTruthy();
    });
    expect((within(friends).getByRole("radio", { name: "Instant email" }) as HTMLInputElement).checked).toBe(true);
    expect(screen.queryByTestId("toast-card")).toBeNull();
  });
});
