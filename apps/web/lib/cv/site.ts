/**
 * The origin printed in verify links and QR codes (decisions.md 2026-10-01). NEXT_PUBLIC_SITE_URL wins where it is set
 * (CI, a laptop); the Azure images are built with NEXT_PUBLIC_APP_URL only (apps/web/Dockerfile). Both are written out
 * in full because Next replaces them at build time.
 */
export function siteUrl(): string {
  return (process.env.NEXT_PUBLIC_SITE_URL || process.env.NEXT_PUBLIC_APP_URL || "http://localhost:3000").replace(/\/$/, "");
}
