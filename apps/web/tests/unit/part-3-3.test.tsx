// @vitest-environment jsdom
import { render, screen } from "@testing-library/react";
import { describe, expect, it, vi } from "vitest";
import { ProfileCredentials } from "@/components/credentials/profile-credentials";
import type { ProfileCredential } from "@/lib/data/credentials";
import { COMPONENT_INFO, REQUIREMENT_LABELS } from "@/lib/ranking/labels";

vi.mock("next/navigation", () => ({ useRouter: () => ({ refresh: vi.fn(), push: vi.fn() }) }));
vi.mock("@/lib/actions/record", () => ({
  setRecordDisplay: vi.fn(async () => ({ ok: true, data: null })),
  startClaimEmail: vi.fn(async () => ({ ok: true, data: { challengeId: "00000000-0000-4000-8000-000000000001" } })),
  confirmClaimEmail: vi.fn(async () => ({ ok: true, data: { claimed: 1 } })),
}));

describe("Part 3.3: profile event certificates and Formula v3 labels", () => {
  it("renders signed event certificates with Verified badge, verify link, and owner hide button", () => {
    const items: ProfileCredential[] = [
      {
        id: "record:11111111-1111-4111-8111-111111111111",
        source: "event",
        title: "Attended · Systems Workshop",
        issuer: "IEEE NUTECH",
        issuedLabel: "14 Dec 2026",
        issuedSort: "2026-12-14",
        expiresLabel: null,
        recognised: false,
        verifyUrl: null,
        code: "ABCD1234EF",
        entryId: "11111111-1111-4111-8111-111111111111",
        line: "Checked in at 10:05 PKT",
      },
      {
        id: "22222222-2222-4222-8222-222222222222",
        source: "uploaded",
        title: "AWS Cloud Practitioner",
        issuer: "Amazon Web Services",
        issuedLabel: "10 Dec 2026",
        issuedSort: "2026-12-10",
        expiresLabel: null,
        recognised: true,
        verifyUrl: "https://aws.amazon.com/verify",
        code: null,
        entryId: null,
        line: null,
      },
    ];
    render(<ProfileCredentials items={items} isOwner />);
    expect(screen.getByText("Attended · Systems Workshop")).toBeTruthy();
    expect(screen.getByText("IEEE NUTECH")).toBeTruthy();
    expect(screen.getByText("Verified")).toBeTruthy();
    expect(screen.getByTestId("hide-cert-11111111-1111-4111-8111-111111111111")).toBeTruthy();
    expect(screen.getByText("Recognised issuer")).toBeTruthy();
  });

  it("drops Luminary teacher_or_hire wording and notes 5 pts per verified-host event certificate", () => {
    expect("teacher_or_hire" in REQUIREMENT_LABELS).toBe(false);
    expect(COMPONENT_INFO.record.hint).toContain("5 pts");
  });
});
