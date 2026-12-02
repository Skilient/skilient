import "server-only";

import { TrustService } from "@skilient/contracts/trust/v1/trust_pb";
import { svc } from "./server";

/** The trust service bound to this request. */
export const trust = () => svc(TrustService);
