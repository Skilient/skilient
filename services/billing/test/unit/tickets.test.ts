/**
 * Pure domain rules for paid event tickets (December 2026 rework, part 3b):
 * - First paid event = 0% Skilient fee (Q42)
 * - Buyer-pays vs host-absorbs fee split, with optional gateway fee pass-through (Q49/Q50)
 * - Host-cancel full refund + host bears gateway fee vs buyer-cancel refund minus gateway fee (Q46)
 * - Verified host 80% early / 20% held +3d vs student/unverified 100% held +3d, plus first-payout review flag (Q43/Q51)
 */
import { describe, expect, it } from "vitest";
import {
  computePayoutSchedule,
  computeRefund,
  DEFAULT_TICKET_FEE_CONFIG,
  parseTicketFeeConfig,
  quoteTicketCheckout,
  type TicketFeeConfig,
} from "../../src/domain/tickets";

const withRate = (over: Partial<TicketFeeConfig>): TicketFeeConfig => ({
  ...DEFAULT_TICKET_FEE_CONFIG,
  ...over,
});

describe("ticket fee config parser", () => {
  it("falls back to Q50/Q52 defaults on missing or invalid fields", () => {
    expect(parseTicketFeeConfig(null)).toEqual({
      rate_pct: 0,
      gateway_fee_pct: 2.5,
      pass_gateway_fee: false,
      monthly_payout_cap_pkr: 500000,
      payout_hold_days: 3,
      verified_early_pct: 80,
      gateway_enabled: false,
    });
    expect(parseTicketFeeConfig({ rate_pct: 5, gateway_fee_pct: 3, pass_gateway_fee: true, gateway_enabled: true })).toEqual({
      rate_pct: 5,
      gateway_fee_pct: 3,
      pass_gateway_fee: true,
      monthly_payout_cap_pkr: 500000,
      payout_hold_days: 3,
      verified_early_pct: 80,
      gateway_enabled: true,
    });
    // Out-of-range values fall back to defaults.
    expect(parseTicketFeeConfig({ rate_pct: 99, payout_hold_days: 1.5, verified_early_pct: -10 })).toEqual(DEFAULT_TICKET_FEE_CONFIG);
  });
});

describe("quoteTicketCheckout (Q42, Q49, Q50)", () => {
  it("charges 0% Skilient fee on a host's first paid event even when rate_pct > 0 (Q42)", () => {
    const cfg = withRate({ rate_pct: 5, gateway_fee_pct: 2.5, pass_gateway_fee: false });
    const q = quoteTicketCheckout({ pricePkr: 1000, feeBearer: "buyer", firstPaidEvent: true, config: cfg });
    expect(q).toEqual({
      ticketPricePkr: 1000,
      skilientFeePkr: 0,
      gatewayFeePkr: 25,
      totalBuyerPkr: 1000,
      netHostPkr: 975,
      feeBearer: "buyer",
      firstPaidEvent: true,
    });
    expect(q.skilientFeePkr + q.gatewayFeePkr + q.netHostPkr).toBe(q.totalBuyerPkr);
  });

  it("applies buyer-pays split with pass_gateway_fee = false vs true (Q49/Q50)", () => {
    const cfgNoPass = withRate({ rate_pct: 5, gateway_fee_pct: 2.5, pass_gateway_fee: false });
    const q1 = quoteTicketCheckout({ pricePkr: 1000, feeBearer: "buyer", firstPaidEvent: false, config: cfgNoPass });
    expect(q1).toMatchObject({
      skilientFeePkr: 50,
      gatewayFeePkr: 25,
      totalBuyerPkr: 1050,
      netHostPkr: 975,
    });
    expect(q1.skilientFeePkr + q1.gatewayFeePkr + q1.netHostPkr).toBe(q1.totalBuyerPkr);

    const cfgPass = withRate({ rate_pct: 5, gateway_fee_pct: 2.5, pass_gateway_fee: true });
    const q2 = quoteTicketCheckout({ pricePkr: 1000, feeBearer: "buyer", firstPaidEvent: false, config: cfgPass });
    expect(q2).toMatchObject({
      skilientFeePkr: 50,
      gatewayFeePkr: 25,
      totalBuyerPkr: 1075,
      netHostPkr: 1000,
    });
    expect(q2.skilientFeePkr + q2.gatewayFeePkr + q2.netHostPkr).toBe(q2.totalBuyerPkr);
  });

  it("applies host-absorbs split where buyer pays exact face price (Q49)", () => {
    const cfg = withRate({ rate_pct: 5, gateway_fee_pct: 2.5, pass_gateway_fee: true });
    const q = quoteTicketCheckout({ pricePkr: 1000, feeBearer: "host", firstPaidEvent: false, config: cfg });
    expect(q).toEqual({
      ticketPricePkr: 1000,
      skilientFeePkr: 50,
      gatewayFeePkr: 25,
      totalBuyerPkr: 1000,
      netHostPkr: 925,
      feeBearer: "host",
      firstPaidEvent: false,
    });
    expect(q.skilientFeePkr + q.gatewayFeePkr + q.netHostPkr).toBe(q.totalBuyerPkr);
  });

  it("defaults to 0% Skilient fee at launch (Q50)", () => {
    const q = quoteTicketCheckout({ pricePkr: 2000, feeBearer: "buyer", firstPaidEvent: false, config: DEFAULT_TICKET_FEE_CONFIG });
    expect(q).toMatchObject({ skilientFeePkr: 0, gatewayFeePkr: 50, totalBuyerPkr: 2000, netHostPkr: 1950 });
  });
});

