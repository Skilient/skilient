import "server-only";

import { PeopleService } from "@skilient/contracts/people/v1/people_pb";
import { callIdentity, svc } from "./server";
import { bind } from "./transport";

/** The people service bound to this request (lib/services/server.ts). */
export const people = () => svc(PeopleService);

/** The people service bound only to this request id, with no viewer token (signed-out public reads). */
export async function peoplePublic() {
  const { requestId } = await callIdentity();
  return bind(PeopleService, { requestId });
}
