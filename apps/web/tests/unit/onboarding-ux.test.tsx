// @vitest-environment jsdom
import { cleanup, fireEvent, render, screen, waitFor } from "@testing-library/react";
import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";

const checkUsername = vi.fn();

vi.mock("@/lib/actions/profile", () => ({
  checkUsername: (...args: unknown[]) => checkUsername(...args),
}));
vi.mock("@/lib/actions/credentials", () => ({
  submitCredentialImage: vi.fn(async () => ({ ok: true, data: null })),
  submitCredentialPdf: vi.fn(async () => ({ ok: true, data: null })),
}));
vi.mock("next/navigation", () => ({
  useRouter: () => ({ push: vi.fn(), refresh: vi.fn() }),
}));

import { CredentialForm, validateCredentialFileSelection } from "@/components/credentials/credential-form";
import { minutesLeft } from "@/components/onboarding/wizard-frame";
import { DepartmentSelect } from "@/components/profile/department-select";
import { UsernameField } from "@/components/profile/username-field";
import { graduationYears } from "@/lib/profile/options";

afterEach(cleanup);

beforeEach(() => {
  checkUsername.mockReset();
});

describe("Onboarding time-left estimate (UX-116)", () => {
  it("decreases evenly from 6 down to 1 across the 6 steps", () => {
    expect([1, 2, 3, 4, 5, 6].map((s) => minutesLeft(s))).toEqual([
      "about 6 min left",
      "about 5 min left",
      "about 4 min left",
      "about 3 min left",
      "about 2 min left",
      "about 1 min left",
    ]);
  });
});

describe("Onboarding University Batch & Department (UX-118)", () => {
  it("sorts upcoming graduation years first", () => {
    const years = graduationYears(new Date("2026-09-01T00:00:00Z"));
    expect(years.slice(0, 5)).toEqual([2026, 2027, 2028, 2029, 2030]);
    expect(years).toContain(2032);
    expect(years).toContain(2011);
  });

  it("filters and selects departments via searchable combobox", () => {
    const onChange = vi.fn();
    render(<DepartmentSelect onChange={onChange} />);
    const input = screen.getByTestId("department") as HTMLInputElement;
    fireEvent.focus(input);
    fireEvent.change(input, { target: { value: "Soft" } });
    expect(screen.getByRole("option", { name: "Software Engineering" })).toBeTruthy();
    expect(screen.queryByRole("option", { name: "Accounting and Finance" })).toBeNull();

    fireEvent.mouseDown(screen.getByRole("option", { name: "Software Engineering" }));
    expect(input.value).toBe("Software Engineering");
    expect(onChange).toHaveBeenCalledWith("Software Engineering");
  });
});

describe("Username taken suggestions (UX-115)", () => {
  it("shows 2 clickable available variants when username is taken", async () => {
    checkUsername.mockResolvedValueOnce({
      ok: true,
      data: { available: false, suggestions: ["aisha_1", "aisha_2"] },
    });
    const onValueChange = vi.fn();
    render(<UsernameField value="aisha" onValueChange={onValueChange} />);
    await waitFor(() => {
      expect(screen.getByTestId("username-suggestions")).toBeTruthy();
    });
    const chip = screen.getByRole("button", { name: "@aisha_1" });
    fireEvent.click(chip);
    expect(onValueChange).toHaveBeenCalledWith("aisha_1");
  });
});

describe("Credentials early file validation and duplicate title warning (UX-124)", () => {
  it("validates unsupported file types and oversized PDFs immediately", () => {
    const badType = new File(["hello"], "notes.txt", { type: "text/plain" });
    expect(validateCredentialFileSelection(badType)).toBe("Use a PDF, JPEG, PNG or WebP file.");

    const bigPdf = new File([new Uint8Array(6 * 1024 * 1024)], "big.pdf", { type: "application/pdf" });
    expect(validateCredentialFileSelection(bigPdf)).toBe("PDFs can be up to 5 MB.");

    const goodPdf = new File([new Uint8Array(1024)], "cert.pdf", { type: "application/pdf" });
    expect(validateCredentialFileSelection(goodPdf)).toBeNull();
  });

  it("warns early on duplicate certificate titles before submit", () => {
    render(
      <CredentialForm
        existing={[{ title: "AWS Certified Cloud Practitioner", issuer: "AWS", status: "approved" }]}
      />,
    );
    const titleInput = screen.getByLabelText("Title");
    fireEvent.change(titleInput, { target: { value: "aws certified cloud practitioner" } });
    expect(screen.getByTestId("credential-duplicate-title").textContent).toContain("AWS Certified Cloud Practitioner");
  });
});
