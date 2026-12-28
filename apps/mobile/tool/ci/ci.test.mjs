// The checks of this folder's scripts: node --test tool/ci/ci.test.mjs
import assert from "node:assert/strict";
import { mkdirSync, mkdtempSync, readFileSync, rmSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { dirname, join } from "node:path";
import { test } from "node:test";
import { comment, MARKER } from "./comment.mjs";
import { checkApk, checkSettings, forbidden, productionHosts } from "./guard.mjs";
import { buildSettings, firebaseSettings } from "./settings.mjs";

const app = (name, n) => ({
  client_info: { mobilesdk_app_id: `app-id-${n}`, android_client_info: { package_name: name } },
  oauth_client: [{ client_id: "a-web-client", client_type: 3 }],
  api_key: [{ current_key: `made-up-key-${n}` }],
});
const googleServices = JSON.stringify({
  project_info: { project_number: "1234", project_id: "made-up" },
  client: [app("com.skilient.app", 1), app("com.skilient.app.preview", 2)],
});

test("Firebase's settings come from the client of the flavor's package", () => {
  assert.deepEqual(firebaseSettings(googleServices, "com.skilient.app.preview"), {
    SK_FIREBASE_API_KEY: "made-up-key-2",
    SK_FIREBASE_APP_ID: "app-id-2",
    SK_FIREBASE_SENDER_ID: "1234",
    SK_FIREBASE_PROJECT_ID: "made-up",
  });
  assert.throws(() => firebaseSettings(googleServices, "com.skilient.app.dev"), /no Android app com\.skilient\.app\.dev/);
  assert.throws(() => firebaseSettings(JSON.stringify({ client: [app("com.skilient.app", 1)] }), "com.skilient.app"), /SENDER_ID, SK_FIREBASE_PROJECT_ID/);
});

test("a broken Firebase file is refused without quoting it", () => {
  assert.throws(() => firebaseSettings("made-up-secret", "com.skilient.app"), (e) => !e.message.includes("made-up-secret"));
});

test("a preview build names its pull request, and works with nothing else set", () => {
  assert.deepEqual(buildSettings("preview", { pullRequest: "12" }), { SK_WEB_URL: "https://pr-12.skilient.com" });
  assert.throws(() => buildSettings("preview"), /--pull-request/);
  assert.throws(() => buildSettings("preview", { pullRequest: "12.evil.example/" }), /--pull-request/);
  assert.throws(() => buildSettings("staging"), /--flavor/);
});

test("only a preview build carries the Access token, and only a whole one", () => {
  const env = { PREVIEW_APP_ACCESS_ID: "id\n", PREVIEW_APP_ACCESS_SECRET: "secret", GOOGLE_CLIENT_ID: "client", ANDROID_GOOGLE_SERVICES_JSON: googleServices };
  assert.deepEqual(Object.keys(buildSettings("preview", { pullRequest: "12", env })), [
    "SK_WEB_URL", "SK_ACCESS_ID", "SK_ACCESS_SECRET", "SK_GOOGLE_CLIENT_ID",
    "SK_FIREBASE_API_KEY", "SK_FIREBASE_APP_ID", "SK_FIREBASE_SENDER_ID", "SK_FIREBASE_PROJECT_ID",
  ]);
  assert.equal(buildSettings("preview", { pullRequest: "12", env }).SK_ACCESS_ID, "id");
  assert.equal("SK_ACCESS_ID" in buildSettings("prod", { env }), false);
  assert.equal("SK_ACCESS_ID" in buildSettings("preview", { pullRequest: "12", env: { PREVIEW_APP_ACCESS_ID: "id" } }), false);
});

test("every setting is one the app reads", () => {
  const env = { PREVIEW_APP_ACCESS_ID: "id", PREVIEW_APP_ACCESS_SECRET: "secret", GOOGLE_CLIENT_ID: "client", ANDROID_GOOGLE_SERVICES_JSON: googleServices, MOBILE_SENTRY_DSN: "dsn", MOBILE_INTEGRITY_PROJECT: "1" };
  const read = readFileSync(join(import.meta.dirname, "../../lib/core/config/app_env.dart"), "utf8").matchAll(/String\.fromEnvironment\('(\w+)'/g);
  const written = new Set(["preview", "prod"].flatMap((flavor) => Object.keys(buildSettings(flavor, { pullRequest: "12", env }))));
  assert.deepEqual([...written].sort(), [...read].map((m) => m[1]).sort());
  assert.equal("SK_INTEGRITY_PROJECT" in buildSettings("preview", { pullRequest: "12", env }), false);
});

const hosts = productionHosts();

test("production's addresses are read from production.yml, or the check stops", () => {
  assert.deepEqual(hosts.web, ["skilient.com", "www.skilient.com", "realtime.skilient.com"]);
  assert.match(hosts.media, /\.blob\.core\.windows\.net$/);
  assert.throws(() => productionHosts("env:\n  APP_URL: https://skilient.com\n"), /REALTIME_URL/);
});

test("addresses a preview build may hold", () => {
  for (const text of [
    "https://pr-12.skilient.com", "https://pr-12.skilient.com/api/app", "wss://pr-12-rt.skilient.com/realtime",
    // What AppEnv.checkHost and the app's wording hold.
    "skilient.com", "realtime.skilient.com", "Open it on skilient.com.", "com.skilient.app/platform",
    "https://notskilient.com", "https://skilient.com.example.org", "https://example.org",
  ]) {
    assert.deepEqual(forbidden(Buffer.from(text), "12", hosts), [], text);
    assert.deepEqual(forbidden(Buffer.from(text, "utf16le"), "12", hosts), [], text);
  }
});

test("addresses a preview build may not hold", () => {
  for (const text of [
    "https://skilient.com", "x\x01https://skilient.com\x00", "See https://skilient.com.", "https://skilient.com/post/1", "HTTPS://Skilient.com",
    "https://www.skilient.com", "https://realtime.skilient.com", "wss://realtime.skilient.com/realtime", "http://skilient.com:443",
    String.raw`{"u":"https:\/\/skilient.com"}`, "https%3A%2F%2Fskilient.com", `https://${hosts.media}/avatars`, hosts.media,
    // Not production, but not this pull request's preview either.
    "https://pr-13.skilient.com", "https://staging.skilient.com",
  ]) {
    assert.equal(forbidden(Buffer.from(text), "12", hosts).length, 1, text);
    assert.equal(forbidden(Buffer.from(text, "utf16le"), "12", hosts).length, 1, `${text} as UTF-16`);
    assert.equal(forbidden(Buffer.concat([Buffer.from([7]), Buffer.from(text, "utf16le")]), "12", hosts).length, 1, `${text} as UTF-16 from an odd byte`);
  }
});

test("the settings must name exactly this pull request's preview", () => {
  const settings = (url, more) => JSON.stringify({ SK_WEB_URL: url, ...more });
  assert.deepEqual(checkSettings(settings("https://pr-12.skilient.com"), "12", hosts), []);
  assert.equal(checkSettings(settings("https://skilient.com"), "12", hosts).length, 2);
  assert.equal(checkSettings(settings("https://pr-13.skilient.com"), "12", hosts).length, 2);
  assert.equal(checkSettings(settings("https://pr-12.skilient.com.example.org"), "12", hosts).length, 1);
  assert.equal(checkSettings(settings("https://pr-12.skilient.com", { SK_OTHER: "https://realtime.skilient.com" }), "12", hosts).length, 1);
  assert.equal(checkSettings("{}", "12", hosts).length, 1);
});

/** A made-up unpacked APK: [files] over a good one. */
function apk(t, files = {}) {
  const dir = mkdtempSync(join(tmpdir(), "guard-"));
  t.after(() => rmSync(dir, { recursive: true, force: true }));
  const all = {
    "AndroidManifest.xml": Buffer.from("\x12pr-12.skilient.com\0/post/", "utf16le"),
    "lib/arm64-v8a/libapp.so": Buffer.from("\x7fELF\0\x01skilient.com\0https://pr-12.skilient.com\0"),
    "lib/arm64-v8a/libflutter.so": Buffer.from("\x7fELF"),
    ...files,
  };
  for (const [name, bytes] of Object.entries(all)) {
    if (!bytes) continue;
    mkdirSync(dirname(join(dir, name)), { recursive: true });
    writeFileSync(join(dir, name), bytes);
  }
  return dir;
}

test("a good APK passes", (t) => assert.deepEqual(checkApk(apk(t), "12", hosts), []));

test("an APK that names production anywhere is refused", (t) => {
  assert.match(checkApk(apk(t, { "assets/flutter_assets/x.json": Buffer.from('{"a":"https://skilient.com"}') }), "12", hosts).join(), /x\.json names https:\/\/skilient\.com/);
  assert.match(checkApk(apk(t, { "AndroidManifest.xml": Buffer.from("skilient.com\0", "utf16le") }), "12", hosts).join(), /App Links host is skilient\.com/);
  assert.match(checkApk(apk(t, { "AndroidManifest.xml": Buffer.from("localhost\0", "utf16le") }), "12", hosts).join(), /App Links host is missing/);
});

test("an APK the check can't read is refused, not passed", (t) => {
  assert.match(checkApk(apk(t, { "lib/arm64-v8a/libapp.so": Buffer.from("packed") }), "12", hosts).join(), /can't read its strings/);
  assert.match(checkApk(apk(t, { "lib/arm64-v8a/libapp.so": null }), "12", hosts).join(), /not a release build/);
});

const run = {
  RESULT: "success", CHECKS: "success", BUILD: "57", SHA: "abc1234", RUN_URL: "https://example.org/run", WAKE_URL: "https://example.org/wake",
  PREVIEW_URL: "https://pr-12.skilient.com", SIGNED: "preview", ACCESS: "true", GOOGLE: "true", PUSH: "true",
  TESTERS: "sent", TESTERS_URL: "https://example.org/testers", ARTIFACT: "", ARTIFACT_URL: "",
};

test("the comment for a build with everything set up", () => {
  const body = comment(run);
  assert.ok(body.startsWith(MARKER));
  // mobile.yml finds its own comment by it.
  assert.ok(readFileSync(join(import.meta.dirname, "../../../../.github/workflows/mobile.yml"), "utf8").includes(`startswith("${MARKER}")`));
  assert.match(body, /build 57/);
  assert.match(body, /example\.org\/testers/);
  assert.match(body, /repository is public/);
  assert.match(body, /Signed with the preview key/);
  assert.doesNotMatch(body, /Off in this build|undefined/);
});

test("the comment for a build with nothing set up says what is off and how to install", () => {
  const body = comment({ ...run, SIGNED: "debug", ACCESS: "false", GOOGLE: "false", PUSH: "false", TESTERS: "off", TESTERS_URL: "", ARTIFACT: "skilient-preview-57", ARTIFACT_URL: "https://example.org/apk" });
  assert.match(body, /skilient-preview-57/);
  assert.match(body, /debug key/);
  assert.match(body, /Cloudflare Access token/);
  assert.match(body, /Push notifications/);
  assert.doesNotMatch(body, /undefined|repository is public/);
});

test("the comment says when the build or the checks failed", () => {
  assert.match(comment({ ...run, RESULT: "failure" }), /Android build failed/);
  const held = comment({ ...run, CHECKS: "failure", TESTERS: "held" });
  assert.match(held, /did not pass/);
  assert.match(held, /Not sent to the testers/);
});
