import { readFileSync } from "node:fs";
import { describe, expect, it } from "vitest";
import { appStage } from "@/lib/app-gateway/gate";
import type { TokenGate } from "@/lib/services/session";
import { renderVectors, VECTORS_FILE } from "../../scripts/gate-vectors.mts";

const student: TokenGate = {
  has_profile: true,
  role: "student",
  university_id: "u1",
  onboarding_complete: true,
  onboarding_step: 6,
  agreement_version: 1,
  agreement_accepted: true,
  email_allowed: true,
};

describe("the app's gate (docs/mobile/plan.md §6)", () => {
  it("lets a finished student in, and nobody else", () => {
    expect(appStage({ aal: "aal1", gate: student })).toBe("ready");
    expect(appStage({ aal: "aal1", gate: null })).toBe("email_not_allowed");
    expect(appStage({ aal: "aal1", gate: { ...student, role: "recruiter" } })).toBe("use_website");
    expect(appStage({ aal: "aal1", gate: { ...student, role: "faculty" } })).toBe("portal_closed");
  });

  it("names the next thing to do, in web's order", () => {
    expect(appStage({ aal: "aal1", gate: { ...student, has_factor: true } })).toBe("two_factor");
    expect(appStage({ aal: "aal2", gate: { ...student, has_factor: true } })).toBe("ready");
    expect(appStage({ aal: "aal1", gate: { ...student, status: "deleting", agreement_accepted: false } })).toBe("deleting");
    expect(appStage({ aal: "aal1", gate: { ...student, agreement_accepted: false, onboarding_complete: false } })).toBe("agreement");
    expect(appStage({ aal: "aal1", gate: { ...student, onboarding_complete: false, onboarding_step: 3 } })).toBe("onboarding:github");
  });

  it("the app's vectors are up to date (pnpm --filter web gate:vectors)", () => {
    expect(readFileSync(VECTORS_FILE, "utf8")).toBe(renderVectors());
  });
});
