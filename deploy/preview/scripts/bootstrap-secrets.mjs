#!/usr/bin/env node
// Makes the preview's own keys and writes each one straight into the preview Key Vault
// (docs/azure/preview-envs.md). Values are generated here and piped to `az`; nothing is printed or written to
// disk. A secret that already exists is left alone (run with --rotate <name> to replace one).
//   node deploy/preview/scripts/bootstrap-secrets.mjs <preview vault name>
// Never point it at production's vault: it refuses any name that does not start with skilprev-kv-.
import { generateKeyPairSync, randomBytes } from "node:crypto";
import { spawnSync } from "node:child_process";

const [vault, flag, rotateName] = process.argv.slice(2);
if (!vault || !/^skilprev-kv-[a-z0-9]+$/.test(vault)) {
  console.error("usage: bootstrap-secrets.mjs <skilprev-kv-...> [--rotate <name>]");
  process.exit(2);
}
const rotate = flag === "--rotate" ? rotateName : undefined;

const day = new Date().toISOString().slice(0, 10).replace(/-/g, "");
const kid = `prev-${day}-${randomBytes(4).toString("hex")}`;
const b64 = (n) => randomBytes(n).toString("base64url");

function identityKey() {
  const { privateKey } = generateKeyPairSync("ed25519");
  return JSON.stringify({ ...privateKey.export({ format: "jwk" }), kid, alg: "EdDSA", use: "sig" });
}
// credentials refuses any other id shape (services/credentials/src/signing/keys.ts, cv-YYYYMMDD-xxxxxxxx).
function credentialsKey() {
  const { privateKey } = generateKeyPairSync("ed25519");
  return JSON.stringify({ key_id: `cv-${day}-${randomBytes(4).toString("hex")}`, private_key: privateKey.export({ format: "der", type: "pkcs8" }).toString("base64") });
}

// What the preview core reads at startup (the services refuse to start without the first eight), as the
// local stack makes them (tools/e2e-stack/src/up.ts). Not made here: postgres-admin-password (typed at the
// foundation deploy), ghcr-read-token, cloudflare-dns-token and origin-certificate (from GitHub and Cloudflare).
const secrets = {
  "service-token-key": () => b64(32),
  "log-hash-key": () => randomBytes(16).toString("hex"),
  "identity-totp-key": () => b64(32),
  "identity-refresh-pepper": () => b64(32),
  "credentials-signing-key": credentialsKey,
  "credentials-export-secret": () => b64(32),
  "community-ticket-key": () => b64(32),
  "work-github-token-key": () => b64(32),
  "market-webhook-key": () => b64(32),
  "market-checkin-key": () => b64(32),
  "billing-simulated-secret": () => b64(32),
};

function exists(name) {
  return spawnSync("az", ["keyvault", "secret", "show", "--vault-name", vault, "-n", name, "--query", "id", "-o", "tsv"], { encoding: "utf8" }).status === 0;
}
function put(name, value) {
  // Through `cat |`: Node gives a child's stdin as a socket, which Linux refuses to open as /dev/stdin.
  const r = spawnSync("sh", ["-c", 'cat | az keyvault secret set --vault-name "$1" -n "$2" --file /dev/stdin -o none', "sh", vault, name], { input: value, encoding: "utf8" });
  if (r.status !== 0) throw new Error(`could not set ${name}: ${r.stderr.trim()}`);
}

const identityExists = spawnSync("az", ["keyvault", "secret", "list", "--vault-name", vault, "--query", "[?starts_with(name, 'identity-signing-key-')].name", "-o", "tsv"], { encoding: "utf8" }).stdout.trim();
if (!identityExists || rotate === "identity-signing-key") {
  put(`identity-signing-key-${kid}`, identityKey());
  console.log(`made identity-signing-key-${kid}: set the repository variable PREVIEW_IDENTITY_SIGNING_KIDS=${kid}`);
} else {
  console.log(`kept ${identityExists.split("\n").join(", ")}`);
}
for (const [name, make] of Object.entries(secrets)) {
  if (exists(name) && rotate !== name) {
    console.log(`kept ${name}`);
    continue;
  }
  put(name, make());
  console.log(`made ${name}`);
}
