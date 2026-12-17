import { expect, type BrowserContext, type Page } from "@playwright/test";
import { createHmac } from "node:crypto";
import { currentAgreementVersion as agreementVersion, hasStack, type TestAccount } from "@skilient/e2e-stack/fixtures";

/**
 * E2E fixtures against the W13 stack (tools/e2e-stack: every service on Postgres, Mailpit, three hosts over
 * HTTP/2), never Supabase. Accounts are made through identity and people; arrange anything else with a service
 * call (`client`) or, where no method exists, the owner's connection (`serviceSql`), as the services' own test
 * worlds do. Start the stack with `pnpm --filter @skilient/e2e-stack serve`.
 *
 * Slices (W13): each spec file names its slice in a `@slice-<a|b|c|d>` tag on its describe blocks.
 */
export {
  client,
  codeFrom,
  createAccount,
  createStudent,
  grantStaff,
  latestEmail,
  PASSWORD,
  serviceSql,
  setPortals,
  sql,
  tokenFor,
  uniqueEmail,
} from "@skilient/e2e-stack/fixtures";

export type TestStudent = Omit<TestAccount, "token"> & { token?: string };

/** The newest published agreement version (identity). The argument is the old Supabase client, ignored. */
export async function currentAgreementVersion(db?: unknown): Promise<number> {
  void db;
  return agreementVersion();
}

/** True when the stack is running (specs skip otherwise). */
export const hasBackend = hasStack();

// --- RFC 6238 TOTP for the two-factor flow -------------------------------------------

function base32Decode(input: string): Buffer {
  const alphabet = "ABCDEFGHIJKLMNOPQRSTUVWXYZ234567";
  let bits = "";
  for (const c of input.replace(/=+$/, "").toUpperCase()) {
    const v = alphabet.indexOf(c);
    if (v === -1) continue;
    bits += v.toString(2).padStart(5, "0");
  }
  const bytes = [];
  for (let i = 0; i + 8 <= bits.length; i += 8) bytes.push(parseInt(bits.slice(i, i + 8), 2));
  return Buffer.from(bytes);
}

/** The token_hash link in an email body (Supabase's links; identity's emails carry codes and plain links). */
export function linkFrom(html: string, type: string): string {
  const match = new RegExp(`href="([^"]*token_hash=[^"]*type=${type})"`).exec(html);
  if (!match) throw new Error(`No ${type} link in email`);
  return match[1].replace(/&amp;/g, "&");
}

export function totp(secret: string, now = Date.now()): string {
  const counter = Buffer.alloc(8);
  counter.writeBigUInt64BE(BigInt(Math.floor(now / 1000 / 30)));
  const hmac = createHmac("sha1", base32Decode(secret)).update(counter).digest();
  const offset = hmac[hmac.length - 1] & 0xf;
  const value = (hmac.readUInt32BE(offset) & 0x7fffffff) % 1_000_000;
  return value.toString().padStart(6, "0");
}

// --- UI helpers ------------------------------------------------------------------------

/**
 * Signs in through the form and waits until the server action has redirected away from
 * /signin (to the feed, onboarding, the agreement or the two-factor step), so a following
 * page.goto() can't cancel the sign-in mid-flight.
 */
export async function signInWithPassword(page: Page, email: string, password: string) {
  await page.goto("/signin");
  await page.getByLabel("University email").fill(email);
  await page.getByLabel("Password", { exact: true }).fill(password);
  await page.getByRole("button", { name: "Sign in", exact: true }).click();
  await page.waitForURL((url) => url.pathname !== "/signin");
}

/**
 * Picks the light or dark theme. Since PR #151 the app is dark until a person chooses (next-themes
 * `defaultTheme="dark"`), so the device setting alone no longer switches it: the stored choice does.
 * Takes effect on the next navigation or reload.
 */
export async function pickScheme(target: Page | BrowserContext, scheme: "light" | "dark") {
  if ("emulateMedia" in target) await target.emulateMedia({ colorScheme: scheme });
  await target.addInitScript((s) => localStorage.setItem("theme", s), scheme);
}

/** Opens the feed's composer (a button that opens the "Create a post" dialog since PR #151) and returns its form. */
export async function openComposer(page: Page) {
  await page.getByTestId("composer").click();
  const form = page.getByTestId("composer-form");
  await expect(form).toBeVisible();
  return form;
}

/** Collects CSP violations and page errors so a test can assert there were none. */
export function watchConsole(page: Page): string[] {
  const problems: string[] = [];
  page.on("console", (m) => {
    if (/Content Security Policy|Refused to/.test(m.text())) problems.push(m.text());
  });
  page.on("pageerror", (e) => problems.push(`pageerror: ${e.message}`));
  return problems;
}

export async function expectNoResidue(page: Page, other: TestStudent) {
  const html = await page.content();
  expect(html).not.toContain(other.fullName);
  expect(html).not.toContain(other.email);
  expect(html).not.toContain(other.username);
}
