import "server-only";

import { CredentialsService } from "@skilient/contracts/credentials/v1/credentials_pb";
import { svc } from "./server";

/** The credentials service bound to this request (lib/services/server.ts). */
export const credentials = () => svc(CredentialsService);
