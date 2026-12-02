import { setPortals } from "@skilient/e2e-stack/fixtures";

export { setPortals };

/**
 * The recruiter and university portals are off by flag since phase 14 (`portals.enabled`, trust's config).
 * Their own specs are tagged @portals and run in a second pass (`pnpm test:e2e:portals`) with the flag switched
 * on here, through trust's config write, and back off in the teardown, so the main pass never sees it flip.
 */
export default async function globalSetup() {
  if (process.env.E2E_PORTALS === "1") await setPortals(true);
}
