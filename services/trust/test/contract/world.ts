/**
 * The contract world for trust: notify's world (identity, people, content, messaging, realtime, work, ranking,
 * community, credentials, media and notify, each under its own role) plus trust's schema with a fake PostHog key made
 * for the run (test/world.ts). Background work is off: `drain` runs everyone's consumers, then trust's, then
 * everyone's again (trust's events reach content, messaging, people, work, ranking, credentials, notify and media).
 */
import { createClientFactory } from "@skilient/platform";
import type { TransportOptions } from "@skilient/testing";
import { drain as drainNotify, notifyWorld, type NotifyWorld } from "../../../notify/test/contract/world";
import { drainGate } from "../../../people/test/contract/world";
import { settleTrust, withTrust, type TrustParts } from "../world";

export { NU, NUTECH, stopWorlds, student } from "../../../notify/test/contract/world";

export interface TrustWorld extends NotifyWorld, TrustParts {}
type Host = { clientsFor(caller: string): ReturnType<typeof createClientFactory> };

export const HOSTED = ["identity", "people", "content", "messaging", "realtime", "work", "ranking", "community", "credentials", "media", "notify", "trust"];

export function trustWorld(onWorld: (w: TrustWorld) => void, worlds: TrustWorld[] = []): () => Promise<TransportOptions> {
  let base: NotifyWorld | undefined;
  let trust: TrustParts | undefined;
  const start = withTrust(
    notifyWorld((w) => (base = w), []),
    () => base!,
    (p) => (trust = p),
  );
  return async () => {
    const o = await start();
    const w: TrustWorld = { ...base!, ...trust! };
    worlds.push(w);
    onWorld(w);
    return o;
  };
}

export async function drain(w: TrustWorld, host: Host): Promise<void> {
  await drainNotify(w, host);
  await settleTrust(w, host);
  await drainNotify(w, host);
  await settleTrust(w, host);
  await drainGate(w);
}
