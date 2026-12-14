import "server-only";

import { CommunityService } from "@skilient/contracts/community/v1/community_pb";
import { callIdentity, svc } from "./server";
import { bind } from "./transport";

/** The community service bound to this request (lib/services/server.ts). */
export const community = () => svc(CommunityService);

/** The community service bound only to this request id, with no viewer token (signed-out visitors and guests). */
export async function communityPublic() {
  const { requestId } = await callIdentity();
  return bind(CommunityService, { requestId });
}
