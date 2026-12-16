import { COPY_EVENTS } from "./store/consumers";

/**
 * What billing publishes and handles. Every type is listed in packages/contracts/events.json, and
 * tools/lint/test/events.test.ts keeps the two in step with the code.
 */
export const events = {
  publishes: ["entitlement.changed", "billing.notice", "subscription.changed", "audit.recorded", "user.deletion_confirmed", "job.sponsored", "ticket.paid", "ticket.refunded"],
  handles: [...COPY_EVENTS],
} as const;
