import { ANALYTICS_TYPES, COPY_EVENTS, DISPUTE_EVENTS } from "./store/consumers";

/**
 * What trust publishes and handles. Every type is listed in packages/contracts/events.json, and
 * tools/lint/test/events.test.ts keeps the two in step with the code.
 */
export const events = {
  publishes: [
    "user.deletion_confirmed",
    "config.changed",
    "config.portals_changed",
    "moderation.removed",
    "moderation.restored",
    "post.reports_changed",
    "case.resolved",
    "case.overturned",
    "sanction.changed",
    "appeal.decided",
    "appeal.overturned",
    "view_as.started",
    "feedback.updated",
    "feedback_file.released",
  ],
  handles: [...COPY_EVENTS, ...DISPUTE_EVENTS, ...ANALYTICS_TYPES],
} as const;
