/**
 * The contract world for market: trust's world (identity, people, content, messaging, realtime, work, ranking,
 * community, credentials, media, notify and trust, each under its own role) plus market's schema with webhook and
 * check-in keys made for the run (test/world.ts), and billing (W12: plans are granted in billing; contact credits are spent
 * through billing's ConsumeQuota). Background work is off: `drain` runs everyone's consumers, then
 * market's, then everyone's again (market's events reach identity, people, content, media, work, notify and trust).
 */
import { createClientFactory } from "@skilient/platform";
import type { TransportOptions } from "@skilient/testing";
import { drain as drainTrust, trustWorld, type TrustWorld } from "../../../trust/test/contract/world";
import { setBeta, settleBilling, withBilling } from "../../../billing/test/world";
import { settleMarket, type MarketParts } from "../world";

export { NU, NUTECH, stopWorlds, student } from "../../../trust/test/contract/world";

export interface MarketWorld extends TrustWorld, MarketParts {}
type Host = { clientsFor(caller: string): ReturnType<typeof createClientFactory> };

export const HOSTED = ["identity", "people", "content", "messaging", "realtime", "work", "ranking", "community", "credentials", "media", "notify", "trust", "market", "billing"];

export function marketWorld(onWorld: (w: MarketWorld) => void, worlds: MarketWorld[] = []): () => Promise<TransportOptions> {
  let base: TrustWorld | undefined;
  let market: MarketParts | undefined;
  // Billing is real here (W12): plans are granted in billing and contact credits are spent through its ConsumeQuota.
  const start = withBilling(
    trustWorld((w) => (base = w), []),
    () => base!,
    (p) => (market = p),
    () => undefined,
  );
  return async () => {
    const o = await start();
    // The stack had no beta: market's tests see students on Free unless a test grants Pro.
    await setBeta(market!, false);
    const w: MarketWorld = { ...base!, ...market! };
    worlds.push(w);
    onWorld(w);
    return o;
  };
}

export async function drain(w: MarketWorld, host: Host): Promise<void> {
  await drainTrust(w, host);
  await settleMarket(w);
  await settleBilling({ billing: w.billing, simulatedSecret: "" }, host);
  await drainTrust(w, host);
  await settleMarket(w);
}
