import { createHash } from "node:crypto";
import { describe, expect, it } from "vitest";
import { computeEventBlockReason } from "../../src/domain/events";

const sha = (s: string) => createHash("sha256").update(s, "utf8").digest("hex");

describe("computeEventBlockReason (UX-065)", () => {
  const now = new Date("2026-11-20T10:00:00Z");
  const baseEvent = {
    status: "published",
    ends_at: new Date("2026-11-25T15:00:00Z"),
    university_id: "uni-1",
    registration_opens_at: null,
    registration_closes_at: null,
    eligibility: { scope: "university", departments: [], batches: [] },
  };
  const student = {
    role: "student",
    status: "active",
    university_id: "uni-1",
    department_hash: sha("Computer Science"),
    graduation_year: 2027,
  };

  it("returns null when viewer can register", () => {
    expect(computeEventBlockReason(baseEvent, student, now)).toBeNull();
  });

  it("blocks cancelled and ended events", () => {
    expect(computeEventBlockReason({ ...baseEvent, status: "cancelled" }, student, now)?.text).toBe("This event was cancelled.");
    expect(computeEventBlockReason({ ...baseEvent, status: "ended" }, student, now)?.text).toBe("This event has ended.");
  });

  it("blocks when registration has closed", () => {
    const res = computeEventBlockReason({ ...baseEvent, registration_closes_at: new Date("2026-11-19T12:00:00Z") }, student, now);
    expect(res?.reason).toBe("block_closed");
    expect(res?.text).toBe("Registration has closed.");
  });

  it("blocks with batch/department restriction wording when viewer is ineligible", () => {
    const batchOnly = computeEventBlockReason(
      { ...baseEvent, eligibility: { scope: "groups", departments: [], batches: [2028] } },
      student,
      now,
    );
    expect(batchOnly?.reason).toBe("block_groups");
    expect(batchOnly?.text).toBe("For 2028 only.");

    const deptOnly = computeEventBlockReason(
      { ...baseEvent, eligibility: { scope: "groups", departments: ["Software Engineering"], batches: [] } },
      student,
      now,
    );
    expect(deptOnly?.text).toBe("For Software Engineering only.");

    const matchingGroup = computeEventBlockReason(
      { ...baseEvent, eligibility: { scope: "groups", departments: ["Computer Science"], batches: [2027] } },
      student,
      now,
    );
    expect(matchingGroup).toBeNull();
  });
});
