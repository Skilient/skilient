import "server-only";

import { MarketService } from "@skilient/contracts/market/v1/market_pb";
import { svc } from "./server";

/** The market service bound to this request. */
export const market = () => svc(MarketService);

/** A market method that answers with a `json` document (the stack's jsonb shape), parsed. */
export async function marketDoc<T>(call: (m: Awaited<ReturnType<typeof market>>) => Promise<{ json: string }>): Promise<T> {
  return JSON.parse((await call(await market())).json || "null") as T;
}
