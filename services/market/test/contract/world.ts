/**
 * The contract world for market: trust's world (identity, people, content, messaging, realtime, work, ranking,
 * community, credentials, media, notify and trust, each under its own role) plus market's schema with webhook and
 * check-in keys made for the run (test/world.ts). Background work is off: `drain` runs everyone's consumers, then
 * market's, then everyone's again (market's events reach identity, people, content, media, work, notify and trust).
 */
import { createClientFactory } from "@skilient/platform";
import type { TransportOptions } from "@skilient/testing";
import { drain as drainTrust, trustWorld, type TrustWorld } from "../../../trust/test/contract/world";
import { settleMarket, withMarket, type MarketParts } from "../world";

export { NU, NUTECH, stopWorlds, student } from "../../../trust/test/contract/world";

export interface MarketWorld extends TrustWorld, MarketParts {}
type Host = { clientsFor(caller: string): ReturnType<typeof createClientFactory> };

export const HOSTED = ["identity", "people", "content", "messaging", "realtime", "work", "ranking", "community", "credentials", "media", "notify", "trust", "market"];

export function marketWorld(onWorld: (w: MarketWorld) => void, worlds: MarketWorld[] = []): () => Promise<TransportOptions> {
  let base: TrustWorld | undefined;
  let market: MarketParts | undefined;
  const start = withMarket(
    trustWorld((w) => (base = w), []),
    () => base!,
    (p) => (market = p),
  );
  return async () => {
    const o = await start();
    const w: MarketWorld = { ...base!, ...market! };
    worlds.push(w);
    onWorld(w);
    return o;
  };
}

export async function drain(w: MarketWorld, host: Host): Promise<void> {
  await drainTrust(w, host);
  await settleMarket(w);
  await drainTrust(w, host);
  await settleMarket(w);
}
