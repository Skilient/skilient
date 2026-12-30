import { fileURLToPath } from "node:url";
import { defineConfig } from "vitest/config";

// The app gateway against a running E2E stack (tools/e2e-stack). Start the stack first:
//   pnpm --filter @skilient/e2e-stack serve
//   pnpm --filter web exec vitest run --config vitest.app-gateway.config.mts
// The routes run in this process. With APP_GATEWAY_URL set they are called there instead, through Next and proxy.ts
// (a web server on the same stack, started with APP_GATEWAY=on).
export default defineConfig({
  resolve: {
    alias: {
      "@": fileURLToPath(new URL("./", import.meta.url)),
      "server-only": fileURLToPath(new URL("./tests/unit/server-only-stub.ts", import.meta.url)),
    },
  },
  test: {
    include: ["tests/app-gateway/**/*.test.ts"],
    environment: "node",
    testTimeout: 60_000,
    hookTimeout: 120_000,
    fileParallelism: false,
  },
});
