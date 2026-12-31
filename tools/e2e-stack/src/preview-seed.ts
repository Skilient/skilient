import { Code, ConnectError } from "@connectrpc/connect";
import { ContentService } from "@skilient/contracts/content/v1/content_pb";
import { IdentityService } from "@skilient/contracts/identity/v1/identity_pb";
import { assertPreviewDatabase, boot } from "@skilient/host";
import { buildWorld } from "./demo/world";
import { client, createStudent, grantStaff, useStack } from "./fixtures";
import { seedReference } from "./seed";

/**
 * The preview seed (docs/azure/preview-envs.md): synthetic data for one preview database (`pr_<n>` or `main`).
 * Runs as a Container Apps job beside the preview's core, signed in as the core's identity (which may SET ROLE to
 * every service), and builds the world through the services' own methods, as the E2E fixtures do. It refuses
 * anything but SKILIENT_ENV=preview with a preview database name. It makes only the demo accounts that are missing,
 * so it is a no-op on a seeded database and resumes one a stopped run left half made.
 *
 * Variables: SKILIENT_ENV, DB_HOST, DB_NAME, DB_ENTRA_USER, KEY_VAULT_URL, AZURE_CLIENT_ID (as the core),
 * CORE_URL (the preview's core), MAILPIT_URL, SEED_ROOT (the image's copy of apps/web/supabase's parent), DEMO_WORLD
 * ("1": the demo world too, for screenshots; a pull request asks for it with the label demo-world).
 *
 * The demo accounts use the E2E fixtures' published password: previews hold synthetic data only and sit behind
 * Cloudflare Access, which is the gate (decision 2026-12-12).
 */

const DOMAIN = "nutech.edu.pk";
const STUDENTS = [
  { first: "ayesha", fullName: "Ayesha Khan", department: "Computer Science" },
  { first: "bilal", fullName: "Bilal Ahmed", department: "Software Engineering" },
  { first: "fatima", fullName: "Fatima Raza", department: "Electrical Engineering" },
  { first: "hamza", fullName: "Hamza Siddiqui", department: "Computer Science" },
  { first: "zainab", fullName: "Zainab Malik", department: "Data Science" },
] as const;
const ADMIN = { first: "admin", fullName: "Preview Admin", department: "Computer Science" } as const;
const POSTS = [
  "Shipped the first version of our timetable app this week. Looking for two testers from other departments.",
  "Anyone else working with Postgres row-level security? Happy to compare notes.",
  "Our robotics team is recruiting for the spring competition. Message me if you build firmware.",
];

export const demoEmail = (first: string) => `demo.${first}@${DOMAIN}`;

