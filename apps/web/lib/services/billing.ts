import "server-only";

import { BillingService } from "@skilient/contracts/billing/v1/billing_pb";
import { svc } from "./server";

/** The billing service bound to this request. */
export const billing = () => svc(BillingService);
