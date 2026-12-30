// Writes apps/mobile/test/fixtures/gate_vectors.json: what web's gate decides for every kind of account, which the
// Android app's Dart port of the gate is tested against (docs/mobile/plan.md §8).
//   pnpm --filter web gate:vectors          rewrite the file
// tests/unit/app-gate.test.ts fails when it is out of date.
import { writeFileSync } from "node:fs";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";
import { appStage } from "../lib/app-gateway/gate";
import type { TokenGate } from "../lib/services/session";

export const VECTORS_FILE = join(dirname(fileURLToPath(import.meta.url)), "../../mobile/test/fixtures/gate_vectors.json");

const student: TokenGate = {
  has_profile: true,
  role: "student",
  university_id: "00000000-0000-4000-8000-000000000001",
  onboarding_complete: true,
  onboarding_step: 6,
  agreement_version: 1,
  agreement_accepted: true,
  email_allowed: true,
  status: "active",
  portals: { recruiter: false, university: false },
  has_factor: false,
};

const states: [name: string, gate: TokenGate | null][] = [
  ["a student who is done", student],
  ["no gate claim", null],
  ["a graduate", { ...student, status: "graduate" }],
  ["a deleting account", { ...student, status: "deleting" }],
  ["a deleting account that hasn't finished onboarding", { ...student, status: "deleting", onboarding_complete: false, onboarding_step: 2 }],
  ["no profile", { ...student, has_profile: false }],
  ["an email domain that is no longer allowed", { ...student, email_allowed: false }],
  ["a new agreement version", { ...student, agreement_accepted: false }],
  ["the agreement before onboarding", { ...student, agreement_accepted: false, onboarding_complete: false, onboarding_step: 1 }],
  ...[0, 1, 2, 3, 4, 5, 6, 99].map((n): [string, TokenGate] => [`onboarding at step ${n}`, { ...student, onboarding_complete: false, onboarding_step: n }]),
  ["a recruiter", { ...student, role: "recruiter" }],
  ["a recruiter who hasn't accepted the agreement", { ...student, role: "recruiter", agreement_accepted: false }],
  ["a university official, portal closed", { ...student, role: "university_admin" }],
  ["a university official, portal open", { ...student, role: "university_admin", portals: { recruiter: false, university: true } }],
  ["a faculty account", { ...student, role: "faculty" }],
  ["no role", { ...student, role: null }],
];

export function renderVectors(): string {
  const vectors = states.flatMap(([name, gate]) =>
    (gate ? [false, true] : [false]).flatMap((factor) =>
      (["aal1", "aal2"] as const).map((aal) => {
        const claims = { aal, gate: gate && { ...gate, has_factor: factor } };
        return { name: `${name}, ${aal}${factor ? ", with a second factor" : ""}`, claims, stage: appStage(claims) };
      }),
    ),
  );
  return `${JSON.stringify(vectors, null, 2)}\n`;
}

if (process.argv[1] && fileURLToPath(import.meta.url) === process.argv[1]) writeFileSync(VECTORS_FILE, renderVectors());
