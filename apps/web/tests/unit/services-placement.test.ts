import { describe, expect, it } from "vitest";
import { placement } from "../../../../packages/host/src/placement";
import { PLACEMENT, resolveServiceUrl } from "@/lib/services/placement";

describe("web's service placement (W13)", () => {
  it("is the host's table", () => {
    expect(PLACEMENT).toEqual(placement);
  });
  it("resolves SERVICE_URL_<NAME> first, then the container's URL", () => {
    expect(resolveServiceUrl("people", { CORE_A_URL: "http://a", SERVICE_URL_PEOPLE: "http://p" })).toBe("http://p");
    expect(resolveServiceUrl("billing", { CORE_B_URL: "http://b" })).toBe("http://b");
  });
});
