// @vitest-environment jsdom
import { cleanup, fireEvent, render, screen, waitFor } from "@testing-library/react";
import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";
import { Toaster } from "@/components/ui";
import { defaultTerm } from "@/lib/societies/constants";

const refresh = vi.fn();
const push = vi.fn();
const followSociety = vi.fn();
const joinSociety = vi.fn();
const leaveSociety = vi.fn();
const decideInductionApplication = vi.fn();
const checkSocietyName = vi.fn();
const requestSociety = vi.fn();
const offerHandover = vi.fn();

vi.mock("next/navigation", () => ({
  useRouter: () => ({ push, refresh }),
}));

vi.mock("@/lib/actions/societies", () => ({
  followSociety: (...args: unknown[]) => followSociety(...args),
  joinSociety: (...args: unknown[]) => joinSociety(...args),
  leaveSociety: (...args: unknown[]) => leaveSociety(...args),
  decideInductionApplication: (...args: unknown[]) => decideInductionApplication(...args),
  checkSocietyName: (...args: unknown[]) => checkSocietyName(...args),
  requestSociety: (...args: unknown[]) => requestSociety(...args),
  offerHandover: (...args: unknown[]) => offerHandover(...args),
}));

vi.mock("@/components/reports/report-button", () => ({
  ReportButton: () => <button type="button">Report</button>,
}));

import { InductionDecisionControls } from "@/components/societies/induction-decision-controls";
import { RequestStepper, validateSocietyLogo } from "@/components/societies/request-stepper";
import { SocietyHeaderActions } from "@/components/societies/society-header-actions";
import { RpcForm } from "@/components/uni/rpc-form";

