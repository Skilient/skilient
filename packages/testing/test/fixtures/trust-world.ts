/**
 * The trust golden world as data, so the same facts are built twice: on the current stack by
 * packages/testing/test/trust.golden.test.ts (rows in its tables, the stack's functions and triggers) and in trust's
 * own schema by services/trust/test/golden (the owners' contracts and events). Ids are fixed and RFC 4122 (version 4
 * bits); domains end in `.test`; names are distinctive and nobody's.
 *
 * One university. Amna posts twice; Bilal and Chen report. Mona and Omar moderate, Tariq reviews evidence, Sara is a
 * super admin. Every account is onboarded; staff sign in with two-factor (aal2) unless a case says otherwise.
 */
const pad = (i: number, n = 2) => String(i).padStart(n, "0");
const U = (i: number) => `99c00000-0000-4000-8000-0000000000${pad(i)}`;

export const UNI = "99c10000-0000-4000-8000-00000000000a";
export const UNIVERSITY = { id: UNI, name: "Trust Golden University", slug: "trust-golden", domain: "trust-golden.test" };

export const AMNA = U(1);
export const BILAL = U(2);
export const CHEN = U(3);
export const MONA = U(11);
export const OMAR = U(12);
export const TARIQ = U(13);
export const SARA = U(14);
export const STUDENTS = [AMNA, BILAL, CHEN];
export const STAFF = [MONA, OMAR, TARIQ, SARA];
export const USERS = [...STUDENTS, ...STAFF];

export const NAME: Record<string, string> = {
  [AMNA]: "Amna Kestrel",
  [BILAL]: "Bilal Kestrel",
  [CHEN]: "Chen Kestrel",
  [MONA]: "Mona Harrier",
  [OMAR]: "Omar Harrier",
  [TARIQ]: "Tariq Harrier",
  [SARA]: "Sara Harrier",
};
export const USERNAME: Record<string, string> = Object.fromEntries(USERS.map((u) => [u, `tg_${NAME[u]!.split(" ")[0]!.toLowerCase()}`]));
export const EMAIL: Record<string, string> = Object.fromEntries(USERS.map((u) => [u, `${USERNAME[u]!.slice(3)}@trust-golden.test`]));
export const ROLES: Record<string, string> = { [MONA]: "moderator", [OMAR]: "moderator", [TARIQ]: "trust_reviewer", [SARA]: "super_admin" };

export const POST = "99c20000-0000-4000-8000-000000000001";
export const POST_2 = "99c20000-0000-4000-8000-000000000002";
export const POST_BODY = "Selling answers to the database midterm, message me for the price list.";
export const POST_2_BODY = "Our robotics team meets on Thursday in the old lab, all welcome.";
export const MISSING = "99c30000-0000-4000-8000-000000000099";

export const DETAIL = "Asks for money for exam answers.";
export const LONG_DETAIL = "x".repeat(501);
export const APPEAL_BODY = "The post was a joke between classmates and I removed the price list straight away.";
export const FEEDBACK_BODY = "The leaderboard filter forgets my department when I come back to the page.";
export const FEEDBACK_REPLY = "Thanks, fixed in the next release.";

/** A config value that matches `societies.limits`'s schema, one that doesn't, and the stack's current value. */
export const SOCIETIES_LIMITS_V2 = { review_days: 4, max_officers: 15, induction_max_days: 30, induction_questions: 3, undecided_decline_days: 14 };
export const SOCIETIES_LIMITS_BAD = { review_days: -1, max_officers: 15, induction_max_days: 30, induction_questions: 3, undecided_decline_days: 14 };

/** Days from the recording's "now" for sanction ends (relative, so the case is the same every run). */
export const SUSPEND_DAYS = 3;
export const TOO_LONG_DAYS = 8;
