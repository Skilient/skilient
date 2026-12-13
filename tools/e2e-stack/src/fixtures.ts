import { createHash, createHmac, randomBytes } from "node:crypto";
import type { DescService } from "@bufbuild/protobuf";
import type { CallOptions, Client } from "@connectrpc/connect";
import { IdentityService, AccountRole } from "@skilient/contracts/identity/v1/identity_pb";
import { MarketService } from "@skilient/contracts/market/v1/market_pb";
import { PeopleService } from "@skilient/contracts/people/v1/people_pb";
import { createClientFactory, startCall, type ClientFactory } from "@skilient/platform/client";
import { serviceKeysFrom } from "@skilient/platform/service-token";
import postgres from "postgres";
import { readState, stackRoot, type StackState } from "./state";

/**
 * Test fixtures for the E2E specs (W13), against the running stack (src/up.ts): accounts are made through
 * identity and people (sign-up, the emailed code, the onboarding steps), never Supabase. `sql` is the admin
 * connection, for what a spec arranges that no method offers (a test helper, as the services' own test worlds
 * write their rows); prefer a service call wherever one exists.
 */
let state: StackState | null = null;
/**
 * Points the fixtures at a stack other than `.e2e-stack.json`'s, with each owner's connection from `owners`
 * (the preview seed: tools/e2e-stack/src/preview-seed.ts, where connections are Entra sign-ins, not URLs).
 */
export function useStack(s: StackState, owners?: (service: string) => postgres.Sql): void {
  state = s;
  ownerFactory = owners ?? null;
}
let ownerFactory: ((service: string) => postgres.Sql) | null = null;

export function stack(): StackState {
  state ??= readState();
  if (!state) throw new Error("No E2E stack: run `pnpm --filter @skilient/e2e-stack serve` first");
  return state;
}

export const hasStack = (): boolean => readState() != null;

let admin: postgres.Sql | null = null;
/** The admin connection to the stack's database (test helpers only). */
export function sql(): postgres.Sql {
  admin ??= postgres(stack().adminDbUrl, { max: 3, onnotice: () => {} });
  return admin;
}

let factory: ClientFactory | null = null;
const serviceNameOf = (typeName: string) => typeName.split(".")[1]!.replace(/_/g, "-");
const CORE_A = new Set(["identity", "people", "content", "notify", "trust", "media"]);

/** A client for one service, calling as web with `token` as the user (or none). */
export function client<S extends DescService>(service: S, token?: string | null): Client<S> {
  const s = stack();
  factory ??= createClientFactory({
    caller: "web",
    keys: serviceKeysFrom(s.serviceTokenKey),
    serviceName: serviceNameOf,
    resolveUrl: (name) => (CORE_A.has(name) ? s.coreAUrl : name === "realtime" ? s.realtimeHttpUrl : s.coreBUrl),
  });
  const c = factory.client(service) as unknown as Record<string, (req: unknown, o?: CallOptions) => Promise<unknown>>;
  return new Proxy(c, {
    get: (t, k: string) => (typeof t[k] === "function" ? (req: unknown, o: CallOptions = {}) => t[k]!(req, startCall({ userToken: token ?? null }, { timeoutMs: 15_000, ...o })) : t[k]),
  }) as unknown as Client<S>;
}

// --- Email (Mailpit) -------------------------------------------------------------------------------------

interface MailpitMessage {
  ID: string;
  Subject: string;
  Created: string;
}

/** Newest email to `address` (after `since`), polling Mailpit for up to 20 s. */
export async function latestEmail(address: string, since = 0): Promise<{ subject: string; html: string; text: string }> {
  const base = stack().mailpitUrl;
  const deadline = Date.now() + 20_000;
  while (Date.now() < deadline) {
    const res = await fetch(`${base}/api/v1/search?query=${encodeURIComponent(`to:"${address}"`)}`);
    if (res.ok) {
      const { messages } = (await res.json()) as { messages: MailpitMessage[] };
      const fresh = messages.filter((m) => new Date(m.Created).getTime() >= since - 1000);
      if (fresh.length) {
        const newest = fresh.sort((a, b) => b.Created.localeCompare(a.Created))[0]!;
        const detail = (await (await fetch(`${base}/api/v1/message/${newest.ID}`)).json()) as { Subject: string; HTML: string; Text: string };
        return { subject: detail.Subject, html: detail.HTML ?? "", text: detail.Text ?? "" };
      }
    }
    await new Promise((r) => setTimeout(r, 400));
  }
  throw new Error(`No email for ${address}`);
}

