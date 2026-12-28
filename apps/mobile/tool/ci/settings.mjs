// Writes a build's settings: the SK_* names lib/core/config/app_env.dart reads, as the file --dart-define-from-file takes.
//   node tool/ci/settings.mjs --flavor preview --pull-request 12 --out <file>    what mobile.yml runs
//   node tool/ci/settings.mjs --flavor dev --out env/dev.json                    for a phone or emulator on this computer
// Everything beyond the host is optional and comes from the environment: PREVIEW_APP_ACCESS_ID and
// PREVIEW_APP_ACCESS_SECRET, GOOGLE_CLIENT_ID, ANDROID_GOOGLE_SERVICES_JSON (the text of Firebase's google-services.json,
// which has a client for each flavor's package), MOBILE_SENTRY_DSN and, for prod, MOBILE_INTEGRITY_PROJECT. It prints what is set, never a value.
import { appendFileSync, mkdirSync, writeFileSync } from "node:fs";
import { dirname } from "node:path";
import { parseArgs } from "node:util";

const PACKAGES = { dev: "com.skilient.app.dev", preview: "com.skilient.app.preview", prod: "com.skilient.app" };

/** The four Firebase settings of [packageName]'s client: what the Google Gradle plugin would have made resources of. */
export function firebaseSettings(json, packageName) {
  let file;
  try {
    file = JSON.parse(json);
  } catch {
    // The parser's own message quotes the text.
    throw new Error("ANDROID_GOOGLE_SERVICES_JSON is not JSON: it must be the whole text of google-services.json.");
  }
  const client = file.client?.find((c) => c.client_info?.android_client_info?.package_name === packageName);
  if (!client) throw new Error(`google-services.json has no Android app ${packageName}: add it in the Firebase console and download the file again.`);
  const settings = {
    SK_FIREBASE_API_KEY: client.api_key?.[0]?.current_key,
    SK_FIREBASE_APP_ID: client.client_info.mobilesdk_app_id,
    SK_FIREBASE_SENDER_ID: file.project_info?.project_number,
    SK_FIREBASE_PROJECT_ID: file.project_info?.project_id,
  };
  const missing = Object.keys(settings).filter((name) => !settings[name]);
  if (missing.length) throw new Error(`google-services.json has nothing for ${missing.join(", ")}.`);
  return settings;
}

function webUrl(flavor, pullRequest) {
  // This computer, through `adb reverse` (docs/mobile/README.md).
  if (flavor === "dev") return "http://localhost:3000";
  if (flavor === "prod") return "https://skilient.com";
  if (!/^[1-9]\d*$/.test(pullRequest ?? "")) throw new Error("A preview build needs --pull-request <number>: it talks to that pull request's preview only.");
  return `https://pr-${pullRequest}.skilient.com`;
}

/** The settings of a build, without the names that have no value. */
export function buildSettings(flavor, { pullRequest, env = {} } = {}) {
  if (!PACKAGES[flavor]) throw new Error(`--flavor is one of ${Object.keys(PACKAGES).join(", ")}.`);
  const settings = { SK_WEB_URL: webUrl(flavor, pullRequest) };
  // The token opens the previews and nothing else, so no other flavor carries it. Half of it is no use.
  if (flavor === "preview" && env.PREVIEW_APP_ACCESS_ID && env.PREVIEW_APP_ACCESS_SECRET) {
    settings.SK_ACCESS_ID = env.PREVIEW_APP_ACCESS_ID.trim();
    settings.SK_ACCESS_SECRET = env.PREVIEW_APP_ACCESS_SECRET.trim();
  }
  if (env.GOOGLE_CLIENT_ID) settings.SK_GOOGLE_CLIENT_ID = env.GOOGLE_CLIENT_ID.trim();
  if (env.ANDROID_GOOGLE_SERVICES_JSON) Object.assign(settings, firebaseSettings(env.ANDROID_GOOGLE_SERVICES_JSON, PACKAGES[flavor]));
  if (env.MOBILE_SENTRY_DSN) settings.SK_SENTRY_DSN = env.MOBILE_SENTRY_DSN.trim();
  // The Google Cloud project of Play Integrity. Play recognises only builds it distributes itself, so no other flavor asks.
  if (flavor === "prod" && env.MOBILE_INTEGRITY_PROJECT) settings.SK_INTEGRITY_PROJECT = env.MOBILE_INTEGRITY_PROJECT.trim();
  return settings;
}

if (import.meta.main ?? process.argv[1] === import.meta.filename) {
  try {
    const { values } = parseArgs({ options: { flavor: { type: "string" }, "pull-request": { type: "string" }, out: { type: "string" } } });
    if (!values.out) throw new Error("--out <file> is missing.");
    const settings = buildSettings(values.flavor, { pullRequest: values["pull-request"], env: process.env });
    mkdirSync(dirname(values.out), { recursive: true });
    writeFileSync(values.out, `${JSON.stringify(settings, null, 2)}\n`, { mode: 0o600 });
    console.log(`${values.flavor} build for ${settings.SK_WEB_URL}. Set: ${Object.keys(settings).join(", ")}.`);
    // The Flutter tool hands these to Gradle as base64, which GitHub wouldn't recognise as the secret in a log.
    if (process.env.GITHUB_ACTIONS && settings.SK_ACCESS_SECRET) {
      for (const name of ["SK_ACCESS_ID", "SK_ACCESS_SECRET"]) console.log(`::add-mask::${Buffer.from(`${name}=${settings[name]}`).toString("base64")}`);
    }
    if (process.env.GITHUB_OUTPUT) {
      const has = { access: "SK_ACCESS_SECRET", google: "SK_GOOGLE_CLIENT_ID", push: "SK_FIREBASE_APP_ID" };
      appendFileSync(process.env.GITHUB_OUTPUT, Object.entries(has).map(([key, name]) => `${key}=${name in settings}\n`).join(""));
    }
  } catch (error) {
    console.error(error.message);
    process.exit(1);
  }
}
