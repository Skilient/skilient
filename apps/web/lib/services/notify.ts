import "server-only";

import { NotifyService } from "@skilient/contracts/notify/v1/notify_pb";
import { svc } from "./server";

/** The notify service bound to this request. */
export const notify = () => svc(NotifyService);
