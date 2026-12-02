import { beforeEach, describe, expect, it, vi } from "vitest";

const publicPlans = vi.fn();
const publicPricingExtras = vi.fn();
const landingStats = vi.fn();
const cacheSpy = vi.hoisted(() => vi.fn((...args: unknown[]) => args[0]));

vi.mock("@/lib/services/billing-public", () => ({ billingPublic: () => ({ publicPlans, publicPricingExtras }) }));
vi.mock("@/lib/services/market-public", () => ({ marketPublic: () => ({ landingStats }) }));
vi.mock("@/lib/services/server", () => ({ viewerClaims: vi.fn() }));
vi.mock("@/lib/log", () => ({ logger: { error: vi.fn(), warn: vi.fn(), info: vi.fn() } }));
// Pass-through: the loader is what the cache wraps, so checking it checks what gets cached.
vi.mock("next/cache", () => ({ unstable_cache: cacheSpy }));

import { getLandingStats, getPricingExtras, getPublicPlans, loadLandingStats, loadPricingExtras, loadPublicPlans } from "@/lib/data/marketing";

// The cache calls happen at import; take them before the runner clears mock history between tests.
const cachedWith = cacheSpy.mock.calls.map(([fn, key]) => ({ fn, key }));

describe("public marketing reads", () => {
  beforeEach(() => {
    publicPlans.mockReset();
    publicPricingExtras.mockReset();
    landingStats.mockReset();
  });

  it("caches the loader that throws on error, so a failed read is never stored", () => {
    expect(cachedWith).toEqual(
      expect.arrayContaining([
        { fn: loadPublicPlans, key: ["marketing-public-plans-v2"] },
        { fn: loadPricingExtras, key: ["marketing-pricing-extras-v2"] },
        { fn: loadLandingStats, key: ["marketing-landing-stats-v2"] },
      ]),
    );
  });

  it("the loaders throw when the service read fails", async () => {
    publicPlans.mockRejectedValue(new Error("unavailable"));
    publicPricingExtras.mockRejectedValue(new Error("unavailable"));
    landingStats.mockRejectedValue(new Error("unavailable"));
    await expect(loadPublicPlans()).rejects.toThrow("unavailable");
    await expect(loadPricingExtras()).rejects.toThrow("unavailable");
    await expect(loadLandingStats()).rejects.toThrow("unavailable");
  });

  it("the page reads fall back to empty values on failure, and return the data on success", async () => {
    publicPlans.mockRejectedValueOnce(new Error("connection failure"));
    await expect(getPublicPlans()).resolves.toEqual([]);

    publicPlans.mockResolvedValueOnce({ json: JSON.stringify([{ id: "student_pro_monthly", price_pkr: 399 }]) });
    await expect(getPublicPlans()).resolves.toEqual([{ id: "student_pro_monthly", price_pkr: 399 }]);

    publicPricingExtras.mockRejectedValueOnce(new Error("connection failure"));
    await expect(getPricingExtras()).resolves.toEqual({ add_ons: null, hire_fees: null, trial_days: null });

    landingStats.mockRejectedValueOnce(new Error("connection failure"));
    await expect(getLandingStats()).resolves.toMatchObject({ universities: [], verified_students: null });
  });
});
