import "server-only";

import { WorkService } from "@skilient/contracts/work/v1/work_pb";
import { svc } from "./server";

/** The work service bound to this request (lib/services/server.ts). */
export const work = () => svc(WorkService);
