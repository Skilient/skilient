import { withSentryConfig } from "@sentry/nextjs/config";
import type { NextConfig } from "next";
import { OPPORTUNITY_REDIRECTS } from "./lib/openings/redirects";
import { CHECK_IN_SOURCE, checkInHeaders, securityHeaders, serviceWorkerHeaders } from "./lib/security/headers";

const nextConfig: NextConfig = {
  ...(process.env.DOCKER_BUILD === "1" ? { output: "standalone" as const } : {}),
  poweredByHeader: false,
  reactStrictMode: true,
  typedRoutes: true,
  // PostHog's API paths end in "/"; proxy.ts strips trailing slashes from every other path itself.
  skipTrailingSlashRedirect: true,
  // CV PDFs (PRD 5.18): Chromium ships as compressed files the package unpacks at run time.
  serverExternalPackages: ["@sparticuz/chromium", "puppeteer-core"],
  // W13: the generated contracts and platform's call rules are TypeScript sources in the workspace.
  transpilePackages: ["@skilient/contracts", "@skilient/platform"],
  outputFileTracingIncludes: {
    "/api/cv/**": ["./node_modules/@sparticuz/chromium/bin/**", "./lib/cv/fonts/*.woff2"],
    "/api/mobile/pdf/**": ["./node_modules/@sparticuz/chromium/bin/**", "./lib/cv/fonts/*.woff2"],
    "/api/ops/pdf-check": ["./node_modules/@sparticuz/chromium/bin/**", "./lib/cv/fonts/*.woff2"],
    "/api/billing/invoice/**": ["./node_modules/@sparticuz/chromium/bin/**", "./lib/cv/fonts/*.woff2"],
    "/api/uni/export": ["./node_modules/@sparticuz/chromium/bin/**", "./lib/cv/fonts/*.woff2"],
  },
  experimental: {
    // Profile images (PRD 5.4: covers up to 8 MB) are uploaded through a server action.
    serverActions: { bodySizeLimit: "9mb" },
  },
  async headers() {
    // Later entries override earlier ones for the same header key: the check-in page gets the camera.
    return [
      { source: "/:path*", headers: securityHeaders },
      { source: CHECK_IN_SOURCE, headers: checkInHeaders },
      // The PWA service worker (PRD 5.34): always revalidated, scoped to the whole app.
      { source: "/sw.js", headers: serviceWorkerHeaders },
    ];
  },
  // PostHog EU behind our own origin (PRD 10; phase 13 question 3): the CSP stays 'self' and ad
  // blockers don't drop page views. proxy.ts skips /ingest, so no session work runs for these.
  async rewrites() {
    return {
      beforeFiles: [
        { source: "/ingest/static/:path*", destination: "https://eu-assets.i.posthog.com/static/:path*" },
        { source: "/ingest/array/:path*", destination: "https://eu-assets.i.posthog.com/array/:path*" },
        { source: "/ingest/:path*", destination: "https://eu.i.posthog.com/:path*" },
      ],
      afterFiles: [],
      fallback: [],
    };
  },
  async redirects() {
    // Screen spec route note: old routes keep working. `edit` is a reserved username.
    // PRD 5.7: /projects and /startups merged into /ventures (type tabs).
    return [
      { source: "/profile/edit", destination: "/settings/profile", permanent: true },
      { source: "/projects", destination: "/ventures", permanent: true },
      { source: "/projects/new", destination: "/ventures/new", permanent: true },
      { source: "/projects/:path*", destination: "/ventures/:path*", permanent: true },
      { source: "/startups", destination: "/ventures?type=startup", permanent: true },
      { source: "/startups/new", destination: "/ventures/new?type=startup", permanent: true },
      { source: "/startups/:path*", destination: "/ventures/:path*", permanent: true },
      // Phase 14 (decisions 2026-11-02): no prices on the public site; /features lists what each audience gets.
      { source: "/pricing", destination: "/features", permanent: true },
      // Phase 18 (PRD 5.34): Opportunities is now Openings.
      ...OPPORTUNITY_REDIRECTS.map((r) => ({ ...r, permanent: true })),
    ];
  },
};

export default withSentryConfig(nextConfig, {
  org: process.env.SENTRY_ORG,
  project: process.env.SENTRY_PROJECT,
  authToken: process.env.SENTRY_AUTH_TOKEN,
  silent: !process.env.CI,
  // Upload source maps only when a token is configured (Vercel builds); never ship them publicly.
  sourcemaps: { disable: !process.env.SENTRY_AUTH_TOKEN, deleteSourcemapsAfterUpload: true },
  telemetry: false,
});
