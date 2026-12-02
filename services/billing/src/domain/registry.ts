/**
 * Every paid action and the entitlement it needs (PRD 4b.4; web's lib/billing/registry.ts on the stack). The service
 * that owns each action checks its copy of the key (market, credentials) or, for metered keys, spends it through
 * billing's ConsumeQuota; test/unit/registry.test.ts keeps the rule that every paid action names a key in billing's
 * registry (canonical or alias) of the right subject.
 */
export interface PaidAction {
  name: string;
  /** The service whose method runs the action. */
  owner: "market" | "credentials";
  method: string;
  key: string;
  subject: "user" | "org" | "university";
}

export const PAID_ACTIONS: readonly PaidAction[] = [
  { name: "recruit.create_shortlist", owner: "market", method: "createShortlist", key: "recruit.shortlists", subject: "org" },
  { name: "recruit.rename_shortlist", owner: "market", method: "renameShortlist", key: "recruit.shortlists", subject: "org" },
  { name: "recruit.shortlist_add", owner: "market", method: "addToShortlist", key: "recruit.shortlists", subject: "org" },
  { name: "recruit.shortlist_reorder", owner: "market", method: "reorderShortlist", key: "recruit.shortlists", subject: "org" },
  { name: "recruit.add_note", owner: "market", method: "addNote", key: "recruit.shortlists", subject: "org" },
  { name: "recruit.send_contact", owner: "market", method: "sendContactRequest", key: "contact.credits", subject: "org" },
  { name: "recruit.save_search", owner: "market", method: "saveSearch", key: "recruit.saved_searches", subject: "org" },
  { name: "recruit.save_competition", owner: "market", method: "saveCompetition", key: "competitions.run", subject: "org" },
  { name: "recruit.create_token", owner: "market", method: "createApiToken", key: "api.access", subject: "org" },
  { name: "recruit.create_webhook", owner: "market", method: "createWebhook", key: "api.access", subject: "org" },
  { name: "uni.hackathon", owner: "market", method: "saveHackathon", key: "uni.hackathons", subject: "university" },
  { name: "uni.fair", owner: "market", method: "saveJobFair", key: "uni.job_fairs", subject: "university" },
  { name: "cv.refresh", owner: "credentials", method: "refreshCv", key: "cv.refresh_on_demand", subject: "user" },
];

/** Methods that check an entitlement but aren't paid themselves (counts on every plan), and why. */
export const ENTITLEMENT_CHECKED_BUT_FREE: Record<string, string> = {
  publishJob: "Explore includes one live post; the slot limit is a count, not a paid feature",
  inviteOrgMember: "seats are a count on every plan, Explore included",
};

/** What the billing pages say while the beta gives Student Pro free (decision 2026-12-02). */
export const BETA_MESSAGE = "Pro plans available for free during beta phase";
