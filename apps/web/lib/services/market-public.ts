import "server-only";

import { MarketService } from "@skilient/contracts/market/v1/market_pb";
import { bind } from "./transport";

/** Market for a signed-out visitor: no cookies read, so a page that only shows a public document stays static-friendly. */
export const marketPublic = () => bind(MarketService, {});
