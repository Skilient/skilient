import { refuse, type Refusal, type RefusalKind } from "@skilient/platform";

/**
 * Every refusal trust gives: a short reason (sent in x-refusal), its kind (the Connect code), today's wording (for
 * web, which shows it; W13) and the SQLSTATE the stack raised (for the golden replays). `%` marks a value carried in
 * x-refusal-values. No user content in any reason.
 */
export const REFUSALS = {
  not_signed_in: { kind: "not_signed_in", text: "sign in first", sqlstate: "42501" },
  invalid_input: { kind: "invalid_input", text: "invalid input", sqlstate: "22023" },
  moderators_only: { kind: "not_allowed", text: "moderators only, with two-factor on", sqlstate: "42501" },
  staff_only: { kind: "not_allowed", text: "staff only, with two-factor on", sqlstate: "42501" },
  super_admins_only: { kind: "not_allowed", text: "super admins only, with two-factor on", sqlstate: "42501" },
  accounts_only: { kind: "not_allowed", text: "accounts staff only, with two-factor on", sqlstate: "42501" },
  // Reports and cases
  choose_reason: { kind: "invalid_input", text: "choose a reason", sqlstate: "22023" },
  detail_too_long: { kind: "invalid_input", text: "details are up to 500 characters", sqlstate: "23514" },
  not_reportable: { kind: "not_found", text: "that isn't available to report", sqlstate: "P0002" },
  own_content: { kind: "invalid_input", text: "you can't report your own content", sqlstate: "22023" },
  too_many_messages: { kind: "invalid_input", text: "attach up to 10 earlier messages", sqlstate: "23514" },
  messages_with_message: { kind: "invalid_input", text: "earlier messages go with a message report", sqlstate: "22023" },
  bad_context: { kind: "invalid_input", text: "attach only earlier messages from the same chat", sqlstate: "22023" },
  already_reported: { kind: "conflict", text: "you've already reported this; we'll review it", sqlstate: "23505" },
  report_rate: { kind: "too_many", text: "wait a minute before sending another report", sqlstate: "54000" },
  case_closed: { kind: "precondition", text: "this case is closed", sqlstate: "55000" },
  case_already_closed: { kind: "precondition", text: "this case is already closed", sqlstate: "55000" },
  case_taken: { kind: "precondition", text: "someone else is working on this case", sqlstate: "55000" },
  case_not_claimed: { kind: "precondition", text: "you haven't claimed this case", sqlstate: "55000" },
  claim_case_first: { kind: "precondition", text: "claim the case first", sqlstate: "55000" },
  case_reason: { kind: "invalid_input", text: "give a reason", sqlstate: "23514" },
  choose_severity: { kind: "invalid_input", text: "choose a severity: low, medium or high", sqlstate: "22023" },
  remove_profile_venture: { kind: "invalid_input", text: 'use "clear bio and photo" for a profile or "unlist" for a venture', sqlstate: "22023" },
  clear_profile_only: { kind: "invalid_input", text: "only a profile's bio and photo can be cleared", sqlstate: "22023" },
  unlist_venture_only: { kind: "invalid_input", text: "only a venture can be unlisted", sqlstate: "22023" },
  nobody_to_warn: { kind: "invalid_input", text: "there's no one to warn", sqlstate: "22023" },
  unknown_action: { kind: "invalid_input", text: "choose dismiss, remove, clear, unlist or warn", sqlstate: "22023" },
  // Sanctions
  give_reason: { kind: "invalid_input", text: "give a reason", sqlstate: "22023" },
  choose_kind: { kind: "invalid_input", text: "choose warn, suspend or ban", sqlstate: "22023" },
  self_sanction: { kind: "not_allowed", text: "you can't sanction your own account", sqlstate: "42501" },
  account_not_found: { kind: "not_found", text: "account not found", sqlstate: "P0002" },
  warn_no_end: { kind: "invalid_input", text: "a warning has no end date", sqlstate: "22023" },
  suspend_end: { kind: "invalid_input", text: "choose when the suspension ends", sqlstate: "22023" },
  suspend_limit: { kind: "not_allowed", text: "moderators can suspend for at most 7 days", sqlstate: "42501" },
  ban_super: { kind: "not_allowed", text: "only a super admin can ban an account", sqlstate: "42501" },
  ban_end: { kind: "invalid_input", text: "the ban must end in the future, or leave the end empty for a permanent ban", sqlstate: "22023" },
  case_not_owner: { kind: "invalid_input", text: "that report case isn't about this account", sqlstate: "22023" },
  already_restricted: { kind: "precondition", text: "this account already has an active %; lift it first", sqlstate: "55000" },
  sanction_not_found: { kind: "not_found", text: "sanction not found", sqlstate: "P0002" },
  lift_role: { kind: "not_allowed", text: "your role can't lift this sanction", sqlstate: "42501" },
  sanction_ended: { kind: "precondition", text: "this sanction has already ended", sqlstate: "55000" },
  already_lifted: { kind: "precondition", text: "that sanction was already lifted", sqlstate: "55000" },
  sanctions_role: { kind: "not_allowed", text: "moderators and accounts staff only", sqlstate: "42501" },
  choose_org_kind: { kind: "invalid_input", text: "choose suspend or throttle", sqlstate: "22023" },
  // Appeals
  appeal_body: { kind: "invalid_input", text: "explain your appeal in 10 to 2,000 characters", sqlstate: "22023" },
  bad_decision_type: { kind: "invalid_input", text: "this decision can't be appealed", sqlstate: "22023" },
  not_appealable: { kind: "not_found", text: "this decision can't be appealed", sqlstate: "P0002" },
  appeal_closed: { kind: "precondition", text: "appeals close 30 days after the decision", sqlstate: "55000" },
  already_appealed: { kind: "conflict", text: "this decision has already been appealed", sqlstate: "23505" },
  appeal_not_found: { kind: "not_found", text: "appeal not found", sqlstate: "P0002" },
  decider_role: { kind: "not_allowed", text: "your role can't decide this appeal", sqlstate: "42501" },
  original_decider: { kind: "not_allowed", text: "you made the original decision, so another staff member must decide this appeal", sqlstate: "42501" },
  appeal_final: { kind: "precondition", text: "this appeal was decided; the decision is final", sqlstate: "55000" },
  claim_appeal_first: { kind: "precondition", text: "claim the appeal first", sqlstate: "55000" },
  appeal_taken: { kind: "precondition", text: "someone else is deciding this appeal", sqlstate: "55000" },
  appeal_not_claimed: { kind: "precondition", text: "you haven't claimed this appeal", sqlstate: "55000" },
  choose_outcome: { kind: "invalid_input", text: "choose upheld or overturned", sqlstate: "22023" },
  // Feedback
  feedback_length: { kind: "invalid_input", text: "write 3 to 2,000 characters", sqlstate: "23514" },
  feedback_daily: { kind: "too_many", text: "you've sent 10 today; try again tomorrow", sqlstate: "54000" },
  screenshot_unavailable: { kind: "invalid_input", text: "that screenshot isn't available", sqlstate: "22023" },
  feedback_not_found: { kind: "not_found", text: "feedback not found", sqlstate: "P0002" },
  feedback_taken: { kind: "precondition", text: "someone else is handling this feedback", sqlstate: "55000" },
  feedback_not_claimed: { kind: "precondition", text: "you haven't claimed this feedback", sqlstate: "55000" },
  claim_feedback_first: { kind: "precondition", text: "claim this feedback first", sqlstate: "55000" },
  reply_length: { kind: "invalid_input", text: "replies are up to 2,000 characters", sqlstate: "23514" },
  nothing_changed: { kind: "precondition", text: "nothing changed", sqlstate: "55000" },
  // Config
  config_reason: { kind: "invalid_input", text: "give a reason (3 to 500 characters)", sqlstate: "22023" },
  unknown_setting: { kind: "not_found", text: "unknown setting", sqlstate: "P0002" },
  stale_version: { kind: "conflict", text: "someone saved a newer version (v%); reload and try again", sqlstate: "40001" },
  bad_shape: { kind: "invalid_input", text: "that value doesn't match the shape this setting needs: same keys, same types, no negative numbers", sqlstate: "22023" },
  config_unchanged: { kind: "invalid_input", text: "nothing changed", sqlstate: "22023" },
  // View-as
  view_reason: { kind: "invalid_input", text: "give a reason (the user reads it)", sqlstate: "22023" },
  view_self: { kind: "invalid_input", text: "you can't view your own account as a user here", sqlstate: "22023" },
  view_page: { kind: "invalid_input", text: "that page isn't available in view-as", sqlstate: "22023" },
  view_start_first: { kind: "not_allowed", text: "start a view first, with a reason", sqlstate: "42501" },
  // Signals
  bad_vitals: { kind: "invalid_input", text: "bad vitals", sqlstate: "22023" },
  bad_email_signal: { kind: "invalid_input", text: "invalid email signal", sqlstate: "22023" },
} as const satisfies Record<string, { kind: RefusalKind; text: string; sqlstate: string }>;

export type RefusalReason = keyof typeof REFUSALS;

/** A typed refusal with trust's reason code. */
export function refused(reason: RefusalReason): Refusal {
  return refuse(REFUSALS[reason].kind, reason);
}

/** A refusal whose wording carries values (a sanction kind, a version). */
export function refusedWith(reason: RefusalReason, ...values: (string | number)[]): Refusal {
  const r = refused(reason);
  r.metadata.set("x-refusal-values", JSON.stringify(values));
  return r;
}

/** Today's wording with the values filled in (web, and the golden replays). */
export function refusalText(reason: RefusalReason, values: readonly (string | number)[] = []): string {
  let i = 0;
  return REFUSALS[reason].text.replace(/%/g, () => String(values[i++] ?? "%"));
}
