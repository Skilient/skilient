// @vitest-environment jsdom
import { cleanup, fireEvent, render, screen, waitFor } from "@testing-library/react";
import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";
import { Toaster } from "@/components/ui";
import { buildEventAttendeesCsv, formatExportTimestamp } from "@/lib/events/export-csv";
import { shouldShowTicketPushOffer, ticketCancelConfirm } from "@/lib/events/ticket-helpers";
import type { CloseoutData, EventCardData } from "@/lib/data/events";

const refresh = vi.fn();
const push = vi.fn();
const saveSocietyEvent = vi.fn();
const publishEvent = vi.fn();
const submitEventFeedback = vi.fn();
const messageRegistrants = vi.fn();
const issueEventEntries = vi.fn();

vi.mock("next/navigation", () => ({
  useRouter: () => ({ push, refresh }),
}));

vi.mock("@/lib/realtime/client", () => ({
  subscribe: () => () => {},
}));

vi.mock("@/lib/actions/events", () => ({
  saveSocietyEvent: (...args: unknown[]) => saveSocietyEvent(...args),
  publishEvent: (...args: unknown[]) => publishEvent(...args),
  uploadEventCover: vi.fn(),
  submitEventFeedback: (...args: unknown[]) => submitEventFeedback(...args),
  messageRegistrants: (...args: unknown[]) => messageRegistrants(...args),
  issueEventEntries: (...args: unknown[]) => issueEventEntries(...args),
  fixAttendance: vi.fn(),
  setEventResult: vi.fn(),
  logVolunteerHours: vi.fn(),
  checkInScan: vi.fn(),
  checkInSearch: vi.fn(),
  checkInPerson: vi.fn(),
  checkInEmail: vi.fn(),
  eventHeadcount: vi.fn(),
}));

import { CheckInConsole } from "@/components/events/check-in-console";
import { CloseoutPanel } from "@/components/events/closeout-panel";
import { EventCard } from "@/components/events/event-card";
import { EventMessageForm } from "@/components/events/event-message-form";
import { buildEventDraft, EventStepper } from "@/components/events/event-stepper";
import { FeedbackForm } from "@/components/events/feedback-form";

function baseEventCard(overrides: Partial<EventCardData> = {}): EventCardData {
  return {
    id: "00000000-0000-4000-8000-000000000010",
    title: "AI Workshop",
    type: "workshop",
    status: "published",
    startsAt: "2026-12-01T10:00:00Z",
    startsLabel: "Tue 1 Dec, 15:00 (PKT)",
    endsAt: "2026-12-01T12:00:00Z",
    location: "Auditorium",
    link: null,
    coverUrl: null,
    hostUser: null,
    society: { id: "s1", name: "CS Society", slug: "cs-society", logoUrl: null },
    university: "NUTECH",
    ownUniversity: true,
    seatsLeft: 50,
    paid: false,
    friendsGoing: 0,
    myStatus: null,
    ...overrides,
  };
}