async function main() {
  const env = process.env;
  const name = assertPreviewDatabase(env);
  const coreUrl = env["CORE_URL"];
  const mailpitUrl = env["MAILPIT_URL"];
  if (!coreUrl || !mailpitUrl) throw new Error("preview seed: set CORE_URL and MAILPIT_URL");

  const b = await boot(env, { logTo: "stdout" });
  if (!b.database) throw new Error("preview seed: no database configured");
  const database = b.database;
  useStack(
    {
      pid: process.pid,
      adminDbUrl: "",
      mailpitUrl,
      coreAUrl: coreUrl,
      coreBUrl: coreUrl,
      realtimeHttpUrl: coreUrl,
      jwksUrl: "",
      serviceTokenKey: await b.secrets.get("service-token-key"),
      mediaUrl: "",
      serviceDbUrls: {},
      webEnv: {},
    },
    (service) => database(service),
  );

  await Promise.all([wakeCore(), wakeMailbox(mailpitUrl)]);
  const people = database("people");
  const identity = database("identity");
  try {
    // Confirmed only: a sign-up that stopped before its code is sent a fresh one and finished.
    const exists = async (email: string) =>
      (await identity<{ ok: boolean }[]>`select true as ok from identity.users where email = ${email} and email_confirmed_at is not null`).length > 0;
    const all = [ADMIN, ...STUDENTS];
    const missing = [];
    for (const s of all) if (!(await exists(demoEmail(s.first)))) missing.push(s);
    // Resumes what a stopped run left, like the accounts below; it needs the reference data they bring.
    const world = async () => {
      if (env["DEMO_WORLD"] !== "1") return;
      await buildWorld({ concurrency: 6, log: (step, detail) => b.logger.info("demo_world", { action: "preview.demo_world", outcome: step, ...detail }) });
    };
    if (missing.length === 0) {
      await world();
      b.logger.info("preview_seed", { action: "preview.seed", outcome: "noop", database: name });
      process.exit(0);
    }

    await seedReference({ people, identity }, env["SEED_ROOT"] ?? "/app/seed");
    // Identity's copy of the university domains arrives by people's event; sign-up needs it open.
    await waitFor(async () => {
      const [row] = await identity<{ ok: boolean }[]>`
        select true as ok from identity.allowed_domains where domain = ${DOMAIN} and university_live_at <= now() limit 1`;
      return row?.ok === true;
    });

    // Only the accounts a stopped run did not make; posts only by students made now.
    const made = [];
    for (const s of missing) {
      const account = await createStudent({ domain: DOMAIN, email: demoEmail(s.first), username: `demo_${s.first}`, fullName: s.fullName, department: s.department });
      if (s === ADMIN) await grantStaff(account.id, ["super_admin"]);
      else made.push(account);
    }
    for (const [i, body] of POSTS.entries()) {
      const author = made[i % Math.max(made.length, 1)];
      if (author) await client(ContentService, author.token).createPost({ type: "general", audience: "university", body, media: [], ventureId: "", societyId: "", pinDays: 0 });
    }
    b.logger.info("preview_seed", { action: "preview.seed", outcome: "ok", database: name, accounts: missing.length, posts: made.length ? POSTS.length : 0 });
    await world();
  } finally {
    await people.end({ timeout: 2 });
    await identity.end({ timeout: 2 });
  }
  process.exit(0);
}

/** The core scales to zero: call it until it answers (any answer, a refusal included, means it is up). */
async function wakeCore(timeoutMs = 240_000): Promise<void> {
  const asleep = new Set([Code.Unavailable, Code.DeadlineExceeded, Code.Internal, Code.Unknown, Code.Canceled, Code.Aborted]);
  const deadline = Date.now() + timeoutMs;
  for (;;) {
    try {
      await client(IdentityService).currentAgreementVersion({});
      return;
    } catch (error) {
      const e = ConnectError.from(error);
      if (!asleep.has(e.code)) return;
      if (Date.now() > deadline) throw new Error(`preview seed: the core never answered (${Code[e.code]}); read its logs for a startup error`);
      await new Promise((r) => setTimeout(r, 3000));
    }
  }
}

/** Mailpit scales to zero as well, and identity waits for it inside the sign-up call. */
async function wakeMailbox(url: string, timeoutMs = 240_000): Promise<void> {
  const deadline = Date.now() + timeoutMs;
  for (;;) {
    const ok = await fetch(`${url}/api/v1/info`, { signal: AbortSignal.timeout(30_000) }).then((r) => r.ok, () => false);
    if (ok) return;
    if (Date.now() > deadline) throw new Error("preview seed: the mailbox never answered");
    await new Promise((r) => setTimeout(r, 3000));
  }
}

async function waitFor(ready: () => Promise<boolean>, timeoutMs = 120_000): Promise<void> {
  const deadline = Date.now() + timeoutMs;
  while (!(await ready())) {
    if (Date.now() > deadline) throw new Error("preview seed: identity never received the university domains");
    await new Promise((r) => setTimeout(r, 1000));
  }
}

process.on("unhandledRejection", (error) => {
  process.stderr.write(JSON.stringify({ level: "error", msg: "preview_seed_failed", error: error instanceof Error ? error.message : String(error) }) + "\n");
  process.exit(1);
});
await main();
