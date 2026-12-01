/**
 * Prices, quotes and plan order (PRD 4a, 4b.5, 4b.10), pure. Amounts come only from plan and add-on rows and the
 * tax rates staff entered; nothing here reads a price from the client.
 */
import type { Subject } from "./entitlements";

export interface Plan {
  id: string;
  audience: Subject;
  tier: string;
  label: string;
  interval: "month" | "year";
  price_pkr: number | null;
  price_usd: number | null;
  grants: Record<string, unknown>;
  self_serve: boolean;
  active: boolean;
  position: number;
}

export interface Line {
  description: string;
  quantity: number;
  unit_amount: number;
  amount: number;
}

export interface TaxRate {
  label: string;
  province: string;
  rate: number;
}

export interface Quote {
  lines: Line[];
  subtotal: number;
  tax_lines: { label: string; province: string; rate: number; amount: number }[];
  tax_total: number;
  total: number;
  currency: "PKR" | "USD";
  draft_reasons: string[];
  document: "receipt" | "invoice";
}

/** Rounds to paisa or cents as numeric(12, 2) does (half away from zero). */
export const round2 = (n: number): number => Math.sign(n) * Math.round(Math.abs(n) * 100 + Number.EPSILON) / 100;

/** `plan_rank`: tier then interval (yearly above monthly of the same tier). */
export function planRank(p: Pick<Plan, "tier" | "interval">): number {
  const tier = p.tier === "pro" || p.tier === "starter" || p.tier === "basic" ? 1 : p.tier === "growth" ? 2 : p.tier === "enterprise" || p.tier === "campus" ? 3 : 0;
  return tier * 10 + (p.interval === "year" ? 1 : 0);
}

/** `check_gateway`: PKR through the local gateways, USD through the merchant of record (the simulated one for both). */
export function checkGateway(gateway: string, currency: string): boolean {
  return (currency === "PKR" && ["simulated", "safepay", "payfast"].includes(gateway)) || (currency === "USD" && ["simulated", "paddle"].includes(gateway));
}

/** `company_complete`: legal name, NTN and address (and STRN when the document carries tax). */
export function companyComplete(c: Record<string, unknown>, withTax: boolean): boolean {
  const has = (k: string) => typeof c[k] === "string" && (c[k] as string).trim() !== "";
  return has("legal_name") && has("ntn") && has("address") && (!withTax || has("strn"));
}

/**
 * `billing_quote`: subtotal, provincial tax on organisation and university PKR invoices (the subject's province's
 * rate on today's date), total and the reasons the document would be a draft. Students' prices include tax (a
 * receipt); USD goes through the merchant of record.
 */
export function quote(p: { subject: Subject; lines: Line[]; currency: "PKR" | "USD"; rate: TaxRate | null; company: Record<string, unknown> }): Quote {
  const subtotal = round2(p.lines.reduce((s, l) => s + Number(l.amount), 0));
  const taxable = (p.subject === "org" || p.subject === "university") && p.currency === "PKR";
  const reasons: string[] = [];
  let tax = 0;
  let taxLines: Quote["tax_lines"] = [];
  if (taxable) {
    if (!p.rate) reasons.push("tax_rate_missing");
    else {
      tax = round2(subtotal * p.rate.rate);
      taxLines = [{ label: p.rate.label, province: p.rate.province, rate: p.rate.rate, amount: tax }];
    }
  }
  if (!companyComplete(p.company, taxable)) reasons.push("company_details_missing");
  return { lines: p.lines, subtotal, tax_lines: taxLines, tax_total: tax, total: round2(subtotal + tax), currency: p.currency, draft_reasons: reasons, document: p.subject === "user" ? "receipt" : "invoice" };
}

/** The plan's line on a checkout or renewal. */
export function planLine(p: Pick<Plan, "label" | "interval">, price: number, renewal = false): Line {
  return { description: `${p.label} (${p.interval === "year" ? "yearly" : "monthly"})${renewal ? " renewal" : ""}`, quantity: 1, unit_amount: price, amount: price };
}

/** The unused part of the current period, credited on an upgrade (at most the new price less one). */
export function upgradeCredit(periodAmount: number, start: Date, end: Date, now: Date, newPrice: number): number {
  const total = (end.getTime() - start.getTime()) / 1000;
  const left = Math.max((end.getTime() - now.getTime()) / 1000, 0);
  return Math.min(round2((periodAmount * left) / total), newPrice - 1);
}
