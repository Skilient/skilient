/**
 * Pure domain rules for paid event tickets (December 2026 rework, part 3b).
 * - Q42: 0% Skilient fee on a host's first paid event.
 * - Q46: Whoever cancels bears the gateway fee.
 * - Q49/Q50: Configurable fee split (buyer pays vs host absorbs); Skilient rate starts at 0%.
 * - Q43/Q51: Verified hosts (verified society/org) get 80% weekly early release + 20% held until event end + hold_days;
 *   students/unverified hosts have 100% held until event end + hold_days; first payout requires manual review.
 */

export type HostType = "user" | "society" | "org";
export type PayoutMethod = "bank" | "jazzcash" | "easypaisa" | "raast";
export type FeeBearer = "buyer" | "host";
export type CancelledBy = "host" | "buyer";

export interface TicketFeeConfig {
  rate_pct: number;
  gateway_fee_pct: number;
  pass_gateway_fee: boolean;
  monthly_payout_cap_pkr: number;
  payout_hold_days: number;
  verified_early_pct: number;
  gateway_enabled: boolean;
}

export const DEFAULT_TICKET_FEE_CONFIG: TicketFeeConfig = {
  rate_pct: 0,
  gateway_fee_pct: 2.5,
  pass_gateway_fee: false,
  monthly_payout_cap_pkr: 500000,
  payout_hold_days: 3,
  verified_early_pct: 80,
  gateway_enabled: false,
};

const num = (v: unknown, fallback: number, min: number, max: number): number =>
  typeof v === "number" && Number.isFinite(v) && v >= min && v <= max ? v : fallback;

const int = (v: unknown, fallback: number, min: number, max: number): number =>
  typeof v === "number" && Number.isInteger(v) && v >= min && v <= max ? v : fallback;

export function parseTicketFeeConfig(raw: unknown): TicketFeeConfig {
  if (!raw || typeof raw !== "object" || Array.isArray(raw)) return { ...DEFAULT_TICKET_FEE_CONFIG };
  const r = raw as Record<string, unknown>;
  return {
    rate_pct: num(r["rate_pct"], DEFAULT_TICKET_FEE_CONFIG.rate_pct, 0, 30),
    gateway_fee_pct: num(r["gateway_fee_pct"], DEFAULT_TICKET_FEE_CONFIG.gateway_fee_pct, 0, 15),
    pass_gateway_fee: typeof r["pass_gateway_fee"] === "boolean" ? r["pass_gateway_fee"] : DEFAULT_TICKET_FEE_CONFIG.pass_gateway_fee,
    monthly_payout_cap_pkr: int(r["monthly_payout_cap_pkr"], DEFAULT_TICKET_FEE_CONFIG.monthly_payout_cap_pkr, 0, Number.MAX_SAFE_INTEGER),
    payout_hold_days: int(r["payout_hold_days"], DEFAULT_TICKET_FEE_CONFIG.payout_hold_days, 0, 30),
    verified_early_pct: int(r["verified_early_pct"], DEFAULT_TICKET_FEE_CONFIG.verified_early_pct, 0, 100),
    gateway_enabled: typeof r["gateway_enabled"] === "boolean" ? r["gateway_enabled"] : DEFAULT_TICKET_FEE_CONFIG.gateway_enabled,
  };
}

export interface TicketQuoteInput {
  pricePkr: number;
  feeBearer: FeeBearer;
  firstPaidEvent: boolean;
  config: TicketFeeConfig;
}

export interface TicketQuote {
  ticketPricePkr: number;
  skilientFeePkr: number;
  gatewayFeePkr: number;
  totalBuyerPkr: number;
  netHostPkr: number;
  feeBearer: FeeBearer;
  firstPaidEvent: boolean;
}

/**
 * Computes buyer total, Skilient fee, gateway fee, and net host payout in whole PKR.
 * Double-entry invariant: totalBuyerPkr === skilientFeePkr + gatewayFeePkr + netHostPkr
 * (unless host fees exceed ticket price, in which case netHostPkr floors at 0).
 */
