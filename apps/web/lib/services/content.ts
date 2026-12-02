import "server-only";

import { ContentService } from "@skilient/contracts/content/v1/content_pb";
import { svc } from "./server";

/** The content service bound to this request. */
export const content = () => svc(ContentService);
