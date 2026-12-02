import { defineConfig, devices } from "@playwright/test";
import { readState } from "@skilient/e2e-stack/state";
import { selectedSpecs } from "./tests/e2e/slices";

// W13: the web server runs against the E2E stack (tools/e2e-stack), whose run state gives the services'
// addresses and this run's throwaway keys.
const stack = readState();
const stackEnv = stack?.webEnv ?? {};

const PORT = Number(process.env.PORT ?? 3100);
const baseURL = process.env.E2E_BASE_URL ?? `http://127.0.0.1:${PORT}`;

// Phase 14: the recruiter and university portals are off by flag. Their specs carry the @portals tag
// and run in their own pass (`pnpm test:e2e:portals`, E2E_PORTALS=1), which switches the flag on in
// globalSetup and off again in globalTeardown; the main pass leaves them out.
const portalsPass = process.env.E2E_PORTALS === "1";

export default defineConfig({
  testDir: "tests/e2e",
  // W13: E2E_SLICE picks one slice's specs, E2E_PORTED=1 only the specs ported to the new backend (tests/e2e/slices.ts).
  testMatch: selectedSpecs(),
  globalSetup: "./tests/e2e/portals-setup.ts",
  globalTeardown: "./tests/e2e/portals-teardown.ts",
  ...(portalsPass ? { grep: /@portals/ } : { grepInvert: /@portals/ }),
  fullyParallel: true,
  timeout: 60_000,
  forbidOnly: !!process.env.CI,
  // headless_shell has crashed with a SIGILL/CFI violation on marketing-pages.spec.ts:132 on GitHub's
  // runners three times (CI #179, this PR twice); switching to the full Chromium binary traded that
  // for ENOSPC instead (its heavier traces/video pushed the runner's disk over the edge). A single
  // CI-only retry is Playwright's own recommended mitigation for a browser-crash flake: it relaunches
  // a fresh browser process rather than changing which binary every test uses.
  retries: process.env.CI ? 1 : 0,
  reporter: process.env.CI ? [["list"], ["html", { open: "never" }]] : "list",
  // Several specs assert on state that lands after router.refresh() re-renders from the server
  // (ConfirmAction, endorsement hide/show); under CI's concurrent shards that round trip can run
  // past Playwright's 5s default, failing a different assertion each time rather than the same one.
  expect: { timeout: 10_000 },
  use: {
    baseURL,
    trace: "retain-on-failure",
    // Lets a machine with a preinstalled Chromium skip `playwright install`.
    launchOptions: process.env.PW_CHROMIUM_PATH ? { executablePath: process.env.PW_CHROMIUM_PATH } : {},
  },
  projects: [
    { name: "desktop", use: { ...devices["Desktop Chrome"] } },
    { name: "phone", use: { ...devices["Pixel 7"] } },
  ],
  // Against a production build with the dev-only gallery switched on. A second server runs the same
  // build with a PostHog project key for tests/e2e/analytics.spec.ts; PostHog itself is faked there.
  webServer: process.env.E2E_BASE_URL
    ? undefined
    : [
        {
          command: `pnpm start --port ${PORT}`,
          url: `${baseURL}/ui`,
          reuseExistingServer: false,
          timeout: 120_000,
          env: { ...stackEnv, ENABLE_UI_GALLERY: "1" },
        },
        {
          command: `pnpm start --port ${PORT + 1}`,
          url: `http://127.0.0.1:${PORT + 1}/`,
          reuseExistingServer: false,
          timeout: 120_000,
          env: { ...stackEnv, NEXT_PUBLIC_POSTHOG_KEY: "phc_e2e" },
        },
      ],
});
