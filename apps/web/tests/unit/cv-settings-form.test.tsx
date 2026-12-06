// @vitest-environment jsdom
import { cleanup, fireEvent, render, screen, waitFor } from "@testing-library/react";
import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";

if (typeof globalThis.ResizeObserver === "undefined") {
  globalThis.ResizeObserver = class ResizeObserver {
    observe() {}
    unobserve() {}
    disconnect() {}
  };
}

const saveCvSettings = vi.fn();

vi.mock("@/lib/actions/cv", () => ({
  saveCvSettings: (...args: unknown[]) => saveCvSettings(...args),
}));

import { CvSettingsForm } from "@/components/cv/cv-settings-form";

describe("CV settings save clarity (UX-030)", () => {
  afterEach(() => {
    cleanup();
  });

  beforeEach(() => {
    saveCvSettings.mockReset();
  });

  it("explains when changes take effect and points Free students to Refresh CV under Updates", async () => {
    saveCvSettings.mockResolvedValue({ ok: true, data: null });

    render(
      <CvSettingsForm
        initial={{ sections: ["summary", "projects", "skills"], showPercentile: true, showEmail: false, visibility: "link" }}
        applyLabel="1 January"
        canRefresh={false}
        isRevoked={false}
      />,
    );

    expect(screen.getByText(/Your tier shows once you reach Spark/i)).toBeInTheDocument();

    fireEvent.click(screen.getByRole("button", { name: "Save CV settings" }));
    await waitFor(() => {
      const notice = screen.getByTestId("cv-settings-saved");
      expect(notice).toHaveTextContent(/next signed CV on 1 January/i);
      expect(notice).toHaveTextContent(/Refresh CV/i);
    });
    expect(screen.getByRole("link", { name: "Refresh CV" })).toHaveAttribute("href", "#refresh-h");
  });

  it("points Pro students to Refresh now and mentions Issue under a new code when revoked", async () => {
    saveCvSettings.mockResolvedValue({ ok: true, data: null });

    render(
      <CvSettingsForm
        initial={{ sections: ["summary", "projects"], showPercentile: true, showEmail: true, visibility: "link" }}
        applyLabel="1 January"
        canRefresh
        isRevoked
      />,
    );

    fireEvent.click(screen.getByRole("button", { name: "Save CV settings" }));
    await waitFor(() => {
      const notice = screen.getByTestId("cv-settings-saved");
      expect(notice).toHaveTextContent(/Refresh now/i);
      expect(notice).toHaveTextContent(/Issue under a new code/i);
    });
    expect(screen.getByRole("link", { name: "Refresh now" })).toHaveAttribute("href", "#refresh-h");
    expect(screen.getByRole("link", { name: "Issue under a new code" })).toHaveAttribute("href", "#versions-h");
  });
});
