/**
 * The market golden world as data, so the same facts are built twice: on the current stack by
 * packages/testing/test/market.golden.test.ts (rows in its tables, the stack's functions) and in market's own schema by
 * services/market/test/golden (copies and grants). Ids are fixed and RFC 4122 (version 4 bits); domains end in `.test`;
 * names are distinctive and nobody's.
 *
 * One university. Riya is a recruiter at kestrelfin.test; Amna a student; Sara an accounts staff member (two-factor).
 */
const U = (i: number) => `99d00000-0000-4000-8000-0000000000${String(i).padStart(2, "0")}`;

export const UNI = "99d10000-0000-4000-8000-00000000000a";
export const UNIVERSITY = { id: UNI, name: "Market Golden University", slug: "market-golden", domain: "market-golden.test" };

export const RIYA = U(1);
export const AMNA = U(2);
export const SARA = U(11);
export const USERS = [RIYA, AMNA, SARA];
export const NAME: Record<string, string> = { [RIYA]: "Riya Osprey", [AMNA]: "Amna Osprey", [SARA]: "Sara Osprey" };
export const USERNAME: Record<string, string> = Object.fromEntries(USERS.map((u) => [u, `mg_${NAME[u]!.split(" ")[0]!.toLowerCase()}`]));
export const COMPANY_DOMAIN = "kestrelfin.test";
export const EMAIL: Record<string, string> = { [RIYA]: `riya@${COMPANY_DOMAIN}`, [AMNA]: `amna@${UNIVERSITY.domain}`, [SARA]: "sara@market-golden.test" };
export const ROLE: Record<string, string> = { [RIYA]: "recruiter", [AMNA]: "student", [SARA]: "student" };
export const STAFF: Record<string, string> = { [SARA]: "accounts" };

export const ORG_INPUT = { name: "Kestrel Fin", website: `https://www.${COMPANY_DOMAIN}`, size: "11-50", industry: "Fintech", city: "Karachi", signer_role: "Founder" };
export const LEAD = { name: "Nida Osprey", role: "Registrar", organisation: "Market Golden University", email: `nida@${UNIVERSITY.domain}`, message: "We would like the portal for our careers office." };

/** Inputs for the pure rules, recorded one by one. */
export const FILTERS: Record<string, unknown> = {
  ok: { skills: [{ skill: "python", min_level: 2 }], code_check: true, batch_from: "2025", active_days: "90", availability: ["internship"], city: "Lahore", remote: false },
  unknownKey: { salary: 1 },
  notObject: [],
  tooManySkills: { skills: Array.from({ length: 11 }, () => ({ skill: "go" })) },
  badLevel: { skills: [{ skill: "python", min_level: 5 }] },
  badTier: { min_tier: "gold" },
  badDays: { active_days: "7" },
  badAvailability: { availability: ["contract"] },
  badUniversities: { universities: ["x"] },
  badBatch: { batch_from: "25" },
  badCity: { city: "L" },
};
export const RUBRICS: Record<string, unknown> = {
  ok: [{ criterion: "Code", weight: 60 }, { criterion: "Design", weight: 40 }],
  one: [{ criterion: "Code", weight: 100 }],
  notHundred: [{ criterion: "Code", weight: 50 }, { criterion: "Design", weight: 40 }],
  shortName: [{ criterion: "C", weight: 50 }, { criterion: "Design", weight: 50 }],
};
export const REQUIREMENTS: Record<string, unknown> = { ok: [{ skill: "react", min_level: 2 }], upper: [{ skill: "React", min_level: 2 }], zero: [{ skill: "react", min_level: 0 }], notArray: {} };
export const COLOURS: Record<string, unknown> = {
  ok: { primary: { light: "#0E0D0B", dark: "#F0EFED" } },
  lightLow: { primary: { light: "#ffffff", dark: "#000000" } },
  darkLow: { accent: { light: "#0E0D0B", dark: "#111111" } },
  notHex: { accent: { light: "red", dark: "#000000" } },
};
export const BLOCKS: Record<string, unknown> = {
  ok: [{ type: "text", text: "Hello" }, { type: "events", count: 3 }, { type: "links", items: [{ label: "Site", url: "https://x.test" }] }],
  image: [{ type: "image", path: "elsewhere/x.webp" }],
  count: [{ type: "events", count: 11 }],
  unknown: [{ type: "video" }],
  links: [{ type: "links", items: [{ label: "", url: "http://x.test" }] }],
  ids: [{ type: "ventures", ids: ["nope"] }],
};
export const TOPICS = ["Which Religion do you follow?", "Your political party", "Which club would you join?", "unhealthy snacks", "Do you pay zakat?"];
export const GROUPS = [
  [{ label: "CS", count: 9 }, { label: "EE", count: 3 }, { label: "ME", count: 6 }],
  [{ label: "A", count: 2 }, { label: "B", count: 1 }, { label: "C", count: 7 }],
  [{ label: "A", count: 12 }, { label: "B", count: 8 }],
];
export const NAMES = ["Kestrel  Labs (Pvt.) Ltd", "--Hello World--", "Ünicode café", ""];
