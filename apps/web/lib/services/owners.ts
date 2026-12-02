import "server-only";

import { CommunityService } from "@skilient/contracts/community/v1/community_pb";
import { CredentialsService } from "@skilient/contracts/credentials/v1/credentials_pb";
import { RankingService } from "@skilient/contracts/ranking/v1/ranking_pb";
import { WorkService } from "@skilient/contracts/work/v1/work_pb";
import { svc } from "./server";

/**
 * The other owners' staff methods, for the /ops pages (slice D): the evidence queues of work, ranking's flags and
 * exam periods, community's societies queue and credentials' records. Each service checks the staff role and the
 * two-factor level itself.
 */
export const work = () => svc(WorkService);
export const ranking = () => svc(RankingService);
export const community = () => svc(CommunityService);
export const credentials = () => svc(CredentialsService);