export function codeFrom(text: string): string {
  const code = /(\d{6})/.exec(text)?.[1];
  if (!code) throw new Error(`No code in "${text}"`);
  return code;
}

// --- Accounts ---------------------------------------------------------------------------------------------

export const PASSWORD = "Skilient-e2e-Passw0rd!";
/** The fixtures' own device (sha256 of "e2e-fixture"), so their sign-ins never look like a new device to a spec. */
const FIXTURE_DEVICE = createHash("sha256").update("e2e-fixture").digest("hex");

export function uniqueEmail(domain: string, tag = "e2e"): string {
  return `${tag}-${Date.now().toString(36)}-${randomBytes(3).toString("hex")}@${domain}`;
}

export interface TestAccount {
  id: string;
  email: string;
  password: string;
  fullName: string;
  username: string;
  /** A fresh access token (10 minutes) for arranging state through service calls. */
  token: string;
}

export async function currentAgreementVersion(): Promise<number> {
  const reply = await client(IdentityService).currentAgreementVersion({});
  return reply.version;
}

/** Waits until identity's gate copy agrees (events from people arrive within a moment), then mints a fresh token. */
async function settle(
  accountToken: string,
  email: string,
  password: string,
  until: (gate: Awaited<ReturnType<ReturnType<typeof client<typeof IdentityService>>["getGateState"]>>) => boolean,
): Promise<string> {
  const idClient = client(IdentityService, accountToken);
  for (let i = 0; i < 60; i++) {
    const gate = await idClient.getGateState({});
    if (until(gate)) {
      const s = await client(IdentityService).signInPassword({ email, password, deviceHash: FIXTURE_DEVICE, ipHash: "", userAgent: "e2e" });
      return s.session!.accessToken;
    }
    await new Promise((r) => setTimeout(r, 200));
  }
  throw new Error(`identity's gate copy never caught up for ${email}`);
}

/** A confirmed account with a password: sign-up, then the emailed code. */
export async function createAccount(opts: { email?: string; domain?: string; fullName: string; role?: AccountRole; agreement?: boolean }): Promise<{ id: string; email: string; token: string }> {
  const email = opts.email ?? uniqueEmail(opts.domain ?? "nutech.edu.pk");
  const since = Date.now();
  const version = opts.agreement === false ? 0 : await currentAgreementVersion();
  const up = await client(IdentityService).signUp({ email, password: PASSWORD, role: opts.role ?? AccountRole.STUDENT, fullName: opts.fullName, agreementVersion: version });
  const mail = await latestEmail(email, since);
  const verified = await client(IdentityService).verifyEmail({ email, code: codeFrom(mail.subject) });
  return { id: up.userId, email, token: verified.session!.accessToken };
}

