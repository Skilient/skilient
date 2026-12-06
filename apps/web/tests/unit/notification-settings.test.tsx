// @vitest-environment jsdom
import { act, cleanup, fireEvent, render, screen, waitFor, within } from "@testing-library/react";
import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";
import { NotificationPrefsList } from "@/components/notifications/notification-prefs";
import { PushSettings } from "@/components/notifications/push-settings";
import { Toaster, useToast } from "@/components/ui/toast";
import { DEFAULT_PORTALS } from "@/lib/auth/gate";
import type { NotificationSetting } from "@/lib/data/notifications";
import {
  countNotificationsByGroup,
  filterNotificationCategories,
  filterNotificationsByGroup,
  isNotificationCategoryVisible,
} from "@/lib/notifications/categories";

const setNotificationPref = vi.fn();
const getPushKey = vi.fn();
const savePushSubscription = vi.fn();
const deletePushSubscription = vi.fn();
const setPushPref = vi.fn();
const pushSupported = vi.fn();
const currentSubscription = vi.fn();
const subscribeThisDevice = vi.fn();

vi.mock("next/navigation", () => ({
  useRouter: () => ({ push: vi.fn(), refresh: vi.fn() }),
}));

vi.mock("@/lib/actions/notifications", () => ({
  setNotificationPref: (...args: unknown[]) => setNotificationPref(...args),
}));

vi.mock("@/lib/actions/community", () => ({
  getPushKey: (...args: unknown[]) => getPushKey(...args),
  savePushSubscription: (...args: unknown[]) => savePushSubscription(...args),
  deletePushSubscription: (...args: unknown[]) => deletePushSubscription(...args),
  setPushPref: (...args: unknown[]) => setPushPref(...args),
}));

vi.mock("@/lib/pwa/client", () => ({
  pushSupported: (...args: unknown[]) => pushSupported(...args),
  currentSubscription: (...args: unknown[]) => currentSubscription(...args),
  subscribeThisDevice: (...args: unknown[]) => subscribeThisDevice(...args),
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

describe("Notification type filter groups (UX-081)", () => {
  it("groups and counts every category cleanly", () => {
    const sample = [
      { id: "1", category: "friend_requests" },
      { id: "2", category: "comments" },
      { id: "3", category: "mentions" },
      { id: "4", category: "societies" },
      { id: "5", category: "record" },
      { id: "6", category: "applications" },
      { id: "7", category: "billing" },
    ];
    expect(countNotificationsByGroup(sample)).toEqual({
      all: 7,
      social: 1,
      posts: 2,
      societies: 1,
      ventures: 1,
      record: 1,
      account: 1,
    });
    expect(filterNotificationsByGroup(sample, "posts").map((x) => x.id)).toEqual(["2", "3"]);
    expect(filterNotificationsByGroup(sample, "record").map((x) => x.id)).toEqual(["5"]);
    expect(filterNotificationsByGroup(sample, "all")).toHaveLength(7);
  });
});

describe("PushSettings failure diagnostics & next steps (UX-036)", () => {
  beforeEach(() => {
    getPushKey.mockReset();
    savePushSubscription.mockReset();
    deletePushSubscription.mockReset();
    setPushPref.mockReset();
    pushSupported.mockReturnValue(true);
    currentSubscription.mockResolvedValue(null);
    subscribeThisDevice.mockReset();
    Object.defineProperty(window, "isSecureContext", { configurable: true, value: true });
    Object.defineProperty(window, "Notification", {
      configurable: true,
      value: { permission: "default" },
    });
  });

  it("explains missing VAPID key config and offers email notifications as next step", async () => {
    getPushKey.mockResolvedValue({ ok: false, code: "not_configured", message: "Phone notifications aren't set up yet." });

    render(<PushSettings devices={0} categories={[]} />);
    await waitFor(() => expect(screen.getByRole("button", { name: "Turn on for this device" })).toBeInTheDocument());

    await act(async () => {
      fireEvent.click(screen.getByRole("button", { name: "Turn on for this device" }));
    });
    expect(screen.getByText(/missing push key/i)).toBeInTheDocument();
    expect(screen.getByText(/email notifications below/i)).toBeInTheDocument();
  });

  it("handles browser subscribe errors (AbortError) cleanly instead of crashing", async () => {
    getPushKey.mockResolvedValue({ ok: true, data: "B".repeat(87) });
    const abortErr = new Error("Registration failed - push service error");
    abortErr.name = "AbortError";
    subscribeThisDevice.mockRejectedValue(abortErr);

    render(<PushSettings devices={0} categories={[]} />);
    await waitFor(() => expect(screen.getByRole("button", { name: "Turn on for this device" })).toBeInTheDocument());

    await act(async () => {
      fireEvent.click(screen.getByRole("button", { name: "Turn on for this device" }));
    });
    expect(screen.getByText(/push service couldn't be reached/i)).toBeInTheDocument();
    expect(screen.getByText(/try another browser/i)).toBeInTheDocument();
  });

  it("moves to blocked state with site-settings instructions when permission is denied", async () => {
    getPushKey.mockResolvedValue({ ok: true, data: "B".repeat(87) });
    subscribeThisDevice.mockResolvedValue("denied");

    render(<PushSettings devices={0} categories={[]} />);
    await waitFor(() => expect(screen.getByRole("button", { name: "Turn on for this device" })).toBeInTheDocument());

    await act(async () => {
      fireEvent.click(screen.getByRole("button", { name: "Turn on for this device" }));
    });
    expect(screen.getByTestId("push-device")).toHaveAttribute("data-state", "blocked");
    expect(screen.getByText(/browser's site settings/i)).toBeInTheDocument();
  });

  it("explains unsupported browsers and iOS Home Screen requirement", async () => {
    pushSupported.mockReturnValue(false);

    render(<PushSettings devices={0} categories={[]} />);
    await waitFor(() => expect(screen.getByTestId("push-device")).toHaveAttribute("data-state", "unsupported"));
    expect(screen.getByText(/Add to Home Screen/i)).toBeInTheDocument();
  });

  it("explains insecure HTTP context requirement", async () => {
    Object.defineProperty(window, "isSecureContext", { configurable: true, value: false });

    render(<PushSettings devices={0} categories={[]} />);
    await waitFor(() => expect(screen.getByTestId("push-device")).toHaveAttribute("data-state", "insecure"));
    expect(screen.getByText(/secure HTTPS connection/i)).toBeInTheDocument();
  });
});
