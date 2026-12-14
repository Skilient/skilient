// @vitest-environment jsdom
import { fireEvent, render, screen } from "@testing-library/react";
import { useState } from "react";
import { describe, expect, it, vi } from "vitest";
import { UnsavedChangesProvider, useTrackDirty } from "@/components/ui/unsaved-changes";

const push = vi.fn();
vi.mock("next/navigation", () => ({
  useRouter: () => ({ push }),
  usePathname: () => "/ventures/v1/manage",
}));

function SectionForm({ name }: { name: string }) {
  const [val, setVal] = useState("");
  useTrackDirty(name, val !== "");
  return <input aria-label={name} value={val} onChange={(e) => setVal(e.target.value)} />;
}

describe("UnsavedChangesProvider (UX-018)", () => {
  it("shows banner and warns on beforeunload and in-app navigation when any section is dirty", () => {
    push.mockReset();
    render(
      <UnsavedChangesProvider>
        <SectionForm name="Details" />
        {/* eslint-disable-next-line @next/next/no-html-link-for-pages -- a plain link on purpose: the test drives a full-page navigation */}
        <a href="/feed">Leave link</a>
      </UnsavedChangesProvider>,
    );

    expect(screen.queryByTestId("unsaved-changes-banner")).toBeNull();
    fireEvent.change(screen.getByLabelText("Details"), { target: { value: "Edited" } });
    expect(screen.getByTestId("unsaved-changes-banner")).toHaveTextContent("Unsaved changes in Details");

    // beforeunload is prevented while dirty
    const unload = new Event("beforeunload", { cancelable: true });
    window.dispatchEvent(unload);
    expect(unload.defaultPrevented).toBe(true);

    // Clicking an internal link opens ConfirmDialog instead of navigating silently
    fireEvent.click(screen.getByRole("link", { name: "Leave link" }));
    expect(screen.getByRole("dialog")).toHaveTextContent("Leave without saving?");
    expect(push).not.toHaveBeenCalled();

    // Staying closes dialog without navigating
    fireEvent.click(screen.getByRole("button", { name: "Stay" }));
    expect(push).not.toHaveBeenCalled();

    // Leaving proceeds to the clicked route
    fireEvent.click(screen.getByRole("link", { name: "Leave link" }));
    fireEvent.click(screen.getByRole("button", { name: "Leave page" }));
    expect(push).toHaveBeenCalledWith("/feed");
  });
});