/** A confirmed student, optionally onboarded and with the agreement accepted (the old createStudent). */
export async function createStudent(opts: {
  domain: "nutech.edu.pk" | "nu.edu.pk" | string;
  /** A fixed address and username (the preview seed's demo accounts); random by default. */
  email?: string;
  username?: string;
  fullName: string;
  onboarded?: boolean;
  agreement?: boolean;
  /** Leave the guided tour to start by itself (skipped by default so it doesn't cover other tests). */
  tour?: boolean;
  department?: string;
  graduationYear?: number;
}): Promise<TestAccount> {
  const account = await createAccount({ email: opts.email, domain: opts.domain, fullName: opts.fullName, agreement: opts.agreement ?? true });
  const username = opts.username ?? `e2e_${randomBytes(5).toString("hex")}`;
  // People makes the profile from identity's user.created; wait for it before the steps.
  const people = client(PeopleService, account.token);
  let ob: Awaited<ReturnType<typeof people.getOnboarding>> | null = null;
  for (let i = 0; i < 80 && !(ob?.profile?.universityId || ob?.universities.length); i++) {
    try {
      ob = await people.getOnboarding({});
    } catch {
      // the profile is not there yet
    }
    if (!(ob?.profile?.universityId || ob?.universities.length)) await new Promise((r) => setTimeout(r, 250));
  }
  if (!ob) throw new Error("people never made the profile");
  if (opts.onboarded ?? true) {
    const universityId = ob.profile?.universityId || ob.universities[0]?.id || "";
    await people.saveUniversityStep({ universityId, department: opts.department ?? "Computer Science", graduationYear: opts.graduationYear ?? 2027, programme: "", campus: "" });
    await people.saveProfileStep({ username, bio: "" });
    await people.saveGithubStep({ choice: "later" });
    await people.saveSkillsStep({});
    await people.saveLookingForStep({ lookingFor: [], recruiterVisible: false });
    const done = await people.completeOnboarding({});
    if (!done.completed) throw new Error("onboarding did not complete");
    if (!opts.tour) await people.saveTour({ tour: "student", step: 0, outcome: "skipped" });
  }
  const token = await settle(account.token, account.email, PASSWORD, (g) => (opts.onboarded ?? true ? g.onboardingComplete : g.hasProfile));
  if (opts.onboarded ?? true) await waitForMemberCopies(account.id);
  return { id: account.id, email: account.email, password: PASSWORD, fullName: opts.fullName, username: opts.onboarded ?? true ? username : "", token };
}

/**
 * Waits for every downstream service's event-fed member copy (`work`, `content`, `community`, `ranking`,
 * `messaging`) to reflect onboarding completion so specs can immediately arrange ventures, posts, events,
 * scores and DMs without hitting `finish_onboarding` races on busy CI runners.
 */
async function waitForMemberCopies(userId: string): Promise<void> {
  const checks: [string, () => Promise<boolean>][] = [
    ["work", async () => (await serviceSql("work")<{ ok: boolean }[]>`select (onboarding_complete and university_id is not null) as ok from work.members where user_id = ${userId}`)[0]?.ok === true],
    ["content", async () => (await serviceSql("content")<{ ok: boolean }[]>`select onboarding_complete as ok from content.members where user_id = ${userId}`)[0]?.ok === true],
    ["community", async () => (await serviceSql("community")<{ ok: boolean }[]>`select onboarding_complete as ok from community.members where user_id = ${userId}`)[0]?.ok === true],
    ["ranking", async () => (await serviceSql("ranking")<{ ok: boolean }[]>`select onboarding_complete as ok from ranking.members where user_id = ${userId}`)[0]?.ok === true],
    ["messaging", async () => (await serviceSql("messaging")<{ ok: boolean }[]>`select (university_id is not null) as ok from messaging.profiles where user_id = ${userId}`)[0]?.ok === true],
  ];
  for (let i = 0; i < 120; i++) {
    const ready = await Promise.all(checks.map(([, fn]) => fn()));
    if (ready.every(Boolean)) return;
    await new Promise((r) => setTimeout(r, 150));
  }
  const missing = (await Promise.all(checks.map(async ([name, fn]) => ((await fn()) ? null : name)))).filter(Boolean);
  throw new Error(`member copies never caught up for ${userId}: ${missing.join(", ")}`);
}

/** A fresh access token for an account (signs in through identity). */
export async function tokenFor(email: string, password = PASSWORD): Promise<string> {
  const s = await client(IdentityService).signInPassword({ email, password, deviceHash: FIXTURE_DEVICE, ipHash: "", userAgent: "e2e" });
  return s.session!.accessToken;
}

// --- Owners' connections and flags -------------------------------------------------------------------------

const owners = new Map<string, postgres.Sql>();
/** A service's own connection (test helpers that must write as the owner, so consumers accept its events). */
export function serviceSql(service: string): postgres.Sql {
  let c = owners.get(service);
  if (!c && ownerFactory) {
    c = ownerFactory(service);
    owners.set(service, c);
  }
  if (!c) {
    const url = stack().serviceDbUrls[service];
    if (!url) throw new Error(`no connection for ${service}`);
    c = postgres(url, { max: 2, onnotice: () => {} });
    owners.set(service, c);
  }
  return c;
}