describe("computeRefund (Q46: whoever cancels bears gateway fee)", () => {
  it("refunds full totalBuyerPkr and charges gateway fee to host when host cancels", () => {
    expect(
      computeRefund({
        totalBuyerPkr: 1050,
        ticketPricePkr: 1000,
        gatewayFeePkr: 25,
        cancelledBy: "host",
      }),
    ).toEqual({
      refundBuyerPkr: 1050,
      hostGatewayFeePkr: 25,
      buyerGatewayFeePkr: 0,
    });
  });

  it("deducts gateway fee from ticket price and charges host 0 when buyer cancels", () => {
    expect(
      computeRefund({
        totalBuyerPkr: 1050,
        ticketPricePkr: 1000,
        gatewayFeePkr: 25,
        cancelledBy: "buyer",
      }),
    ).toEqual({
      refundBuyerPkr: 975,
      hostGatewayFeePkr: 0,
      buyerGatewayFeePkr: 25,
    });
  });

  it("floors buyer refund at 0 if gateway fee exceeds ticket price", () => {
    expect(
      computeRefund({
        totalBuyerPkr: 20,
        ticketPricePkr: 20,
        gatewayFeePkr: 30,
        cancelledBy: "buyer",
      }),
    ).toEqual({
      refundBuyerPkr: 0,
      hostGatewayFeePkr: 0,
      buyerGatewayFeePkr: 20,
    });
  });
});

describe("computePayoutSchedule (Q43, Q51)", () => {
  const now = new Date("2026-12-16T10:00:00Z");
  const eventEndsAt = new Date("2026-12-30T18:00:00Z");
  const expectedFinalRelease = new Date("2027-01-02T18:00:00Z"); // +3 days
  const expectedEarlyRelease = new Date("2026-12-23T10:00:00Z"); // +7 days

  it("splits verified host payouts 80% early_80 / 20% final_release +3d (Q51)", () => {
    const slices = computePayoutSchedule({
      netHostPkr: 1000,
      hostVerified: true,
      eventEndsAt,
      config: DEFAULT_TICKET_FEE_CONFIG,
      isFirstPayout: false,
      now,
    });
    expect(slices).toEqual([
      { kind: "early_80", amountPkr: 800, status: "held", releaseAfter: expectedEarlyRelease, firstPayout: false },
      { kind: "final_release", amountPkr: 200, status: "held", releaseAfter: expectedFinalRelease, firstPayout: false },
    ]);
    expect(slices.reduce((sum, s) => sum + s.amountPkr, 0)).toBe(1000);
  });

  it("holds 100% of student or unverified host payouts until eventEndsAt + 3d (Q43)", () => {
    const slices = computePayoutSchedule({
      netHostPkr: 975,
      hostVerified: false,
      eventEndsAt,
      config: DEFAULT_TICKET_FEE_CONFIG,
      isFirstPayout: false,
      now,
    });
    expect(slices).toEqual([
      { kind: "final_release", amountPkr: 975, status: "held", releaseAfter: expectedFinalRelease, firstPayout: false },
    ]);
  });

  it("marks first payout batches as pending_review for both verified and unverified hosts", () => {
    const verifiedFirst = computePayoutSchedule({
      netHostPkr: 975,
      hostVerified: true,
      eventEndsAt,
      config: DEFAULT_TICKET_FEE_CONFIG,
      isFirstPayout: true,
      now,
    });
    expect(verifiedFirst.map((s) => [s.kind, s.amountPkr, s.status, s.firstPayout])).toEqual([
      ["early_80", 780, "pending_review", true],
      ["final_release", 195, "pending_review", true],
    ]);

    const studentFirst = computePayoutSchedule({
      netHostPkr: 975,
      hostVerified: false,
      eventEndsAt,
      config: DEFAULT_TICKET_FEE_CONFIG,
      isFirstPayout: true,
      now,
    });
    expect(studentFirst).toEqual([
      { kind: "final_release", amountPkr: 975, status: "pending_review", releaseAfter: expectedFinalRelease, firstPayout: true },
    ]);
  });

  it("clamps early_80 release date to final_release when event ends within 7 days", () => {
    const soonEnds = new Date("2026-12-18T12:00:00Z"); // +3d = Dec 21, earlier than Dec 23
    const expectedClamped = new Date("2026-12-21T12:00:00Z");
    const slices = computePayoutSchedule({
      netHostPkr: 500,
      hostVerified: true,
      eventEndsAt: soonEnds,
      config: DEFAULT_TICKET_FEE_CONFIG,
      isFirstPayout: false,
      now,
    });
    expect(slices[0]!.releaseAfter).toEqual(expectedClamped);
    expect(slices[1]!.releaseAfter).toEqual(expectedClamped);
  });
});
