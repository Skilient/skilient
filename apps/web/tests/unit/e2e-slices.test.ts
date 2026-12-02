import { readdirSync } from "node:fs";
import { join } from "node:path";
import { describe, expect, it } from "vitest";
import { selectedSpecs, SPEC_SLICES } from "../e2e/slices";

describe("E2E slice manifest (W13)", () => {
  it("names every spec file exactly once", () => {
    const files = readdirSync(join(__dirname, "..", "e2e")).filter((f) => f.endsWith(".spec.ts")).sort();
    expect(Object.keys(SPEC_SLICES).sort()).toEqual(files);
  });
  it("selects by slice and leaves faculty portal specs out", () => {
    expect(selectedSpecs({ E2E_SLICE: "d" })).not.toContain("**/teacher.spec.ts");
    expect(selectedSpecs({ E2E_SLICE: "a", E2E_PORTED: "1" })).toContain("**/auth.spec.ts");
  });
});