/**
 * Switches the recruiter and university portals (the `portals.enabled` flag) through trust's own config write
 * (src/portals.ts, run with tsx: trust's code is ESM and Playwright loads fixtures as CommonJS), then waits until
 * market's PortalsState agrees.
 */
export async function setPortals(open: boolean): Promise<void> {
  const { execFileSync } = await import("node:child_process");
  const { join } = await import("node:path");
  const dir = join(stackRoot(), "tools", "e2e-stack");
  execFileSync("npx", ["tsx", "src/portals.ts", open ? "on" : "off"], { cwd: dir, stdio: "inherit" });
  for (let i = 0; i < 80; i++) {
    const p = await client(MarketService).portalsState({});
    const [beta] = await serviceSql("billing")<{ on: boolean | null }[]>`select (value ->> 'free_pro')::boolean as on from billing.config where key = 'billing.beta'`;
    if (p.recruiter === open && p.university === open && (beta?.on ?? !open) === !open) return;
    await new Promise((r) => setTimeout(r, 250));
  }
  throw new Error("market never saw the portals flag change");
}

/** Gives an account staff roles (identity's own table, as identity's test world does); sign in again to use them. */
export async function grantStaff(userId: string, roles: readonly string[]): Promise<void> {
  const identity = serviceSql("identity");
  for (const role of roles) await identity`insert into identity.staff_roles (user_id, role) values (${userId}, ${role}) on conflict do nothing`;
}

// --- Two-factor and owners' arrangements -------------------------------------------------------------------

function base32Decode(input: string): Buffer {
  const alphabet = "ABCDEFGHIJKLMNOPQRSTUVWXYZ234567";
  let bits = "";
  for (const c of input.replace(/=+$/, "").toUpperCase()) {
    const v = alphabet.indexOf(c);
    if (v >= 0) bits += v.toString(2).padStart(5, "0");
  }
  const bytes: number[] = [];
  for (let i = 0; i + 8 <= bits.length; i += 8) bytes.push(parseInt(bits.slice(i, i + 8), 2));
  return Buffer.from(bytes);
}

/** RFC 6238 TOTP (SHA-1, 6 digits, 30 s) for an authenticator secret. */
export function totpCode(secret: string, now = Date.now()): string {
  const counter = Buffer.alloc(8);
  counter.writeBigUInt64BE(BigInt(Math.floor(now / 1000 / 30)));
  const h = createHmac("sha1", base32Decode(secret)).update(counter).digest();
  const o = h[h.length - 1]! & 0xf;
  return ((h.readUInt32BE(o) & 0x7fffffff) % 1_000_000).toString().padStart(6, "0");
}

/**
 * Turns two-factor on for an account through identity (EnrollTotp, VerifyTotp) and returns the authenticator's
 * secret and an aal2 access token. Sign in the browser afterwards with the secret (`/signin/mfa`). Identity
 * refuses a code from a step it already accepted, so a later code uses the next step (`totpCode(secret, Date.now() + 30_000)`).
 */
export async function enrolTwoFactor(email: string, password = PASSWORD): Promise<{ secret: string; token: string }> {
  const token = await tokenFor(email, password);
  const id = client(IdentityService, token);
  const e = await id.enrollTotp({});
  const v = await id.verifyTotp({ factorId: e.factorId, code: totpCode(e.secret) });
  return { secret: e.secret, token: v.session!.accessToken };
}

/** Runs one of src/arrange.ts's owner arrangements (a verified organisation, a university owner). */
export async function arrange<T = Record<string, unknown>>(task: "org" | "uni-owner" | "graduate-rollover", input: Record<string, string>): Promise<T> {
  const { execFileSync } = await import("node:child_process");
  const { join } = await import("node:path");
  const out = execFileSync("npx", ["tsx", "src/arrange.ts", task, JSON.stringify(input)], { cwd: join(stackRoot(), "tools", "e2e-stack"), encoding: "utf8" });
  const last = out.trim().split("\n").pop() ?? "{}";
  return JSON.parse(last) as T;
}
