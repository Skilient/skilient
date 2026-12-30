// The Android app's Dart contracts (docs/mobile/plan.md §7), written to apps/mobile/lib/gen (committed).
//   node scripts/dart.mjs          regenerate; skipped with a note when the Dart SDK isn't installed
//   node scripts/dart.mjs --check  fail when the committed code is out of date
// With Dart installed the check regenerates and compares. Without it (the Node-only CI jobs) it compares a digest of
// everything the output is made from, written beside the output, so a changed contract still fails there;
// .github/workflows/mobile.yml runs the full check.
import { execFileSync, spawnSync } from "node:child_process";
import { createHash } from "node:crypto";
import { existsSync, mkdirSync, readdirSync, readFileSync, writeFileSync } from "node:fs";
import { delimiter, join, relative } from "node:path";

const root = join(import.meta.dirname, "..");
const tools = join(root, "dart");
const out = join(root, "../../apps/mobile/lib/gen");
const stamp = join(out, "contracts.sha256");
const check = process.argv.includes("--check");
const run = (cmd, args, cwd = root, env = process.env) => execFileSync(cmd, args, { cwd, env, stdio: ["ignore", "inherit", "inherit"] });

function files(dir) {
  return readdirSync(dir, { withFileTypes: true }).flatMap((d) => (d.isDirectory() ? files(join(dir, d.name)) : [join(dir, d.name)]));
}

/** Every input of the generated code: the contracts, the template and the pinned plugins. */
function digest() {
  const hash = createHash("sha256");
  const inputs = [...files(join(root, "proto")).filter((f) => f.endsWith(".proto")).sort(), join(root, "buf.gen.dart.yaml"), join(tools, "pubspec.lock")];
  for (const file of inputs) hash.update(`${relative(root, file).replace(/\\/g, "/")}\0`).update(readFileSync(file)).update("\0");
  return `${hash.digest("hex")}\n`;
}

const stale = () => {
  console.error("apps/mobile/lib/gen is out of date: run `pnpm contracts:gen` with the Dart SDK installed, and commit it.");
  process.exit(1);
};

if (spawnSync("dart", ["--version"], { stdio: "ignore" }).status !== 0) {
  if (!check) {
    console.warn("Dart SDK not found: apps/mobile/lib/gen was not regenerated. `pnpm contracts:check` will fail until it is.");
    process.exit(0);
  }
  if (!existsSync(stamp) || readFileSync(stamp, "utf8") !== digest()) stale();
  console.log("Dart contracts: digest matches (full check in mobile.yml).");
  process.exit(0);
}

const bin = join(tools, ".dart_tool", "plugins");
mkdirSync(bin, { recursive: true });
const lock = createHash("sha256").update(readFileSync(join(tools, "pubspec.lock"))).digest("hex");
const built = join(bin, "built-from");
if (!existsSync(built) || readFileSync(built, "utf8") !== lock) {
  run("dart", ["pub", "get", "--enforce-lockfile"], tools);
  const packages = JSON.parse(readFileSync(join(tools, ".dart_tool", "package_config.json"), "utf8")).packages;
  const dir = (name) => new URL(packages.find((p) => p.name === name).rootUri.replace(/\/?$/, "/"), `file://${join(tools, ".dart_tool")}/`).pathname;
  run("dart", ["compile", "exe", `--packages=${join(tools, ".dart_tool", "package_config.json")}`, join(dir("protoc_plugin"), "bin/protoc_plugin.dart"), "-o", join(bin, "protoc-gen-dart")], tools);
  run("dart", ["compile", "exe", `--packages=${join(tools, ".dart_tool", "package_config.json")}`, join(dir("connectrpc"), "bin/protoc-gen-connect-dart.dart"), "-o", join(bin, "protoc-gen-connect-dart")], tools);
  writeFileSync(built, lock);
}

run("buf", ["generate", "--template", "buf.gen.dart.yaml"], root, { ...process.env, PATH: `${bin}${delimiter}${process.env.PATH}` });
writeFileSync(stamp, digest());
if (check && execFileSync("git", ["status", "--porcelain", "--", out], { cwd: root, encoding: "utf8" }).trim()) stale();
