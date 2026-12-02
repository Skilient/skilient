/**
 * Every paid server action and the entitlement it needs (PRD 4b.4; services/billing/src/domain/registry.ts). Each
 * owning service checks its copy of the key (or spends metered credits through billing) and refuses with PT402
 * (`payment_required`, which opens the upgrade sheet); `rpcAction({ entitlement })` marks the action here so
 * tests/unit/billing-registry.test.ts fails the build when a paid write in web is missing from this list.
 */
export interface PaidAction {
  /** The log name passed to actionContext (also the registry id). */
  name: string;
  /** Module and export, for the tests. */
  module: "uni" | "cv" | "contact-requests" | "shortlists" | "saved-searches" | "competitions" | "recruiter-api";
  exportName: string;
  /** The service method the action calls (null for the CV refresh, which goes through credentials' issueCv). */
  method: string | null;
  key: string;
  subject: "user" | "org" | "university";
}

export const PAID_ACTIONS: readonly PaidAction[] = [
  { name: "recruit.create_shortlist", module: "shortlists", exportName: "createShortlist", method: "createShortlist", key: "recruit.shortlists", subject: "org" },
  { name: "recruit.rename_shortlist", module: "shortlists", exportName: "renameShortlist", method: "renameShortlist", key: "recruit.shortlists", subject: "org" },
  { name: "recruit.shortlist_add", module: "shortlists", exportName: "addToShortlist", method: "addToShortlist", key: "recruit.shortlists", subject: "org" },
  { name: "recruit.shortlist_reorder", module: "shortlists", exportName: "reorderShortlist", method: "reorderShortlist", key: "recruit.shortlists", subject: "org" },
  { name: "recruit.add_note", module: "shortlists", exportName: "addNote", method: "addNote", key: "recruit.shortlists", subject: "org" },
  { name: "recruit.send_contact", module: "contact-requests", exportName: "sendContactRequest", method: "sendContactRequest", key: "contact.credits", subject: "org" },
  { name: "recruit.save_search", module: "saved-searches", exportName: "saveSearch", method: "saveSearch", key: "recruit.saved_searches", subject: "org" },
  { name: "recruit.save_competition", module: "competitions", exportName: "saveCompetition", method: "saveCompetition", key: "competitions.run", subject: "org" },
  { name: "recruit.create_token", module: "recruiter-api", exportName: "createApiToken", method: "createApiToken", key: "api.access", subject: "org" },
  { name: "recruit.create_webhook", module: "recruiter-api", exportName: "createWebhook", method: "createWebhook", key: "api.access", subject: "org" },
  { name: "uni.hackathon", module: "uni", exportName: "saveHackathon", method: "saveHackathon", key: "uni.hackathons", subject: "university" },
  { name: "uni.fair", module: "uni", exportName: "saveFair", method: "saveJobFair", key: "uni.job_fairs", subject: "university" },
  { name: "cv.refresh", module: "cv", exportName: "refreshCv", method: null, key: "cv.refresh_on_demand", subject: "user" },
];

/**
 * Service methods that check an entitlement but are reached by an action that isn't itself paid: reads that
 * answer "locked" for free plans, and writes whose paid part is checked elsewhere. Each says why.
 */
export const ENTITLEMENT_CHECKED_BUT_FREE: Record<string, string> = {
  publishJob: "Explore includes one live post; the slot limit is a count, not a paid feature",
  inviteOrgMember: "seats are a count on every plan, Explore included",
  reopenPausedJob: "slot count on every plan",
};
