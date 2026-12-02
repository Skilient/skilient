import "server-only";

import { BillingService } from "@skilient/contracts/billing/v1/billing_pb";
import { bind } from "./transport";

/** Billing for a signed-out visitor (public plans and prices): no cookies read. */
export const billingPublic = () => bind(BillingService, {});
