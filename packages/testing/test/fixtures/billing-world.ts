/**
 * The billing golden world as data, so the same facts are built twice: on the current stack by
 * packages/testing/test/billing.golden.test.ts (rows in its tables, the stack's functions) and in billing's own schema
 * by services/billing/test/golden (copies, grants and the market and people facts as their batch reads return them).
 * Ids are fixed and RFC 4122 (version 4 bits); domains end in `.test`; names are distinctive and nobody's.
 *
 * One university (claimed: Uma owns it). Amna and Bilal are students (Bilal in the final year); Riya is the admin and
 * Omar the billing member of Kestrel Pay (verified, Sindh); Sara is accounts staff and Sami a super admin (both on
 * two-factor).
 */
const U = (i: number) => `99e00000-0000-4000-8000-0000000000${String(i).padStart(2, "0")}`;

export const UNI = "99e10000-0000-4000-8000-00000000000a";
export const UNIVERSITY = { id: UNI, name: "Billing Golden University", slug: "billing-golden", domain: "billing-golden.test", city: "Karachi", province: "Sindh" };
export const ORG = "99e20000-0000-4000-8000-00000000000b";
export const COMPANY = { id: ORG, name: "Kestrel Pay", slug: "kestrel-pay", domain: "kestrelpay.test", city: "Karachi", province: "Sindh" };

export const AMNA = U(1);
export const BILAL = U(2);
export const RIYA = U(3);
export const OMAR = U(4);
export const UMA = U(5);
export const SARA = U(11);
export const SAMI = U(12);
export const USERS = [AMNA, BILAL, RIYA, OMAR, UMA, SARA, SAMI];
export const NAME: Record<string, string> = {
  [AMNA]: "Amna Plover",
  [BILAL]: "Bilal Plover",
  [RIYA]: "Riya Plover",
  [OMAR]: "Omar Plover",
  [UMA]: "Uma Plover",
  [SARA]: "Sara Plover",
  [SAMI]: "Sami Plover",
};
export const USERNAME: Record<string, string> = Object.fromEntries(USERS.map((u) => [u, `bg_${NAME[u]!.split(" ")[0]!.toLowerCase()}`]));
export const EMAIL: Record<string, string> = {
  [AMNA]: `amna@${UNIVERSITY.domain}`,
  [BILAL]: `bilal@${UNIVERSITY.domain}`,
  [RIYA]: `riya@${COMPANY.domain}`,
  [OMAR]: `omar@${COMPANY.domain}`,
  [UMA]: `uma@${UNIVERSITY.domain}`,
  [SARA]: `sara@${UNIVERSITY.domain}`,
  [SAMI]: `sami@${UNIVERSITY.domain}`,
};
/** The role the signup metadata carries (the stack's signup trigger refuses other domains without it). */
export const ROLE: Record<string, string> = { [AMNA]: "student", [BILAL]: "student", [RIYA]: "recruiter", [OMAR]: "recruiter", [UMA]: "university_admin", [SARA]: "student", [SAMI]: "student" };
export const STAFF: Record<string, string> = { [SARA]: "accounts", [SAMI]: "super_admin" };
/** Organisation seats: Riya the admin, Omar the billing member. */
export const ORG_ROLE: Record<string, string> = { [RIYA]: "admin", [OMAR]: "billing" };
/** Who signs in with two-factor (staff, the organisation's members, the university's owner). */
export const AAL2 = new Set([RIYA, OMAR, UMA, SARA, SAMI]);
/** The graduation year Bilal has: the final year on the platform rule (1 September), for a date in this case's year. */
export const finalYear = (now: Date) => now.getUTCFullYear() + (now.getUTCMonth() + 1 >= 9 ? 1 : 0);

/** A tax rate the accounts staff enter for Sindh (the rate a quote applies). */
export const SINDH_TAX = { province: "Sindh", label: "Sindh sales tax on services", rate: 0.13, reason: "Accountant's advice for the golden world" };

/** Grants recorded one by one: [subject type, subject, key, value, source]. */
export const MERGE_GRANTS: [string, string, string, unknown, string][] = [
  ["user", AMNA, "cv.templates", 3, "admin"],
  ["user", AMNA, "cv.templates", 5, "admin"],
  ["user", AMNA, "cv.pdf_export", true, "admin"],
  ["user", AMNA, "student.plan", "pro", "admin"],
  ["org", ORG, "org.plan", "starter", "admin"],
  ["org", ORG, "org.plan", "growth", "admin"],
  ["org", ORG, "org.seats", 4, "admin"],
  ["university", UNI, "uni.dashboard", "full", "admin"],
  ["university", UNI, "uni.job_fairs", 2, "admin"],
];
/** Keys read for each subject after the grants: canonical names, aliases, unknown and wrong-subject keys. */
export const READ_KEYS: Record<string, string[]> = {
  user: ["cv.templates", "cv.pdf_export", "student.plan", "privacy.viewer_names", "cv.viewer_names", "insights.post_survey", "org.seats", "nope.key"],
  org: ["org.plan", "org.seats", "seats", "saved_searches", "contact.credits", "competitions.create", "api.access", "student.plan"],
  university: ["uni.plan", "uni.dashboard", "uni.job_fairs", "uni.hackathons", "uni.admin_seats", "uni.sponsored_pro"],
};

/** Checkout inputs (subject, plan, currency, gateway) recorded with fresh keys. */
export const CHECKOUTS: Record<string, [string, string, string, string]> = {
  studentMonthly: ["user", "student_pro_monthly", "PKR", "simulated"],
  studentYearly: ["user", "student_pro_yearly", "PKR", "simulated"],
  studentUsd: ["user", "student_pro_monthly", "USD", "simulated"],
  orgStarterPkr: ["org", "recruiter_starter_monthly", "PKR", "simulated"],
  orgGrowthUsd: ["org", "recruiter_growth_yearly", "USD", "simulated"],
  orgEnterprise: ["org", "recruiter_enterprise_yearly", "PKR", "simulated"],
  orgWrongGateway: ["org", "recruiter_starter_monthly", "USD", "safepay"],
  uniPlan: ["university", "uni_basic_yearly", "PKR", "simulated"],
  unknownPlan: ["user", "nope_plan", "PKR", "simulated"],
};

/** A fixed idempotency key per step (16 to 80 characters). */
export const key = (s: string) => `golden-key-${s}`.padEnd(16, "0");
