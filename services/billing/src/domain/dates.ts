/**
 * Counter periods, the final year and sponsorship end dates, in Pakistan time (Asia/Karachi, UTC+5 all year), pure.
 */
import type { Period } from "./entitlements";

const PKT_MS = 5 * 3600 * 1000;
const pkt = (d: Date) => new Date(d.getTime() + PKT_MS);
const fromPkt = (y: number, m: number, day = 1) => new Date(Date.UTC(y, m, day) - PKT_MS);

/**
 * `quota_period_start`: contact credits reset at each renewal (the paid subscription's period; a calendar month in
 * Pakistan time without one); competitions per calendar quarter; university fairs and hackathons per licence year
 * (from the licence's start, else the current subscription's, else the calendar year). Null for keys without one.
 */
export function periodStart(period: Period, now: Date, p: { subscriptionStart?: Date | null; licenceAnchor?: Date | null } = {}): Date | null {
  const l = pkt(now);
  const y = l.getUTCFullYear();
  const m = l.getUTCMonth();
  if (period === "quarter") return fromPkt(y, m - (m % 3));
  if (period === "month") return fromPkt(y, m);
  if (period === "billing_period") return p.subscriptionStart ?? fromPkt(y, m);
  if (period === "licence_year") {
    const anchor = p.subscriptionStart ?? p.licenceAnchor ?? null;
    if (!anchor) return fromPkt(y, 0);
    // Postgres: anchor + age(now, anchor) whole years.
    let years = now.getUTCFullYear() - anchor.getUTCFullYear();
    const shifted = (n: number) => {
      const d = new Date(anchor);
      d.setUTCFullYear(anchor.getUTCFullYear() + n);
      return d;
    };
    if (shifted(years) > now) years -= 1;
    return shifted(Math.max(years, 0));
  }
  return null;
}

/** `final_year_of`: the university's exception, else the year a batch graduates on the coming 1 September. */
export function finalYear(now: Date, exception: number | null): number {
  if (exception) return exception;
  const l = pkt(now);
  return l.getUTCFullYear() + (l.getUTCMonth() + 1 >= 9 ? 1 : 0);
}

/** `sponsorship_end_date`: the end of the first month (Pakistan time) at least the notice period away. */
export function sponsorshipEnd(now: Date, noticeDays: number): Date {
  const l = pkt(new Date(now.getTime() + noticeDays * 86400_000));
  return fromPkt(l.getUTCFullYear(), l.getUTCMonth() + 1);
}

/** A date as the stack printed it for people: `DD Mon YYYY` in Pakistan time. */
export function day(d: Date): string {
  const l = pkt(d);
  const months = ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"];
  return `${String(l.getUTCDate()).padStart(2, "0")} ${months[l.getUTCMonth()]} ${l.getUTCFullYear()}`;
}

/** Pakistan's date today, as YYYY-MM-DD (tax rates' effective dates). */
export const pktDate = (now: Date): string => pkt(now).toISOString().slice(0, 10);
/** The invoice year (Pakistan time). */
export const pktYear = (now: Date): number => pkt(now).getUTCFullYear();
