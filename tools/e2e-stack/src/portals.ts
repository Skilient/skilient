// pnpm tsx src/portals.ts on|off: switches `portals.enabled` through trust's own config write (as svc_trust), so
// identity and market get the flag's events from trust. Used by the Playwright portal pass (setPortals).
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
} finally {
  await trust.end({ timeout: 2 });
}
