export const runtime = "nodejs";
export const dynamic = "force-dynamic";

const PACKAGE_NAME = "com.skilient.skilient_mobile";
const DEFAULT_SHA256_FINGERPRINTS = [
  "E8:4E:D6:B2:FD:E4:36:FE:0A:6C:53:55:7F:44:14:57:B7:25:C1:3D:AE:F5:CB:F7:81:11:BE:2C:FE:DD:5D:54",
] as const;

const SHA256_FP_RE = /^([0-9A-Fa-f]{2}:){31}[0-9A-Fa-f]{2}$/;

function resolveFingerprints(envValue: string | undefined): string[] {
  const seen = new Set<string>(DEFAULT_SHA256_FINGERPRINTS);
  if (envValue) {
    for (const raw of envValue.split(",")) {
      const candidate = raw.trim().toUpperCase();
      if (SHA256_FP_RE.test(candidate)) seen.add(candidate);
    }
  }
  return [...seen];
}

/**
 * Android Digital Asset Links for App Links verification (`https://skilient.com/.well-known/assetlinks.json`).
 * Allows Android to open `https://skilient.com/reset-password?token=...`, `/post/...`, `/events/...`, and `/verify/...`
 * directly inside `com.skilient.skilient_mobile`. Extra release keystore fingerprints can be appended via
 * comma-separated `ANDROID_APP_LINK_SHA256_FINGERPRINTS`.
 */
export async function GET() {
  const fingerprints = resolveFingerprints(process.env.ANDROID_APP_LINK_SHA256_FINGERPRINTS);
  const body = [
    {
      relation: ["delegate_permission/common.handle_all_urls"],
      target: {
        namespace: "android_app",
        package_name: PACKAGE_NAME,
        sha256_cert_fingerprints: fingerprints,
      },
    },
  ];
  return Response.json(body, {
    status: 200,
    headers: {
      "Content-Type": "application/json; charset=utf-8",
      "Cache-Control": "public, max-age=300",
    },
  });
}
