// Bundles the preview seed (src/preview-seed.ts) into one file for its image (tools/e2e-stack/Dockerfile.preview-seed).
import { build } from "esbuild";

await build({
  entryPoints: [new URL("../src/preview-seed.ts", import.meta.url).pathname],
  outfile: new URL("../dist/preview-seed.mjs", import.meta.url).pathname,
  bundle: true,
  platform: "node",
  target: "node22",
  format: "esm",
  sourcemap: "linked",
  legalComments: "linked",
  banner: { js: "import { createRequire as __cr } from 'node:module'; const require = __cr(import.meta.url);" },
  logLevel: "info",
});