export function quoteTicketCheckout(input: TicketQuoteInput): TicketQuote {
  const { pricePkr, feeBearer, firstPaidEvent, config } = input;
  const skilientFeePkr = firstPaidEvent ? 0 : Math.round(pricePkr * (config.rate_pct / 100));
  const gatewayFeePkr = Math.round(pricePkr * (config.gateway_fee_pct / 100));

  if (feeBearer === "buyer") {
    const totalBuyerPkr = pricePkr + skilientFeePkr + (config.pass_gateway_fee ? gatewayFeePkr : 0);
    const netHostPkr = Math.max(0, pricePkr - (config.pass_gateway_fee ? 0 : gatewayFeePkr));
    return { ticketPricePkr: pricePkr, skilientFeePkr, gatewayFeePkr, totalBuyerPkr, netHostPkr, feeBearer, firstPaidEvent };
  }

  const totalBuyerPkr = pricePkr;
  const netHostPkr = Math.max(0, pricePkr - skilientFeePkr - gatewayFeePkr);
  return { ticketPricePkr: pricePkr, skilientFeePkr, gatewayFeePkr, totalBuyerPkr, netHostPkr, feeBearer, firstPaidEvent };
}

export interface TicketRefundInput {
  totalBuyerPkr: number;
  ticketPricePkr: number;
  gatewayFeePkr: number;
  cancelledBy: CancelledBy;
}

export interface TicketRefund {
  refundBuyerPkr: number;
  hostGatewayFeePkr: number;
  buyerGatewayFeePkr: number;
}

/**
 * Q46 ("whoever cancels bears gateway fee"):
 * - Host cancels: buyer receives full totalBuyerPkr; host bears gatewayFeePkr.
 * - Buyer cancels: buyer receives max(0, ticketPricePkr - gatewayFeePkr); host bears 0.
 */
export function computeRefund(input: TicketRefundInput): TicketRefund {
  const { totalBuyerPkr, ticketPricePkr, gatewayFeePkr, cancelledBy } = input;
  if (cancelledBy === "host") {
    return {
      refundBuyerPkr: totalBuyerPkr,
      hostGatewayFeePkr: gatewayFeePkr,
      buyerGatewayFeePkr: 0,
    };
  }
  const refundBuyerPkr = Math.max(0, ticketPricePkr - gatewayFeePkr);
  return {
    refundBuyerPkr,
    hostGatewayFeePkr: 0,
    buyerGatewayFeePkr: Math.min(ticketPricePkr, gatewayFeePkr),
  };
}

export interface PayoutScheduleInput {
  netHostPkr: number;
  hostVerified: boolean;
  eventEndsAt: Date;
  config: TicketFeeConfig;
  isFirstPayout: boolean;
  now?: Date;
}

export interface PayoutSlice {
  kind: "early_80" | "final_release";
  amountPkr: number;
  status: "held" | "pending_review";
  releaseAfter: Date;
  firstPayout: boolean;
}

const DAY_MS = 86_400_000;

/**
 * Splits a paid ticket's net host amount into payout batch slices:
 * - Verified host (society/org, Q51): verified_early_pct (default 80%) in weekly early_80,
 *   remainder (20%) in final_release held until eventEndsAt + payout_hold_days.
 * - Student or unverified host (Q43): 100% in final_release held until eventEndsAt + payout_hold_days.
 * - First payout starts in pending_review for ops verification.
 */
export function computePayoutSchedule(input: PayoutScheduleInput): PayoutSlice[] {
  const { netHostPkr, hostVerified, eventEndsAt, config, isFirstPayout } = input;
  const now = input.now ?? new Date();
  const status: "held" | "pending_review" = isFirstPayout ? "pending_review" : "held";
  const finalReleaseAfter = new Date(eventEndsAt.getTime() + config.payout_hold_days * DAY_MS);

  if (hostVerified && config.verified_early_pct > 0) {
    const earlyPkr = Math.round(netHostPkr * (config.verified_early_pct / 100));
    const finalPkr = netHostPkr - earlyPkr;
    const weeklyRelease = new Date(now.getTime() + 7 * DAY_MS);
    const earlyReleaseAfter = weeklyRelease.getTime() <= finalReleaseAfter.getTime() ? weeklyRelease : finalReleaseAfter;

    const slices: PayoutSlice[] = [];
    if (earlyPkr > 0) {
      slices.push({
        kind: "early_80",
        amountPkr: earlyPkr,
        status,
        releaseAfter: earlyReleaseAfter,
        firstPayout: isFirstPayout,
      });
    }
    if (finalPkr > 0 || slices.length === 0) {
      slices.push({
        kind: "final_release",
        amountPkr: finalPkr,
        status,
        releaseAfter: finalReleaseAfter,
        firstPayout: isFirstPayout,
      });
    }
    return slices;
  }

  return [
    {
      kind: "final_release",
      amountPkr: netHostPkr,
      status,
      releaseAfter: finalReleaseAfter,
      firstPayout: isFirstPayout,
    },
  ];
}
