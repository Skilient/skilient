import "server-only";

import { RankingService } from "@skilient/contracts/ranking/v1/ranking_pb";
import { svc } from "./server";

/** The ranking service bound to this request (lib/services/server.ts). */
export const ranking = () => svc(RankingService);