describe("Societies UX fixes (UX-064, UX-067, UX-094, UX-095, UX-135, UX-137)", () => {
  afterEach(() => {
    cleanup();
  });

  beforeEach(() => {
    refresh.mockReset();
    push.mockReset();
    followSociety.mockReset();
    joinSociety.mockReset();
    leaveSociety.mockReset();
    decideInductionApplication.mockReset();
    checkSocietyName.mockReset();
    requestSociety.mockReset();
    offerHandover.mockReset();
  });

  it("UX-064 & UX-135: Following reveals Unfollow on hover/focus, Leave lives in overflow menu, and Follow/Join emit toasts", async () => {
    followSociety.mockResolvedValue({ ok: true, data: null });
    joinSociety.mockResolvedValue({ ok: true, data: "member" });
    leaveSociety.mockResolvedValue({ ok: true, data: null });

    const { rerender } = render(
      <Toaster>
        <SocietyHeaderActions
          societyId="00000000-0000-4000-8000-000000000001"
          slug="robotics-club"
          name="Robotics Club"
          following={false}
          myRole={null}
          officer={false}
          joinRequested={false}
          membershipMode="open"
        />
      </Toaster>,
    );

    // Follow emits a confirmation toast
    fireEvent.click(screen.getByTestId("follow-society"));
    await waitFor(() => {
      expect(followSociety).toHaveBeenCalledWith({ societyId: "00000000-0000-4000-8000-000000000001", on: true });
      expect(screen.getByText("Following Robotics Club.")).toBeInTheDocument();
    });

    // Join emits "You joined Robotics Club."
    fireEvent.click(screen.getByTestId("join-society"));
    await waitFor(() => {
      expect(joinSociety).toHaveBeenCalledWith({ societyId: "00000000-0000-4000-8000-000000000001" });
      expect(screen.getByText("You joined Robotics Club.")).toBeInTheDocument();
    });

    // When following & member: Following button exposes Unfollow hover/focus text + aria-label, and Leave is inside overflow menu
    rerender(
      <Toaster>
        <SocietyHeaderActions
          societyId="00000000-0000-4000-8000-000000000001"
          slug="robotics-club"
          name="Robotics Club"
          following
          myRole="member"
          officer={false}
          joinRequested={false}
          membershipMode="open"
        />
      </Toaster>,
    );

    const followBtn = screen.getByTestId("follow-society");
    expect(followBtn).toHaveAttribute("aria-label", "Following Robotics Club, click to unfollow");
    expect(followBtn.textContent).toContain("Following");
    expect(followBtn.textContent).toContain("Unfollow");

    // Leave is hidden inside the overflow menu until opened
    expect(screen.getByTestId("leave-society")).not.toBeVisible();
    fireEvent.click(screen.getByTestId("society-more"));
    expect(screen.getByTestId("leave-society")).toBeVisible();

    // Clicking Leave opens ConfirmDialog
    fireEvent.click(screen.getByTestId("leave-society"));
    expect(screen.getByText("Leave Robotics Club?")).toBeInTheDocument();
    fireEvent.click(screen.getByTestId("confirm-dialog-confirm"));
    await waitFor(() => {
      expect(leaveSociety).toHaveBeenCalledWith({ societyId: "00000000-0000-4000-8000-000000000001" });
    });
  });

  it("UX-135: Ask to join shows 'Join request sent.' toast", async () => {
    joinSociety.mockResolvedValue({ ok: true, data: "requested" });
    render(
      <Toaster>
        <SocietyHeaderActions
          societyId="00000000-0000-4000-8000-000000000001"
          slug="debating"
          name="Debating Society"
          following={false}
          myRole={null}
          officer={false}
          joinRequested={false}
          membershipMode="request"
        />
      </Toaster>,
    );
    fireEvent.click(screen.getByRole("button", { name: "Ask to join" }));
    await waitFor(() => {
      expect(screen.getByText("Join request sent.")).toBeInTheDocument();
    });
  });

  it("UX-067: validates society logo file type and size immediately on selection", () => {
    const pdf = new File(["%PDF-1.4"], "logo.pdf", { type: "application/pdf" });
    expect(validateSocietyLogo(pdf)).toMatch(/JPEG, PNG or WebP/i);

    const huge = new File([new Uint8Array(6 * 1024 * 1024)], "big.png", { type: "image/png" });
    expect(validateSocietyLogo(huge)).toMatch(/5 MB/i);

    const ok = new File(["img"], "ok.webp", { type: "image/webp" });
    expect(validateSocietyLogo(ok)).toBeNull();

    // Also verify inline error renders immediately in RequestStepper step 2
    render(<RequestStepper reviewDays={3} />);
    fireEvent.change(screen.getByLabelText("Society name"), { target: { value: "Quantum Club" } });
    fireEvent.change(screen.getByLabelText("Category"), { target: { value: "technology" } });
    fireEvent.click(screen.getByRole("button", { name: "Continue" }));

    const logoInput = screen.getByTestId("logo-file");
    fireEvent.change(logoInput, { target: { files: [pdf] } });
    expect(screen.getByText("Use a JPEG, PNG or WebP image for the logo.")).toBeInTheDocument();
  });

  it("UX-094: presidency handover ConfirmDialog explains lost Manage access and officer term confirmation reminder", async () => {
    offerHandover.mockResolvedValue({ ok: true, data: null });
    render(
      <RpcForm
        action={offerHandover}
        extra={{ societyId: "00000000-0000-4000-8000-000000000001" }}
        submitLabel="Offer the handover"
        testId="handover-form"
        confirm={{
          title: "Offer the presidency?",
          description:
            "Once the next President accepts, your term ends that day and you lose access to this Manage page. Make sure you have confirmed your officers' terms first.",
          confirmLabel: "Offer handover",
          danger: true,
        }}
        fields={[{ name: "username", label: "Next President's username", type: "text", required: true }]}
      />,
    );

    fireEvent.change(screen.getByLabelText("Next President's username"), { target: { value: "sara_khan" } });
    fireEvent.click(screen.getByRole("button", { name: "Offer the handover" }));

    expect(screen.getByText("Offer the presidency?")).toBeInTheDocument();
    expect(screen.getByText(/lose access to this Manage page/i)).toBeInTheDocument();
    expect(screen.getByText(/confirmed your officers' terms first/i)).toBeInTheDocument();
    expect(offerHandover).not.toHaveBeenCalled();

    fireEvent.click(screen.getByTestId("confirm-dialog-confirm"));
    await waitFor(() => {
      expect(offerHandover).toHaveBeenCalledTimes(1);
    });
  });

  it("UX-095: induction Accept confirms via dialog, Decline supports optional kind note, and Shortlisted stays visible", async () => {
    decideInductionApplication.mockResolvedValue({ ok: true, data: null });

    render(
      <Toaster>
        <InductionDecisionControls
          applicationId="00000000-0000-4000-8000-000000000099"
          applicantName="Amina Tariq"
          roleTitle="Design Lead"
          status="shortlisted"
        />
      </Toaster>,
    );

    expect(screen.getByTestId("shortlisted-indicator")).toHaveTextContent("Shortlisted");

    // Accept opens confirmation dialog
    fireEvent.click(screen.getByTestId("accept-application"));
    expect(screen.getByText("Accept Amina Tariq?")).toBeInTheDocument();
    fireEvent.click(screen.getByTestId("confirm-dialog-cancel"));

    // Decline opens dialog with optional kind note input
    fireEvent.click(screen.getByTestId("decline-application"));
    expect(screen.getByText("Decline Amina Tariq?")).toBeInTheDocument();
    fireEvent.change(screen.getByTestId("decline-note-input"), { target: { value: "Great portfolio — apply again next semester!" } });
    fireEvent.click(screen.getByTestId("confirm-decline-application"));

    await waitFor(() => {
      expect(decideInductionApplication).toHaveBeenCalledWith({
        applicationId: "00000000-0000-4000-8000-000000000099",
        action: "decline",
        note: "Great portfolio — apply again next semester!",
      });
    });
  });

  it("UX-137: defaultTerm defaults to Sept 1 – June 30 academic year", () => {
    expect(defaultTerm(new Date("2026-10-15T00:00:00Z"))).toEqual({ start: "2026-09-01", end: "2027-06-30" });
    expect(defaultTerm(new Date("2026-07-05T00:00:00Z"))).toEqual({ start: "2026-09-01", end: "2027-06-30" });
    expect(defaultTerm(new Date("2027-02-10T00:00:00Z"))).toEqual({ start: "2026-09-01", end: "2027-06-30" });
  });
});
