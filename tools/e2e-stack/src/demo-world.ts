// Fills the running local stack with the demo world (src/demo/world.ts):
//   pnpm --filter @skilient/e2e-stack serve        in one terminal
//   pnpm --filter @skilient/e2e-stack demo-world   in another
import { buildWorld } from "./demo/world";
import { hasStack } from "./fixtures";

if (!hasStack()) throw new Error("start the local stack first: pnpm --filter @skilient/e2e-stack serve");
const began = Date.now();
await buildWorld({
  total: Number(process.env["DEMO_TOTAL"] ?? 500),
  concurrency: Number(process.env["DEMO_WIDTH"] ?? 8),
  peopleOnly: process.env["DEMO_ONLY"] === "people",
  log: (step, detail) => console.log(`${((Date.now() - began) / 1000).toFixed(0)}s ${step} ${detail ? JSON.stringify(detail) : ""}`),
});
process.exit(0);
