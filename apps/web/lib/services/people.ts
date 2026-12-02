import "server-only";

import { PeopleService } from "@skilient/contracts/people/v1/people_pb";
import { svc } from "./server";

/** The people service bound to this request (lib/services/server.ts). */
export const people = () => svc(PeopleService);
