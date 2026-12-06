// @vitest-environment jsdom
import { act, cleanup, fireEvent, render, screen, waitFor } from "@testing-library/react";
import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";
import { isEventOpenForRegistration, pickOpenUpcomingEvent, type UpcomingEventCandidate } from "@/lib/record/next-event";

const refresh = vi.fn();
const createRecordShareLink = vi.fn();
const revokeRecordShareLink = vi.fn();

vi.mock("next/navigation", () => ({
  useRouter: () => ({ push: vi.fn(), refresh }),
}));

vi.mock("@/lib/actions/record", () => ({
  createRecordShareLink: (...args: unknown[]) => createRecordShareLink(...args),
  revokeRecordShareLink: (...args: unknown[]) => revokeRecordShareLink(...args),
}));

import { RecordShare } from "@/components/record/record-share";
import { SigningRefresher } from "@/components/record/signing-refresher";

describe("My Record UX fixes (UX-027, UX-028, UX-029)", () => {
  afterEach(() => {
    cleanup();
    vi.useRealTimers();
  });

  beforeEach(() => {
    refresh.mockReset();
    createRecordShareLink.mockReset();
    revokeRecordShareLink.mockReset();
  });

  it("UX-027: SigningRefresher polls gently while entries are signing and stops once sealed", () => {
    vi.useFakeTimers();
    const { rerender } = render(<SigningRefresher active intervalMs={5000} maxTicks={3} />);

    act(() => {
      vi.advanceTimersByTime(5000);
    });
    expect(refresh).toHaveBeenCalledTimes(1);

    act(() => {
      vi.advanceTimersByTime(5000);
    });
    expect(refresh).toHaveBeenCalledTimes(2);

    // Once all entries seal (active=false), polling stops immediately.
    rerender(<SigningRefresher active={false} intervalMs={5000} maxTicks={3} />);
    act(() => {
      vi.advanceTimersByTime(20000);
    });
    expect(refresh).toHaveBeenCalledTimes(2);
  });

  it("UX-027: SigningRefresher stops polling after maxTicks and offers a manual retry button", () => {
    vi.useFakeTimers();
    render(<SigningRefresher active intervalMs={1000} maxTicks={2} />);

    act(() => {
      vi.advanceTimersByTime(2000);
    });
    expect(refresh).toHaveBeenCalledTimes(2);
    expect(screen.getByTestId("signing-refresh-fallback")).toBeInTheDocument();

    act(() => {
      vi.advanceTimersByTime(5000);
    });
    expect(refresh).toHaveBeenCalledTimes(2);

    fireEvent.click(screen.getByRole("button", { name: "Check again" }));
    expect(refresh).toHaveBeenCalledTimes(3);
  });

  it("UX-028: RecordShare confirms revoke via ConfirmDialog and clears the newly-created one-time link panel", async () => {
    createRecordShareLink.mockResolvedValue({ ok: true, data: { url: "https://skilient.com/record/ali?t=secret123" } });
    revokeRecordShareLink.mockResolvedValue({ ok: true, data: null });

    render(
      <RecordShare
        canPrint
        links={[
          {
            id: "rec-link-1",
            label: "Scholarship",
            expiresLabel: "5 Jan 2027",
            viewCount: 0,
            createdLabel: "6 Dec 2026",
          },
        ]}
      />,
    );

    // Create a new one-time share link
    fireEvent.click(screen.getByTestId("record-share-create"));
    await waitFor(() => {
      expect(screen.getByTestId("record-new-link-url")).toHaveTextContent("https://skilient.com/record/ali?t=secret123");
    });

    // Click Revoke -> opens ConfirmDialog without revoking yet
    fireEvent.click(screen.getByRole("button", { name: "Revoke Scholarship" }));
    expect(screen.getByText("Revoke Scholarship?")).toBeInTheDocument();
    expect(revokeRecordShareLink).not.toHaveBeenCalled();

    // Cancel keeps the link and the newly-created link panel
    fireEvent.click(screen.getByRole("button", { name: "Cancel" }));
    expect(revokeRecordShareLink).not.toHaveBeenCalled();
    expect(screen.getByTestId("record-new-link")).toBeInTheDocument();

    // Re-open and confirm revoke -> revokes and clears newly-created link panel
    fireEvent.click(screen.getByRole("button", { name: "Revoke Scholarship" }));
    fireEvent.click(screen.getByRole("button", { name: "Revoke link" }));

    await waitFor(() => {
      expect(revokeRecordShareLink).toHaveBeenCalledWith({ id: "rec-link-1" });
    });
    await waitFor(() => {
      expect(screen.queryByTestId("record-new-link")).toBeNull();
    });
  });

  it("UX-029: filters out closed, ended, cancelled, sold-out, not-yet-open, and blocked events", () => {
    const now = Date.parse("2026-12-06T12:00:00Z");
    const base: UpcomingEventCandidate = {
      id: "ev-open",
      title: "Open Workshop",
      status: "published",
      starts_at: "2026-12-10T10:00:00Z",
      ends_at: "2026-12-10T13:00:00Z",
      seats_left: 20,
      registration_opens_at: "2026-12-01T00:00:00Z",
      registration_closes_at: "2026-12-09T23:59:00Z",
      block_reason: null,
      society: { name: "ACM" },
    };

    const candidates: UpcomingEventCandidate[] = [
      { ...base, id: "ev-closed-reg", title: "Closed Reg", registration_closes_at: "2026-12-05T23:59:00Z" },
      { ...base, id: "ev-ended", title: "Ended Event", ends_at: "2026-12-06T11:00:00Z" },
      { ...base, id: "ev-cancelled", title: "Cancelled Event", status: "cancelled" },
      { ...base, id: "ev-full", title: "Sold Out", seats_left: 0 },
      { ...base, id: "ev-not-open", title: "Opens Tomorrow", registration_opens_at: "2026-12-07T00:00:00Z" },
      { ...base, id: "ev-blocked", title: "Wrong Dept", block_reason: "For Electrical Engineering only." },
      base,
    ];

    expect(isEventOpenForRegistration(candidates[0]!, now)).toBe(false);
    expect(isEventOpenForRegistration(candidates[1]!, now)).toBe(false);
    expect(isEventOpenForRegistration(candidates[2]!, now)).toBe(false);
    expect(isEventOpenForRegistration(candidates[3]!, now)).toBe(false);
    expect(isEventOpenForRegistration(candidates[4]!, now)).toBe(false);
    expect(isEventOpenForRegistration(candidates[5]!, now)).toBe(false);
    expect(pickOpenUpcomingEvent(candidates, now)?.id).toBe("ev-open");
    expect(pickOpenUpcomingEvent(candidates.slice(0, 6), now)).toBeNull();
  });
});
