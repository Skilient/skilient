// Refuses a preview build that names production (docs/mobile/plan.md §1), in its settings and inside the built APK.
//   node tool/ci/guard.mjs --pull-request 12 --settings <file> [--apk <file>]
// Production's addresses are read from production.yml, so a changed one is still refused. An address is a host with a
// scheme: AppEnv.checkHost holds the bare names "skilient.com" and "realtime.skilient.com" to refuse them.
import { execFileSync } from "node:child_process";
import { mkdtempSync, readdirSync, readFileSync, rmSync } from "node:fs";
import { tmpdir } from "node:os";
import { join, relative } from "node:path";
import { parseArgs } from "node:util";

const PRODUCTION = join(import.meta.dirname, "../../../../.github/workflows/production.yml");
// Also as they look inside JSON (https:\/\/) and inside another address (https%3A%2F%2F).
const SCHEME = String.raw`(?:https?|wss?)(?::|%3a)(?:\\?\/|%2f){2}`;
const END = String.raw`(?![a-z0-9-]|\.[a-z0-9])`;

export function productionHosts(workflow = readFileSync(PRODUCTION, "utf8")) {
  const host = (name) => {
    const url = workflow.match(new RegExp(String.raw`^\s+${name}:\s*(https://\S+)\s*$`, "m"))?.[1];
    if (!url) throw new Error(`production.yml has no ${name}: this check no longer knows what production is. Fix tool/ci/guard.mjs.`);
    return new URL(url).hostname;
  };
  const web = host("APP_URL");
  return { web: [web, `www.${web}`, host("REALTIME_URL")], media: host("MEDIA_URL") };
}

/** What [bytes] says as Latin-1 and UTF-8, and as UTF-16 from an even or an odd byte (Android's manifest, Dart's strings). */
const readings = (bytes) => [bytes.toString("latin1"), bytes.toString("utf16le"), bytes.subarray(1).toString("utf16le")];
const escape = (text) => text.replace(/[.\\]/g, String.raw`\$&`);

/** The addresses in [bytes] that pull request [pr]'s build may not hold. */
export function forbidden(bytes, pr, hosts) {
  const allowed = new Set([`pr-${pr}.skilient.com`, `pr-${pr}-rt.skilient.com`]);
  const production = new RegExp(`${SCHEME}(?:${hosts.web.map(escape).join("|")})${END}`, "gi");
  const ours = new RegExp(`${SCHEME}((?:[a-z0-9-]+\\.)*skilient\\.com)${END}`, "gi");
  const found = new Set();
  for (const text of readings(bytes)) {
    for (const [match] of text.matchAll(production)) found.add(match);
    for (const [match, host] of text.matchAll(ours)) if (!allowed.has(host.toLowerCase())) found.add(match);
    // Nothing of ours has a reason to hold the media host in any form.
    if (text.toLowerCase().includes(hosts.media)) found.add(hosts.media);
  }
  return [...found];
}

export function checkSettings(json, pr, hosts) {
  const url = JSON.parse(json).SK_WEB_URL;
  const problems = forbidden(Buffer.from(json), pr, hosts).map((address) => `the settings name ${address}`);
  if (url !== `https://pr-${pr}.skilient.com`) problems.push(`SK_WEB_URL is ${url}, not https://pr-${pr}.skilient.com`);
  return problems;
}

/** Checks an unpacked APK. It must also hold the preview's own address where the check looks, or the check is blind. */
export function checkApk(dir, pr, hosts) {
  const problems = [];
  const files = readdirSync(dir, { recursive: true, withFileTypes: true }).filter((f) => f.isFile()).map((f) => join(f.parentPath, f.name));
  const compiled = files.filter((f) => f.endsWith("/libapp.so"));
  if (!compiled.length) problems.push("the APK has no libapp.so: this is not a release build");
  for (const file of files) {
    const bytes = readFileSync(file);
    for (const address of forbidden(bytes, pr, hosts)) problems.push(`${relative(dir, file)} names ${address}`);
    if (compiled.includes(file) && !bytes.includes(`https://pr-${pr}.skilient.com`)) problems.push(`${relative(dir, file)} does not hold https://pr-${pr}.skilient.com, so this check can't read its strings`);
  }
  // The manifest's App Links host has no scheme.
  const manifest = readings(readFileSync(join(dir, "AndroidManifest.xml"))).flatMap((text) => text.match(new RegExp(`(?:[a-z0-9-]+\\.)*skilient\\.com${END}`, "gi")) ?? []);
  const others = [...new Set(manifest)].filter((host) => host !== `pr-${pr}.skilient.com`);
  if (others.length || !manifest.length) problems.push(`the manifest's App Links host is ${others.join(", ") || "missing"}, not pr-${pr}.skilient.com`);
  return problems;
}

if (import.meta.main ?? process.argv[1] === import.meta.filename) {
  const { values } = parseArgs({ options: { "pull-request": { type: "string" }, settings: { type: "string" }, apk: { type: "string" } } });
  const pr = values["pull-request"];
  if (!/^[1-9]\d*$/.test(pr ?? "") || !values.settings) {
    console.error("Usage: guard.mjs --pull-request <number> --settings <file> [--apk <file>]");
    process.exit(2);
  }
  const hosts = productionHosts();
  const problems = checkSettings(readFileSync(values.settings, "utf8"), pr, hosts);
  if (values.apk) {
    const dir = mkdtempSync(join(tmpdir(), "apk-"));
    try {
      execFileSync("unzip", ["-q", "-o", values.apk, "-d", dir]);
      problems.push(...checkApk(dir, pr, hosts));
    } finally {
      rmSync(dir, { recursive: true, force: true });
    }
  }
  for (const problem of problems) console.error(`::error::This preview build is refused: ${problem}.`);
  if (problems.length) process.exit(1);
  console.log(`The ${values.apk ? "settings and the APK name" : "settings name"} only pull request ${pr}'s preview.`);
}
