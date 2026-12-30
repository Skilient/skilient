/**
 * Android App Links (docs/mobile/plan.md §6): which apps may open this host's /post, /events and /chat links (the
 * paths are in the app's manifest). `APP_LINK_FINGERPRINTS` holds the SHA-256 fingerprints of the signing keys, as
 * `<package>=<AA:BB:...>` separated by commas; a package can have several. Unset, no app may.
 */
const PACKAGES = ["com.skilient.app.preview", "com.skilient.app"] as const;
const FINGERPRINT = /^(?:[0-9A-F]{2}:){31}[0-9A-F]{2}$/;

export function assetLinks(setting = process.env.APP_LINK_FINGERPRINTS ?? "") {
  const entries = setting.split(",").map((entry) => entry.split("=").map((part) => part.trim()));
  return PACKAGES.flatMap((name) => {
    const fingerprints = entries.filter(([pkg]) => pkg === name).map(([, value]) => (value ?? "").toUpperCase()).filter((value) => FINGERPRINT.test(value));
    if (!fingerprints.length) return [];
    return [{ relation: ["delegate_permission/common.handle_all_urls"], target: { namespace: "android_app", package_name: name, sha256_cert_fingerprints: fingerprints } }];
  });
}
