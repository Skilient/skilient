// pnpm tsx src/portals.ts on|off: switches `portals.enabled` through trust's own config write (as svc_trust), so
// identity and market get the flag's events from trust. Used by the Playwright portal pass (setPortals). The pass
// also turns the beta's free Student Pro (`billing.beta`) off while it runs, so the paid flows (billing.spec)
// can be seen; the main pass keeps the beta on, as production has it (decisions 2026-12-03, W13).
import postgres from "postgres";
import { setConfig } from "@skilient/trust/store/config";
import { readState } from "./state";

const open = process.argv[2] === "on";
const state = readState();
if (!state) throw new Error("no E2E stack running");
const trust = postgres(state.serviceDbUrls["trust"]!, { max: 1, onnotice: () => {} });
try {
  const [cur] = await trust<{ version: number; value: { recruiter?: boolean; university?: boolean } }[]>`
    select version, value from trust.config where key = 'portals.enabled' order by version desc limit 1`;
  if (!(cur && cur.value.recruiter === open && cur.value.university === open)) {
    await trust.begin((tx) =>
      setConfig(tx, {
        me: "00000000-0000-4000-8000-00000000e2e0",
        key: "portals.enabled",
        value: { recruiter: open, university: open, faculty: true },
        reason: open ? "E2E: @portals pass" : "E2E: @portals pass finished",
        expected: cur?.version ?? (null as unknown as number),
      }),
    );
  }
  const [beta] = await trust<{ version: number; value: { free_pro?: boolean } }[]>`
    select version, value from trust.config where key = 'billing.beta' order by version desc limit 1`;
  if (beta && beta.value.free_pro !== !open) {
    await trust.begin((tx) =>
      setConfig(tx, {
        me: "00000000-0000-4000-8000-00000000e2e0",
        key: "billing.beta",
        value: { free_pro: !open },
        reason: open ? "E2E: @portals pass sees the paid flows" : "E2E: @portals pass finished",
        expected: beta.version,
      }),
    );
  }
} finally {
  await trust.end({ timeout: 2 });
}
