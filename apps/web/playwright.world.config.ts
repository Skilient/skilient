import { defineConfig, devices } from "@playwright/test";

/**
 * Pitch screenshots of the demo world (tools/e2e-stack/src/demo): start the local stack, fill it
 * (`pnpm --filter @skilient/e2e-stack demo-world`), start web on the stack, then
 *   WORLD_OUT=<folder> pnpm --filter web exec playwright test -c playwright.world.config.ts
 * Not part of the E2E suite; the pictures are written outside the repository.
 */
export default defineConfig({
  testDir: "tests/captures",
  testMatch: /world\.capture\.ts$/,
  workers: 1,
  retries: 0,
  reporter: "list",
  timeout: 1_800_000,
  use: {
    ...devices["Desktop Chrome"],
    baseURL: process.env.WORLD_URL ?? "http://127.0.0.1:3100",
    launchOptions: process.env.PW_CHROMIUM_PATH ? { executablePath: process.env.PW_CHROMIUM_PATH } : {},
  },
});