describe("Events UX fixes (UX-065, UX-066, UX-068, UX-096, UX-097, UX-136, UX-138, UX-139, UX-140, UX-141, UX-142)", () => {
  afterEach(() => {
    cleanup();
  });

  beforeEach(() => {
    if (typeof globalThis.ResizeObserver === "undefined") {
      globalThis.ResizeObserver = class ResizeObserver {
        observe() {}
        unobserve() {}
        disconnect() {}
      };
    }
    refresh.mockReset();
    push.mockReset();
    saveSocietyEvent.mockReset();
    publishEvent.mockReset();
    submitEventFeedback.mockReset();
    messageRegistrants.mockReset();
    issueEventEntries.mockReset();
  });

  it("UX-065: EventCard shows explicit status badges and hides misleading seats left on closed/cancelled/ineligible events", () => {
    const { rerender } = render(<EventCard e={baseEventCard({ blockReason: "Registration has closed." })} />);
    expect(screen.getByText("Registration closed")).toBeInTheDocument();
    expect(screen.queryByText(/seats left/i)).not.toBeInTheDocument();

    rerender(<EventCard e={baseEventCard({ status: "cancelled" })} />);
    expect(screen.getByText("Cancelled")).toBeInTheDocument();
    expect(screen.queryByText(/seats left/i)).not.toBeInTheDocument();

    rerender(<EventCard e={baseEventCard({ blockReason: "For 2027 only." })} />);
    expect(screen.getByText("For 2027 only")).toBeInTheDocument();
    expect(screen.queryByText(/seats left/i)).not.toBeInTheDocument();

    rerender(<EventCard e={baseEventCard()} />);
    expect(screen.getByText(/50 seats left/i)).toBeInTheDocument();
  });

  it("UX-066: team captain cancel dialog explains teammates stay registered and another member becomes captain", () => {
    const captainConfirm = ticketCancelConfirm({ name: "BitBuilders", code: "ABC123", isCaptain: true, otherMembers: 2 });
    expect(typeof captainConfirm).toBe("object");
    if (typeof captainConfirm === "object") {
      expect(captainConfirm.description).toContain("2 teammates stay registered on Team BitBuilders");
      expect(captainConfirm.description).toContain("another member becomes team captain");
      expect(captainConfirm.danger).toBe(true);
    }
  });

  it("UX-068: CloseoutPanel 'Issue now' dialog shows entry count and 'Issued entries can't be edited, only corrected.'", async () => {
    issueEventEntries.mockResolvedValue({ ok: true, data: null });
    const closeout: CloseoutData = {
      ...baseEventCard({ status: "ended" }),
      open: true,
      closesLabel: "4 Dec, 15:00",
      recordKinds: ["attended", "completed"],
      volunteerHours: false,
      activityHours: 2,
      issued: null,
      counts: { attended: 4, completed: 2, results: 0, volunteer: 0, emails: 1 },
      attendees: [],
      teams: [],
      sessions: [{ id: "sess-1", title: "Main", startsAt: "2026-12-01T10:00:00Z", label: "Tue 1 Dec" }],
      fixes: [],
    };
    render(
      <Toaster>
        <CloseoutPanel c={closeout} eventId="00000000-0000-4000-8000-000000000010" />
      </Toaster>,
    );

    fireEvent.click(screen.getByTestId("issue-entries"));
    expect(screen.getByText("Issue 7 Record entries now?")).toBeInTheDocument();
    expect(screen.getByText(/Issued entries can't be edited, only corrected\./)).toBeInTheDocument();
    expect(issueEventEntries).not.toHaveBeenCalled();

    fireEvent.click(screen.getByTestId("confirm-dialog-confirm"));
    await waitFor(() => {
      expect(issueEventEntries).toHaveBeenCalledWith({ eventId: "00000000-0000-4000-8000-000000000010" });
    });
  });

  it("UX-138: duplicating an event prefixes title with 'Copy of …' and clears old session dates", () => {
    const draft = buildEventDraft(
      {
        id: "ev-1",
        status: "published",
        type: "hackathon",
        title: "Fall Hackathon",
        description: "24h build",
        sessions: [
          { title: "Day 1", starts_at: "2026-11-10T09:00:00Z", ends_at: "2026-11-10T17:00:00Z" },
          { title: "Day 2", starts_at: "2026-11-11T09:00:00Z", ends_at: "2026-11-11T17:00:00Z" },
        ],
        ticket_types: [{ name: "General", capacity: 100, price_pkr: null }],
        eligibility: { scope: "university", departments: [], batches: [] },
        registration_opens_at: "2026-11-01T09:00:00Z",
        registration_closes_at: "2026-11-09T09:00:00Z",
        record_kinds: ["attended"],
      },
      true,
      null,
    );
    expect(draft.id).toBeUndefined();
    expect(draft.title).toBe("Copy of Fall Hackathon");
    expect(draft.sessions).toEqual([
      { title: "Day 1", startsAt: "", endsAt: "" },
      { title: "Day 2", startsAt: "", endsAt: "" },
    ]);
    expect(draft.opensAt).toBe("");
    expect(draft.closesAt).toBe("");
  });

  it("UX-096 & UX-097: EventStepper picks university departments, shows & persists completedMin and refundPolicy in Review", async () => {
    saveSocietyEvent.mockResolvedValue({ ok: true, data: "00000000-0000-4000-8000-000000000055" });
    render(
      <EventStepper
        host={{ kind: "society", societyId: "00000000-0000-4000-8000-000000000001", slug: "cs-soc", name: "CS Society" }}
        payload={null}
        duplicate={false}
        coverUrl={null}
        hasPaymentDetails
        departmentOptions={["Computer Science", "Software Engineering"]}
        universities={[]}
      />,
    );

    // The short form opens first; More options opens the steps.
    expect(screen.getByTestId("simple-event-form")).toBeInTheDocument();
    fireEvent.click(screen.getByRole("switch", { name: "More options" }));

    // Step 0: Basics
    fireEvent.change(screen.getByLabelText("Title"), { target: { value: "Systems Bootcamp" } });
    fireEvent.click(screen.getByRole("button", { name: "Continue" }));

    // Step 1: When and where (2 sessions)
    fireEvent.change(screen.getByLabelText("Place"), { target: { value: "Lab 2" } });
    fireEvent.change(screen.getByLabelText("Starts"), { target: { value: "2026-12-10T10:00" } });
    fireEvent.change(screen.getByLabelText("Ends"), { target: { value: "2026-12-10T12:00" } });
    fireEvent.click(screen.getByRole("button", { name: /Add a session/i }));
    const startsInputs = screen.getAllByLabelText("Starts");
    const endsInputs = screen.getAllByLabelText("Ends");
    fireEvent.change(startsInputs[1]!, { target: { value: "2026-12-11T10:00" } });
    fireEvent.change(endsInputs[1]!, { target: { value: "2026-12-11T12:00" } });
    fireEvent.click(screen.getByRole("button", { name: "Continue" }));

    // Step 2: Tickets (paid + refund policy "until" 5 days before)
    fireEvent.click(screen.getByRole("checkbox", { name: /Paid/i }));
    fireEvent.change(screen.getByLabelText("Refunds"), { target: { value: "until" } });
    fireEvent.change(screen.getByLabelText("Days before"), { target: { value: "5" } });
    fireEvent.click(screen.getByRole("button", { name: "Continue" }));

    // Step 3: Who can come (department picker from university list)
    fireEvent.click(screen.getByLabelText("Only some departments or batches"));
    fireEvent.change(screen.getByTestId("department-picker"), { target: { value: "Computer Science" } });
    expect(screen.getByTestId("selected-departments")).toHaveTextContent("Computer Science");
    fireEvent.click(screen.getByRole("button", { name: "Continue" }));

    // Step 4: Form
    fireEvent.click(screen.getByRole("button", { name: "Continue" }));

    // Step 5: Record — check "Completed" (defaults completedMin to 2 without requiring manual edit)
    fireEvent.click(screen.getByRole("checkbox", { name: /Completed/i }));
    fireEvent.click(screen.getByRole("button", { name: "Continue" }));

    // Step 6: Review displays Refund policy and Sessions needed to complete
    expect(screen.getByTestId("review-refund-policy")).toHaveTextContent("Refunds until 5 days before the event");
    expect(screen.getByTestId("review-completed-min")).toHaveTextContent("2 of 2");

    // Save draft persists both completedMin and refundPolicy/refundDays + picked departments
    fireEvent.click(screen.getByTestId("save-event"));
    await waitFor(() => {
      expect(saveSocietyEvent).toHaveBeenCalledWith(
        expect.objectContaining({
          completedMin: 2,
          refundPolicy: "until",
          refundDays: 5,
          eligibility: expect.objectContaining({ scope: "groups", departments: ["Computer Science"] }),
        }),
      );
    });
  });

  it("UX-136: FeedbackForm shows 'Thanks: the society sees the totals.' confirmation state and toast", async () => {
    submitEventFeedback.mockResolvedValue({ ok: true, data: null });
    render(
      <Toaster>
        <FeedbackForm eventId="00000000-0000-4000-8000-000000000010" />
      </Toaster>,
    );

    fireEvent.click(screen.getByRole("radio", { name: "5 out of 5" }));
    fireEvent.click(screen.getByRole("button", { name: "Send feedback" }));

    await waitFor(() => {
      expect(screen.getByTestId("feedback-thanks")).toHaveTextContent("Thanks: the society sees the totals.");
    });
  });

  it("UX-139: EventMessageForm shows recipient count confirmation ('Sent to N people.')", async () => {
    messageRegistrants.mockResolvedValue({ ok: true, data: { sent: 14 } });
    render(
      <Toaster>
        <EventMessageForm eventId="00000000-0000-4000-8000-000000000010" />
      </Toaster>,
    );

    fireEvent.change(screen.getByLabelText("Message"), { target: { value: "Room moved to Auditorium B." } });
    fireEvent.click(screen.getByRole("button", { name: "Send to everyone registered" }));

    await waitFor(() => {
      expect(screen.getByTestId("message-form-done")).toHaveTextContent("Sent to 14 people.");
    });
  });

  it("UX-140: attendee CSV prepends UTF-8 BOM and formats timestamps human-readably in PKT", () => {
    expect(formatExportTimestamp("2026-11-24T01:01:00Z")).toBe("24 Nov 2026, 06:01");
    const csv = buildEventAttendeesCsv(
      ["Track"],
      [
        {
          name: "Ali Raza",
          username: "aliraza",
          department: "Computer Science",
          batch: 2027,
          status: "confirmed",
          ticket: "General",
          team: null,
          registered_at: "2026-11-24T01:01:00Z",
          checked_in_sessions: 1,
          answers: ["=SUM(A1:A2)"],
        },
      ],
    );
    expect(csv.startsWith("\uFEFF")).toBe(true);
    expect(csv).toContain('"24 Nov 2026, 06:01"');
    // Formula escaping preserved
    expect(csv).toContain("\"'=SUM(A1:A2)\"");
  });

  it("UX-141: hides PushOffer when event ended or attendee checked in to all sessions", () => {
    const sessions = [{ id: "s1" }, { id: "s2" }];
    const future = "2026-12-20T12:00:00Z";
    const past = "2026-11-01T12:00:00Z";
    const now = new Date("2026-12-01T12:00:00Z");

    expect(shouldShowTicketPushOffer({ eventStatus: "published", regStatus: "confirmed", endsAt: future, sessions, checkedIn: [], now })).toBe(true);
    expect(shouldShowTicketPushOffer({ eventStatus: "published", regStatus: "confirmed", endsAt: future, sessions, checkedIn: [{ sessionId: "s1" }], now })).toBe(true);
    expect(
      shouldShowTicketPushOffer({
        eventStatus: "published",
        regStatus: "confirmed",
        endsAt: future,
        sessions,
        checkedIn: [{ sessionId: "s1" }, { sessionId: "s2" }],
        now,
      }),
    ).toBe(false);
    expect(shouldShowTicketPushOffer({ eventStatus: "ended", regStatus: "confirmed", endsAt: future, sessions, checkedIn: [], now })).toBe(false);
    expect(shouldShowTicketPushOffer({ eventStatus: "published", regStatus: "confirmed", endsAt: past, sessions, checkedIn: [], now })).toBe(false);
  });

  it("UX-142: CheckInConsole hides empty status container (no min-h-16 gap) when result is null", () => {
    render(
      <CheckInConsole
        eventId="00000000-0000-4000-8000-000000000010"
        sessions={[{ id: "s1", title: "Day 1", label: "Tue 1 Dec" }]}
        initial={{ sessionId: "s1", checkedIn: 0, expected: 20 }}
      />,
    );
    const region = screen.getByTestId("check-in-status-region");
    expect(region.className).toContain("sr-only");
    expect(region.className).not.toContain("min-h-16");
  });
});

describe("Student-hosted events (December rework part 3.1)", () => {
  afterEach(() => cleanup());
  const universities = [
    { id: "00000000-0000-4000-8000-0000000000a1", name: "FAST NUCES" },
    { id: "00000000-0000-4000-8000-0000000000a2", name: "NUST" },
  ];

  it("the short form saves a free event as me, opened to the universities I pick", async () => {
    saveSocietyEvent.mockResolvedValue({ ok: true, data: "00000000-0000-4000-8000-000000000077" });
    render(<EventStepper host={{ kind: "me" }} payload={null} duplicate={false} coverUrl={null} hasPaymentDetails={false} universities={universities} />);

    fireEvent.change(screen.getByLabelText("Title"), { target: { value: "Chai and code" } });
    fireEvent.change(screen.getByLabelText("Starts"), { target: { value: "2026-12-20T16:00" } });
    fireEvent.change(screen.getByLabelText("Ends"), { target: { value: "2026-12-20T18:00" } });
    fireEvent.change(screen.getByLabelText("Place"), { target: { value: "Cafeteria terrace" } });
    fireEvent.click(screen.getByLabelText("Students at universities you choose"));
    fireEvent.change(screen.getByLabelText("Universities"), { target: { value: "nus" } });
    fireEvent.click(screen.getByRole("button", { name: "NUST" }));
    expect(screen.getByRole("list", { name: "Chosen universities" })).toHaveTextContent("NUST");
    fireEvent.change(screen.getByLabelText("Seats"), { target: { value: "30" } });
    expect(screen.getByText(/don't issue certificates/)).toBeInTheDocument();
    expect(screen.queryByRole("checkbox", { name: /Paid/i })).toBeNull();

    fireEvent.click(screen.getByTestId("save-event"));
    await waitFor(() => {
      expect(saveSocietyEvent).toHaveBeenCalledWith(
        expect.objectContaining({
          societyId: null,
          title: "Chai and code",
          ticketTypes: [expect.objectContaining({ capacity: 30, pricePkr: null })],
          eligibility: expect.objectContaining({ scope: "universities", universities: ["00000000-0000-4000-8000-0000000000a2"] }),
          recordKinds: [],
          cohostUsernames: [],
        }),
      );
    });
  });

  it("choosing universities without picking one is caught before saving", async () => {
    saveSocietyEvent.mockClear();
    render(<EventStepper host={{ kind: "me" }} payload={null} duplicate={false} coverUrl={null} hasPaymentDetails={false} universities={universities} />);
    fireEvent.change(screen.getByLabelText("Title"), { target: { value: "Chai and code" } });
    fireEvent.change(screen.getByLabelText("Starts"), { target: { value: "2026-12-20T16:00" } });
    fireEvent.change(screen.getByLabelText("Ends"), { target: { value: "2026-12-20T18:00" } });
    fireEvent.change(screen.getByLabelText("Place"), { target: { value: "Cafeteria terrace" } });
    fireEvent.click(screen.getByLabelText("Students at universities you choose"));
    fireEvent.click(screen.getByTestId("save-event"));
    expect(await screen.findByText("Pick at least one university.")).toBeInTheDocument();
    expect(saveSocietyEvent).not.toHaveBeenCalled();
  });

  it("an event with co-hosts opens in the full steps, with a Co-hosts step instead of Record", () => {
    render(
      <EventStepper
        host={{ kind: "me" }}
        payload={{ id: "00000000-0000-4000-8000-000000000078", status: "draft", type: "social", title: "Chai", ticket_types: [{ name: "Spot", capacity: 20, price_pkr: null }], sessions: [], cohost_users: [{ username: "sana" }] }}
        duplicate={false}
        coverUrl={null}
        hasPaymentDetails={false}
        universities={universities}
      />,
    );
    expect(screen.queryByTestId("simple-event-form")).toBeNull();
    expect(screen.getByText("Co-hosts")).toBeInTheDocument();
    expect(screen.queryByText("Record")).toBeNull();
  });
});
