// The E2E stack (W13): what Playwright runs the web app against, instead of the local Supabase stack.
//
//   pnpm --filter @skilient/e2e-stack serve      start, write .e2e-stack.json, run until SIGINT/SIGTERM
//
// One Postgres 17 container (every service in its own schema and login role, as in Azure) and one Mailpit
// container (identity's emails), then three hosts in this process, each on its own ports, calling each other
// over HTTP/2 exactly as the containers do (packages/host/scripts/two-containers.ts): core-a (identity, people,
// content, notify, trust, media), core-b (messaging, work, ranking, community, credentials, market, billing) and
// realtime. Every key and password is made fresh for the run and dies with it. Never points at production.
import { execFileSync } from "node:child_process";
import { generateKeyPairSync, randomBytes } from "node:crypto";
import { appendFileSync, rmSync } from "node:fs";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";
import { exportJWK, generateKeyPair } from "jose";
import postgres from "postgres";
import { createHost, type Host } from "@skilient/host";
import { testing as mediaTesting } from "@skilient/media";
import { createLogger, createRevocationCache, createSecrets, createUserTokenVerifier, serviceKeysFrom } from "@skilient/platform";
import { migrate, PLATFORM_MIGRATIONS, readMigrations } from "@skilient/platform/db";
import { startFileServer } from "./files";
import { seed } from "./seed";
import { STATE_PATH, writeState, type StackState } from "./state";

const root = join(dirname(fileURLToPath(import.meta.url)), "..", "..", "..");
const env = process.env;
const port = (name: string, fallback: number) => Number(env[name] ?? fallback);
const PORTS = {
  pg: port("E2E_PG_PORT", 55432),
  mailpit: port("E2E_MAILPIT_PORT", 58025),
  files: port("E2E_FILES_PORT", 58100),
  coreA: port("E2E_CORE_A_PORT", 18080),
  coreB: port("E2E_CORE_B_PORT", 18090),
  realtime: port("E2E_REALTIME_PORT", 18110),
  web: port("PORT", 3100),
};
const GROUPS = {
  "core-a": ["identity", "people", "content", "notify", "trust", "media"],
  "core-b": ["messaging", "work", "ranking", "community", "credentials", "market", "billing"],
  realtime: ["realtime"],
} as const;
const SERVICES = [...GROUPS["core-a"], ...GROUPS["core-b"]];
const id = randomBytes(3).toString("hex");
const names = { pg: `skl-e2e-pg-${id}`, mailpit: `skl-e2e-mail-${id}` };
const LOG = env["E2E_STACK_LOG"] ?? join(root, ".e2e-stack.log");

const docker = (...args: string[]) => execFileSync("docker", args, { encoding: "utf8" }).trim();
const sleep = (ms: number) => new Promise((r) => setTimeout(r, ms));

async function waitFor(what: string, check: () => Promise<boolean>, tries = 120): Promise<void> {
  for (let i = 0; i < tries; i++) {
    try {
      if (await check()) return;
    } catch {
      // not yet
    }
    await sleep(500);
  }
  throw new Error(`${what} never became ready`);
}

/** Ed25519 private JWK for identity's access tokens. */
async function identityKey(kid: string): Promise<string> {
  const { privateKey } = await generateKeyPair("EdDSA", { crv: "Ed25519", extractable: true });
  return JSON.stringify({ ...(await exportJWK(privateKey)), kid, alg: "EdDSA", use: "sig" });
}

/** credentials-signing-key: {key_id, private_key (PKCS#8 base64)}. */
function credentialsKey(): string {
  const { privateKey } = generateKeyPairSync("ed25519");
  const day = new Date().toISOString().slice(0, 10).replace(/-/g, "");
  return JSON.stringify({ key_id: `cv-${day}-${randomBytes(4).toString("hex")}`, private_key: privateKey.export({ format: "der", type: "pkcs8" }).toString("base64") });
}

