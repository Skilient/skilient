import "server-only";

import { MessagingService } from "@skilient/contracts/messaging/v1/messaging_pb";
import { svc } from "./server";

/** The messaging service bound to this request. */
export const messaging = () => svc(MessagingService);
