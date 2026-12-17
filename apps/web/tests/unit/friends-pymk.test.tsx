// @vitest-environment jsdom
import { act, cleanup, fireEvent, render, screen, waitFor, within } from "@testing-library/react";
import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";
import { PeopleYouMayKnow, type SuggestionView } from "@/components/friends/people-you-may-know";

const refresh = vi.fn();
const sendFriendRequest = vi.fn();
const dismissSuggestion = vi.fn();

vi.mock("next/navigation", () => ({
  useRouter: () => ({ push: vi.fn(), refresh }),
}));

vi.mock("@/lib/actions/friends", () => ({
  sendFriendRequest: (...args: unknown[]) => sendFriendRequest(...args),
}));

vi.mock("@/lib/actions/community", () => ({
  dismissSuggestion: (...args: unknown[]) => dismissSuggestion(...args),
}));

const SUGGESTIONS: SuggestionView[] = [
  { username: "ayesha_k", name: "Ayesha Khan", avatarUrl: null, meta: "CS · Batch of 2027", reason: "Same batch" },
  { username: "bilal_m", name: "Bilal Malik", avatarUrl: null, meta: "SE · Batch of 2027", reason: "2 mutual friends" },
];

describe("PeopleYouMayKnow pending requests & Requested state (UX-032)", () => {
  afterEach(cleanup);

  beforeEach(() => {
    refresh.mockReset();
    sendFriendRequest.mockReset();
    dismissSuggestion.mockReset();
  });

  it("excludes users with pending friend requests on initial render and when server props refresh", () => {
    const { rerender } = render(<PeopleYouMayKnow initial={SUGGESTIONS} pendingUsernames={["bilal_m"]} />);

    expect(screen.getAllByTestId("pymk-card")).toHaveLength(1);
    expect(screen.getByText("Ayesha Khan")).toBeInTheDocument();
    expect(screen.queryByText("Bilal Malik")).toBeNull();

    // After sending a request to ayesha_k via AddByUsername and calling router.refresh(), server updates props
    rerender(<PeopleYouMayKnow initial={[]} pendingUsernames={["bilal_m", "ayesha_k"]} />);

    expect(screen.queryAllByTestId("pymk-card")).toHaveLength(0);
    expect(screen.getByTestId("pymk-empty")).toBeInTheDocument();
  });

  it("shows a disabled Requested button immediately after clicking Add friend and refreshes server state", async () => {
    sendFriendRequest.mockResolvedValue({ ok: true, data: { status: "pending" } });

    render(<PeopleYouMayKnow initial={SUGGESTIONS} />);

    const card = screen.getAllByTestId("pymk-card")[0]!;
    await act(async () => {
      fireEvent.click(within(card).getByRole("button", { name: "Add friend: Ayesha Khan" }));
    });

    await waitFor(() => {
      const requested = within(card).getByRole("button", { name: "Request sent to Ayesha Khan" });
      expect(requested).toBeDisabled();
      expect(requested).toHaveTextContent("Requested");
    });
    expect(sendFriendRequest).toHaveBeenCalledWith("ayesha_k");
    expect(refresh).toHaveBeenCalledTimes(1);
  });
});