async function main() {
  rmSync(LOG, { force: true });
  const pgPassword = randomBytes(18).toString("base64url");
  docker("run", "-d", "--rm", "--name", names.pg, "-p", `127.0.0.1:${PORTS.pg}:5432`, "-e", `POSTGRES_PASSWORD=${pgPassword}`, "-e", "POSTGRES_DB=skilient",
    "postgres:17-alpine", "-c", "max_connections=300", "-c", "fsync=off", "-c", "synchronous_commit=off", "-c", "full_page_writes=off");
  docker("run", "-d", "--rm", "--name", names.mailpit, "-p", `127.0.0.1:${PORTS.mailpit}:8025`, "axllent/mailpit:v1.27");
  const adminDbUrl = `postgres://postgres:${pgPassword}@127.0.0.1:${PORTS.pg}/skilient`;
  const admin = postgres(adminDbUrl, { max: 4, onnotice: () => {} });
  const hosts: Host[] = [];
  let stopping = false;
  const stop = async (code: number) => {
    if (stopping) return;
    stopping = true;
    for (const h of hosts.reverse()) await h.close().catch(() => {});
    await admin.end({ timeout: 2 }).catch(() => {});
    for (const n of Object.values(names)) {
      try {
        docker("rm", "-f", n);
      } catch {
        // gone
      }
    }
    rmSync(STATE_PATH, { force: true });
    process.exit(code);
  };
  process.on("SIGINT", () => void stop(0));
  process.on("SIGTERM", () => void stop(0));

  try {
    await waitFor("postgres", async () => (await admin`select 1 as ok`)[0]?.["ok"] === 1);
    await waitFor("mailpit", async () => (await fetch(`http://127.0.0.1:${PORTS.mailpit}/api/v1/info`)).ok);

    // Schemas and roles, as packages/testing/src/postgres.ts and deploy's migrate job make them.
    await admin`revoke all on schema public from public`;
    await migrate(admin, "platform", readMigrations(PLATFORM_MIGRATIONS));
    for (const service of SERVICES) {
      const role = `svc_${service}`;
      const password = randomBytes(18).toString("base64url");
      await admin.unsafe(`create role ${role} login password '${password}' noinherit`);
      await admin.unsafe(`create schema ${service}`);
      await admin.unsafe(`grant usage on schema ${service} to ${role}`);
      await admin.unsafe(`grant svc to ${role} with inherit true`);
      await migrate(admin, service, readMigrations(join(root, "services", service, "migrations")));
      env[`DB_URL_${service.toUpperCase()}`] = `postgres://${role}:${password}@127.0.0.1:${PORTS.pg}/skilient`;
    }
    // realtime owns no data: its role only LISTENs.
    const rtPassword = randomBytes(18).toString("base64url");
    await admin.unsafe(`create role svc_realtime login password '${rtPassword}' noinherit`);
    await admin.unsafe(`grant svc to svc_realtime with inherit true`);
    env["DB_URL_REALTIME"] = `postgres://svc_realtime:${rtPassword}@127.0.0.1:${PORTS.pg}/skilient`;

    // Secrets (SECRET_<NAME>, as platform's createSecrets reads them locally) and variables.
    const serviceTokenKey = randomBytes(32).toString("base64url");
    const b64 = (n: number) => randomBytes(n).toString("base64url");
    Object.assign(env, {
      SKILIENT_ENV: "e2e",
      SECRET_SERVICE_TOKEN_KEY: serviceTokenKey,
      SECRET_LOG_HASH_KEY: randomBytes(16).toString("hex"),
      IDENTITY_SIGNING_KIDS: "e2e",
      SECRET_IDENTITY_SIGNING_KEY_E2E: await identityKey("e2e"),
      SECRET_IDENTITY_REFRESH_PEPPER: b64(32),
      SECRET_IDENTITY_TOTP_KEY: b64(32),
      IDENTITY_MAILER: "mailpit",
      MAILPIT_URL: `http://127.0.0.1:${PORTS.mailpit}`,
      IDENTITY_APP_URL: `http://127.0.0.1:${PORTS.web}`,
      APP_URL: `http://127.0.0.1:${PORTS.web}`,
      SECRET_CREDENTIALS_SIGNING_KEY: credentialsKey(),
      SECRET_CREDENTIALS_EXPORT_SECRET: b64(32),
      SECRET_COMMUNITY_TICKET_KEY: b64(32),
      SECRET_WORK_GITHUB_TOKEN_KEY: b64(32),
      SECRET_MARKET_WEBHOOK_KEY: b64(32),
      SECRET_BILLING_SIMULATED_SECRET: env["SIMULATED_GATEWAY_SECRET"] ?? b64(32),
      BILLING_ALLOW_SIMULATED: "1",
      // The feed pool is held 60 s per audience in production; specs read their own new posts at once.
      CONTENT_FEED_POOL_MS: "0",
      USER_TOKEN_JWKS_URL: `http://127.0.0.1:${PORTS.coreA + 1}/.well-known/jwks.json`,
      CORE_A_URL: `http://127.0.0.1:${PORTS.coreA}`,
      CORE_B_URL: `http://127.0.0.1:${PORTS.coreB}`,
      REALTIME_URL: `http://127.0.0.1:${PORTS.realtime}`,
    });

    const files = await startFileServer(PORTS.files);
    mediaTesting.store = files.store;
    env["IDENTITY_HIBP_URL"] = `${files.url}/_hibp/range/`;

    await seed(admin, root);

    const level = (["debug", "info", "warn", "error"] as const).find((l) => l === env["E2E_LOG_LEVEL"]) ?? "info";
    const logger = createLogger({ level, write: (line) => appendFileSync(LOG, line + "\n") });
    const secrets = createSecrets({ env });
    const keys = serviceKeysFrom(serviceTokenKey);
    const revSql = postgres(env["DB_URL_PEOPLE"]!, { max: 2, onnotice: () => {} });
    const revocations = createRevocationCache({ sql: revSql, pollMs: 500, logger });
    await revocations.start();
    const users = createUserTokenVerifier(new URL(env["USER_TOKEN_JWKS_URL"]!), { revocations });
    const database = (service: string) => postgres(env[`DB_URL_${service.toUpperCase()}`]!, { max: 5, onnotice: () => {} });
    const resolveUrl = (name: string) => {
      const group = (Object.entries(GROUPS) as [keyof typeof GROUPS, readonly string[]][]).find(([, s]) => s.includes(name))?.[0];
      return group === "core-a" ? env["CORE_A_URL"] : group === "core-b" ? env["CORE_B_URL"] : group === "realtime" ? env["REALTIME_URL"] : undefined;
    };
    const listen = { "core-a": PORTS.coreA, "core-b": PORTS.coreB, realtime: PORTS.realtime } as const;
    for (const group of ["core-a", "core-b", "realtime"] as const) {
      const host = await createHost({
        services: GROUPS[group],
        instance: `e2e-${group}`,
        keys,
        users,
        logHashKey: env["SECRET_LOG_HASH_KEY"]!,
        logger: logger.child({ host: group }),
        secrets,
        resolveUrl,
        database,
      });
      await host.listen(listen[group], { http1Port: listen[group] + 1, hostname: "127.0.0.1" });
      hosts.push(host);
    }
    await waitFor("identity's keys", async () => (await fetch(env["USER_TOKEN_JWKS_URL"]!)).ok);

    const state: StackState = {
      pid: process.pid,
      adminDbUrl,
      mailpitUrl: `http://127.0.0.1:${PORTS.mailpit}`,
      coreAUrl: env["CORE_A_URL"]!,
      coreBUrl: env["CORE_B_URL"]!,
      realtimeHttpUrl: `http://127.0.0.1:${PORTS.realtime + 1}`,
      jwksUrl: env["USER_TOKEN_JWKS_URL"]!,
      serviceTokenKey,
      mediaUrl: files.url,
      serviceDbUrls: Object.fromEntries([...SERVICES, "realtime"].map((n) => [n, env[`DB_URL_${n.toUpperCase()}`]!])),
      webEnv: {
        CORE_A_URL: env["CORE_A_URL"]!,
        CORE_B_URL: env["CORE_B_URL"]!,
        USER_TOKEN_JWKS_URL: env["USER_TOKEN_JWKS_URL"]!,
        SERVICE_TOKEN_KEY: serviceTokenKey,
        NEXT_PUBLIC_REALTIME_URL: `http://127.0.0.1:${PORTS.realtime + 1}`,
        NEXT_PUBLIC_MEDIA_URL: files.url,
        // Web stamps exported PDFs with the MAC credentials checks (Key Vault `credentials-export-secret`).
        CV_EXPORT_SECRET: env["SECRET_CREDENTIALS_EXPORT_SECRET"]!,
        // The GitHub App's public half (links only); its secrets are work's, and the specs stub github.com.
        GITHUB_APP_SLUG: "skilient-e2e",
        GITHUB_APP_CLIENT_ID: "Iv1.e2e",
      },
    };
    writeState(state);
    console.log(`e2e stack ready: ${STATE_PATH} (logs ${LOG})`);
  } catch (error) {
    console.error(error);
    await stop(1);
  }
}

// Old runs' leftovers (a killed stack) would hold the ports.
for (const line of docker("ps", "-a", "--format", "{{.Names}}").split("\n")) if (/^skl-e2e-(pg|mail)-/.test(line)) docker("rm", "-f", line);
await main();
