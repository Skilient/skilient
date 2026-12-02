import "server-only";

import { IdentityService } from "@skilient/contracts/identity/v1/identity_pb";
import { svc } from "./server";

/** The identity service bound to this request (lib/services/server.ts). */
export const identity = () => svc(IdentityService);
