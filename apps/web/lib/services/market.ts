import "server-only";

import { MarketService } from "@skilient/contracts/market/v1/market_pb";
import { svc } from "./server";

/** The market service bound to this request. */
export const market = () => svc(MarketService);
