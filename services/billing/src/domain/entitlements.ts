/**
 * The entitlement registry's rules (PRD 4b.2 to 4b.4), pure: how grants merge (`entitlement_value`), what counts as
 * holding a key (`entitled`), which grant values fit a key (`check_grant`), and the names a value is published under
 * (canonical key, its aliases, and the derived `uni.dashboard_full` market reads).
 */
export type Subject = "user" | "org" | "university";
export type Kind = "bool" | "int" | "limit" | "enum";
export type Period = "none" | "billing_period" | "month" | "quarter" | "licence_year";

export interface Key {
  key: string;
  subject: Subject;
  kind: Kind;
  period: Period;
  free_value: unknown;
  levels: string[] | null;
  label: string;
}

const num = (v: unknown): number => Number(typeof v === "string" ? v : v ?? 0);

/** `entitlement_value`: free value plus every active (non add-on) grant; bool any, int and limit the maximum, enum the highest level. */
export function merge(k: Key, values: readonly unknown[]): unknown {
  const all = [...values, k.free_value];
  if (k.kind === "bool") return all.some((v) => v === true);
  if (k.kind === "enum") {
    const levels = k.levels ?? [];
    let best: unknown = null;
    let rank = -1;
    for (const v of all) {
      const i = levels.indexOf(String(v));
      if (i > rank) {
        rank = i;
        best = v;
      }
    }
    return best;
  }
  return Math.max(...all.map(num));
}

/** `entitled`: more than the free value (a true bool, a number above free, an enum above the lowest level, or a top-up left). */
export function entitled(k: Key, value: unknown, extras = 0): boolean {
  if (k.kind === "bool") return value === true;
  if (k.kind === "enum") return (k.levels ?? []).indexOf(String(value)) > 0;
  return num(value) > num(k.free_value) || (k.kind === "limit" && extras > 0);
}

/** `check_grant`: the reason a grant is refused (and the values its wording carries), or null. */
export function checkGrant(k: Key, subjectType: Subject, value: unknown, source: string): [string, ...(string | number)[]] | null {
  if (k.subject !== subjectType) return ["entitlement_belongs_to_a_subject", k.key, k.subject];
  const n = typeof value === "number" ? value : NaN;
  const bad =
    (k.kind === "bool" && typeof value !== "boolean") ||
    ((k.kind === "int" || k.kind === "limit") && (typeof value !== "number" || n < 0 || !Number.isInteger(n))) ||
    (k.kind === "enum" && (typeof value !== "string" || !(k.levels ?? []).includes(value)));
  if (bad) return ["that_value_doesn_t_fit_entitlement", k.key];
  if (source === "add_on" && k.kind !== "limit") return ["add_ons_only_top_up_limits"];
  return null;
}

/** Levels of `uni.dashboard` at or above which market's derived `uni.dashboard_full` is true (`uni_entitled`). */
const DASHBOARD_FULL = ["full", "accreditation"];

/**
 * What a subject's effective values look like to the services that copy them: each canonical key under its own name
 * and every alias, null when the value is back at its free value (so a copy reads "not entitled"), and market's
 * derived `uni.dashboard_full`. Billing-only keys (`hire_fee.waived`) are not published.
 */
export function publishedValues(keys: readonly Key[], aliases: ReadonlyMap<string, readonly string[]>, values: ReadonlyMap<string, unknown>, extras: ReadonlyMap<string, number>): Map<string, unknown> {
  const out = new Map<string, unknown>();
  for (const k of keys) {
    if (k.key === "hire_fee.waived") continue;
    const v = values.get(k.key) ?? k.free_value;
    const shown = entitled(k, v, extras.get(k.key) ?? 0) ? (k.kind === "limit" ? num(v) + (extras.get(k.key) ?? 0) : v) : null;
    for (const name of [k.key, ...(aliases.get(k.key) ?? [])]) out.set(name, shown);
    if (k.key === "uni.dashboard") out.set("uni.dashboard_full", DASHBOARD_FULL.includes(String(v)) ? true : null);
  }
  return out;
}
