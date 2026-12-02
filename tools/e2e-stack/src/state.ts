import { existsSync, readFileSync, writeFileSync } from "node:fs";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";

/**
 * What a running E2E stack (src/up.ts) tells Playwright and the web server: addresses, the throwaway keys of this
 * run, and the admin database URL for test helpers. Written to `.e2e-stack.json` at the repo root (gitignored);
 * `E2E_STACK_STATE` moves it. Local and CI only: every value is made fresh by `up` and dies with it.
 */
export interface StackState {
  pid: number;
  adminDbUrl: string;
  mailpitUrl: string;
  coreAUrl: string;
  coreBUrl: string;
  realtimeHttpUrl: string;
  /** identity's public keys (core-a's HTTP/1.1 port). */
  jwksUrl: string;
  serviceTokenKey: string;
  /** Public files and signed links (media's local store). */
  mediaUrl: string;
  /** Each service's own connection (test helpers that must write as the owner, so consumers accept its events). */
  serviceDbUrls: Record<string, string>;
  /** Env for the web server (next start). */
  webEnv: Record<string, string>;
}

const root = join(dirname(fileURLToPath(import.meta.url)), "..", "..", "..");
export const STATE_PATH = process.env["E2E_STACK_STATE"] ?? join(root, ".e2e-stack.json");

export function readState(): StackState | null {
  if (!existsSync(STATE_PATH)) return null;
  return JSON.parse(readFileSync(STATE_PATH, "utf8")) as StackState;
}

export function writeState(state: StackState): void {
  writeFileSync(STATE_PATH, JSON.stringify(state, null, 2) + "\n", { mode: 0o600 });
}
