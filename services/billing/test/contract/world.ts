/**
 * The contract world for billing: market's world (identity, people, content, messaging, realtime, work, ranking,
 * community, credentials, media, notify, trust and market, each under its own role) plus billing's schema and the
 * simulated gateway's secret made for the run (test/world.ts). Background work is off: `drain` runs everyone's
 * consumers, then billing's, then everyone's again (billing's events reach content, credentials, market, notify and
 * trust; market's hires reach billing).
 */
import { createClientFactory } from "@skilient/platform";
import type { TransportOptions } from "@skilient/testing";
import type { MarketParts } from "../../../market/test/world";
import { settleMarket } from "../../../market/test/world";
import { drain as drainTrust, trustWorld, type TrustWorld } from "../../../trust/test/contract/world";
import { settleBilling, withBilling, type BillingParts } from "../world";

export { NU, NUTECH, stopWorlds, student } from "../../../trust/test/contract/world";

export interface BillingWorld extends TrustWorld, MarketParts, BillingParts {}
type Host = { clientsFor(caller: string): ReturnType<typeof createClientFactory> };

export const HOSTED = ["identity", "people", "content", "messaging", "realtime", "work", "ranking", "community", "credentials", "media", "notify", "trust", "market", "billing"];

export function billingWorld(onWorld: (w: BillingWorld) => void, worlds: BillingWorld[] = []): () => Promise<TransportOptions> {
  let base: TrustWorld | undefined;
  let market: MarketParts | undefined;
  let billing: BillingParts | undefined;
  const start = withBilling(
    trustWorld((w) => (base = w), []),
    () => base!,
    (p) => (market = p),
    (p) => (billing = p),
  );
  return async () => {
    const o = await start();
    const w: BillingWorld = { ...base!, ...market!, ...billing! };
    worlds.push(w);
    onWorld(w);
    return o;
  };
}

export async function drain(w: BillingWorld, host: Host): Promise<void> {
  for (let i = 0; i < 2; i++) {
    await drainTrust(w, host);
    await settleMarket(w);
    await settleBilling(w, host);
  }
  await drainTrust(w, host);
  await settleMarket(w);
}
