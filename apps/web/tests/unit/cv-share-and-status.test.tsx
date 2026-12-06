// @vitest-environment jsdom
import { cleanup, fireEvent, render, screen, waitFor } from "@testing-library/react";
import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";
import { STATUS_TEXT } from "@/lib/cv/status";

const createShareLink = vi.fn();
const revokeShareLink = vi.fn();

vi.mock("@/lib/actions/cv", () => ({
  createShareLink: (...args: unknown[]) => createShareLink(...args),
  revokeShareLink: (...args: unknown[]) => revokeShareLink(...args),
}));

import { ShareLinks } from "@/components/cv/share-links";

describe("CV share links at Raw tier & verify superseded wording (UX-005)", () => {
  afterEach(() => {
    cleanup();
  });

  beforeEach(() => {
    createShareLink.mockReset();
    revokeShareLink.mockReset();
  });

  it("allows 1 active expiring share link at Raw tier and disables no-expiry", async () => {
    createShareLink.mockResolvedValue({ ok: true, data: { url: "https://skilient.com/cv/ali?t=abc" } });

    render(<ShareLinks links={[]} canShare isSpark={false} paused={false} />);

    expect(screen.getByTestId("share-allowance")).toHaveTextContent(/1 active expiring share link at Raw/i);
    expect(screen.getByRole("radio", { name: /No expiry/i })).toBeDisabled();
    expect(screen.getByRole("radio", { name: "30 days" })).toBeChecked();

    fireEvent.click(screen.getByRole("button", { name: "Make a share link" }));
    await waitFor(() => {
      expect(createShareLink).toHaveBeenCalledWith({ label: undefined, days: 30 });
    });
    expect(screen.getByTestId("new-link-url")).toHaveTextContent("https://skilient.com/cv/ali?t=abc");
  });

  it("blocks making a second active link at Raw tier until the first is revoked", () => {
    render(
      <ShareLinks
        links={[
          {
            id: "link-1",
            label: "Systems Ltd",
            expiresLabel: "5 Jan 2027",
            expired: false,
            revoked: false,
            viewCount: 2,
            createdLabel: "6 Dec 2026",
          },
        ]}
        canShare
        isSpark={false}
        paused={false}
      />,
    );

    expect(screen.getByRole("button", { name: "Make a share link" })).toBeDisabled();
    expect(screen.getByTestId("share-limit-note")).toHaveTextContent(/1 active share link/i);
  });

  it("allows no-expiry and multiple links at Spark+", () => {
    render(
      <ShareLinks
        links={[
          {
            id: "link-1",
            label: "Systems Ltd",
            expiresLabel: "5 Jan 2027",
            expired: false,
            revoked: false,
            viewCount: 0,
            createdLabel: "6 Dec 2026",
          },
        ]}
        canShare
        isSpark
        paused={false}
      />,
    );

    expect(screen.getByRole("radio", { name: "No expiry" })).toBeEnabled();
    expect(screen.getByRole("button", { name: "Make a share link" })).toBeEnabled();
  });

  it("updates /verify superseded status copy to mention code or link", () => {
    expect(STATUS_TEXT.superseded.body).toContain("Ask them for their latest code or link.");
  });
});
