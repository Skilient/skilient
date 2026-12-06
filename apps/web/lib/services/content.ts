import "server-only";

import { ContentService } from "@skilient/contracts/content/v1/content_pb";
import { callIdentity, svc } from "./server";
import { bind } from "./transport";

/** The content service bound to this request (carries the viewer's session token when present). */
export const content = () => svc(ContentService);

/** The content service bound only to this request id, with no viewer token (signed-out public reads). */
export async function contentPublic() {
  const { requestId } = await callIdentity();
  return bind(ContentService, { requestId });
}
