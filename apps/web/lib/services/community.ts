import "server-only";

import { CommunityService } from "@skilient/contracts/community/v1/community_pb";
import { svc } from "./server";

/** The community service bound to this request (lib/services/server.ts). */
export const community = () => svc(CommunityService);
