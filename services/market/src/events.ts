import { COPY_EVENTS } from "./store/consumers";

/**
 * What market publishes and handles. Every type is listed in packages/contracts/events.json, and
 * tools/lint/test/events.test.ts keeps the two in step with the code.
 */
export const events = {
  publishes: [
    "org.member_changed",
    "org.status_changed",
    "badge.count_changed",
    "university_seat.changed",
    "university_hide.changed",
    "user.deletion_confirmed",
    "audit.recorded",
    "market.notice",
    "market.notice_batch",
    "market_file.released",
    "application.moved",
    "hire.recorded",
    "contact.changed",
    "competition.awarded",
  ],
  handles: [...COPY_EVENTS],
} as const;
