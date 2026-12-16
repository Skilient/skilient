import { refuse, type Refusal, type RefusalKind } from "@skilient/platform";

/**
 * Every refusal billing gives: a short reason (sent in x-refusal), its kind (the Connect code), today's wording (for
 * web, which shows the user the message; W13), and the SQLSTATE the current stack raised for it (for the golden
 * replays). Generated from the stack's raise statements in the functions billing replaces and the access checks they
 * call (`require_org`, `require_uni`, `require_user`, `require_accounts`, `require_super_admin`), each named after its
 * wording and commented with the functions that raised it; the last few are billing's own (gateways, web). A paid
 * feature the subject lacks keeps the stack's SQLSTATE PT402, so web still opens the upgrade sheet. No user content in
 * any reason. Wording with a value in it carries the values in x-refusal-values.
 */
export const REFUSALS = {
  a_licence_can_be_renewed_in_its_last: { kind: "precondition", text: "a licence can be renewed in its last 60 days", sqlstate: "55000" }, // ops_issue_licence
  a_plan_keeps_the_currencies_it_has_staff: { kind: "invalid_input", text: "a plan keeps the currencies it has (staff-applied plans have no price)", sqlstate: "22023" }, // ops_set_plan_price
  accounts_staff_only_with_two_factor_on: { kind: "not_allowed", text: "accounts staff only, with two-factor on", sqlstate: "42501" }, // require_accounts
  add_ons_only_top_up_limits: { kind: "invalid_input", text: "add-ons only top up limits", sqlstate: "22023" }, // check_grant
  add_your_organisation_s_province_first_it_decide: { kind: "precondition", text: "add your organisation's province first (it decides the sales tax on the invoice)", sqlstate: "55000" }, // create_add_on_checkout, create_checkout
  an_issued_invoice_can_t_change_issue_a: { kind: "not_allowed", text: "an issued invoice can't change; issue a credit note", sqlstate: "42501" }, // invoice_immutable
  buy_between_and_credits: { kind: "invalid_input", text: "buy between % and % credits", sqlstate: "22023" }, // create_add_on_checkout
  checkout_not_found: { kind: "not_found", text: "checkout not found", sqlstate: "P0002" }, // checkout_session
  choose_a_metered_entitlement_and_a_count: { kind: "invalid_input", text: "choose a metered entitlement and a count", sqlstate: "22023" }, // ops_quota_override
  choose_a_province: { kind: "invalid_input", text: "choose a province", sqlstate: "22023" }, // save_billing_details
  choose_basic_growth_or_campus: { kind: "invalid_input", text: "choose Basic, Growth or Campus", sqlstate: "22023" }, // ops_issue_licence, request_licence
  choose_people_on_your_team: { kind: "invalid_input", text: "choose people on your team", sqlstate: "22023" }, // choose_seats
  comp_plans_last_1_to_36_months: { kind: "invalid_input", text: "comp plans last 1 to 36 months", sqlstate: "22023" }, // ops_comp_plan
  disputes_are_open_for_14_days_after_the: { kind: "precondition", text: "disputes are open for 14 days after the hire", sqlstate: "55000" }, // dispute_hire_fee
  downgrades_take_effect_at_renewal_choose_it_unde: { kind: "precondition", text: "downgrades take effect at renewal; choose it under \"Change plan\"", sqlstate: "55000" }, // create_checkout
  enter_a_rate_between_0_and_0_5: { kind: "invalid_input", text: "enter a rate between 0 and 0.5 (50 per cent), effective from this month on", sqlstate: "22023" }, // ops_set_tax_rate
  enter_the_bank_reference: { kind: "invalid_input", text: "enter the bank reference", sqlstate: "22023" }, // ops_mark_invoice_paid
  enter_the_university_s_purchase_order_number: { kind: "invalid_input", text: "enter the university's purchase order number", sqlstate: "22023" }, // ops_issue_licence
  entitlement_belongs_to_a_subject: { kind: "invalid_input", text: "entitlement % belongs to a % subject", sqlstate: "22023" }, // check_grant
  fee_not_found: { kind: "not_found", text: "fee not found", sqlstate: "P0002" }, // dispute_hire_fee, ops_resolve_hire_fee
  finish_onboarding_first: { kind: "not_allowed", text: "finish onboarding first", sqlstate: "42501" }, // require_user
  give_a_reason: { kind: "invalid_input", text: "give a reason", sqlstate: "22023" }, // ops_end_subscription, ops_resolve_hire_fee, ops_revoke_grant, ops_void_invoice
  give_a_reason_3_to_2_000_characters: { kind: "invalid_input", text: "give a reason (3 to 2,000 characters)", sqlstate: "22023" }, // billing_audit
  give_a_reason_3_to_500_characters: { kind: "invalid_input", text: "give a reason (3 to 500 characters)", sqlstate: "22023" }, // ops_set_plan_price
  grant_not_found: { kind: "not_found", text: "grant not found", sqlstate: "P0002" }, // ops_revoke_grant
  grants_need_an_expiry_within_three_years: { kind: "invalid_input", text: "grants need an expiry within three years", sqlstate: "22023" }, // ops_grant
  invalid_amount: { kind: "invalid_input", text: "invalid amount", sqlstate: "22023" }, // consume_quota
  invalid_checkout_key: { kind: "invalid_input", text: "invalid checkout key", sqlstate: "22023" }, // open_session
  invalid_rate_limit: { kind: "invalid_input", text: "invalid rate limit", sqlstate: "22023" }, // rate_limit
  invoice_not_found: { kind: "not_found", text: "invoice not found", sqlstate: "P0002" }, // create_invoice_checkout, invoice_document, ops_mark_invoice_paid, void_invoice
  invoices_are_never_deleted_void_them_with_a: { kind: "not_allowed", text: "invoices are never deleted; void them with a credit note", sqlstate: "42501" }, // invoice_immutable
  keep_at_least_one_admin: { kind: "invalid_input", text: "keep at least one admin", sqlstate: "22023" }, // choose_seats
  keep_the_note_under_1_000_characters: { kind: "invalid_input", text: "keep the note under 1,000 characters", sqlstate: "22023" }, // request_licence
  no_running_subscription: { kind: "not_found", text: "no running subscription", sqlstate: "P0002" }, // ops_end_subscription
  not_found: { kind: "not_found", text: "not found", sqlstate: "P0002" }, // ops_billing_subject, ops_comp_plan, ops_grant
  not_included_in_your_plan: { kind: "precondition", text: "%: not included in your plan", sqlstate: "PT402" }, // require_entitlement
  not_signed_in: { kind: "not_allowed", text: "not signed in", sqlstate: "42501" }, // my_subject, require_org, require_uni, require_user
  nothing_changed: { kind: "invalid_input", text: "nothing changed", sqlstate: "22023" }, // ops_set_plan_price
  nothing_to_pay: { kind: "precondition", text: "nothing to pay", sqlstate: "55000" }, // open_session
  only_a_live_post_of_yours_can_be: { kind: "not_found", text: "only a live post of yours can be sponsored", sqlstate: "P0002" }, // create_add_on_checkout
  only_a_past_due_subscription_has_a_grace: { kind: "precondition", text: "only a past-due subscription has a grace period", sqlstate: "55000" }, // ops_simulate
  only_a_past_due_subscription_retries: { kind: "precondition", text: "only a past-due subscription retries", sqlstate: "55000" }, // ops_simulate
  only_a_running_subscription_can_renew: { kind: "precondition", text: "only a running subscription can renew", sqlstate: "55000" }, // ops_simulate
  only_an_unpaid_invoice_can_be_voided_refund: { kind: "precondition", text: "only an unpaid invoice can be voided; refund a paid one", sqlstate: "55000" }, // void_invoice
  pay_the_overdue_hiring_fee_invoice_before_sendin: { kind: "precondition", text: "pay the overdue hiring-fee invoice before sending new contact requests", sqlstate: "PT402" }, // consume_quota
  payment_not_found: { kind: "not_found", text: "payment not found", sqlstate: "P0002" }, // ops_refund
  prices_must_be_above_zero: { kind: "invalid_input", text: "prices must be above zero", sqlstate: "22023" }, // ops_set_plan_price
  rate_limited: { kind: "too_many", text: "rate limited", sqlstate: "54000" }, // open_session, request_licence
  refund_between_1_and: { kind: "invalid_input", text: "refund between 1 and % %", sqlstate: "22023" }, // ops_refund
  resolve_an_open_fee_to_paid_void_or: { kind: "invalid_input", text: "resolve an open fee to paid, void or waived", sqlstate: "22023" }, // ops_resolve_hire_fee
  say_what_happened_10_to_1_000_characters: { kind: "invalid_input", text: "say what happened (10 to 1,000 characters)", sqlstate: "22023" }, // dispute_hire_fee
  shortlists_and_private_notes_come_with_starter_a: { kind: "precondition", text: "shortlists and private notes come with Starter and above", sqlstate: "PT402" }, // require_org_entitled
  staff_only_with_two_factor_on: { kind: "not_allowed", text: "staff only, with two-factor on", sqlstate: "42501" }, // require_any_staff
  student_pro_is_for_students: { kind: "not_allowed", text: "Student Pro is for students", sqlstate: "42501" }, // create_checkout
  students_have_no_invoice_details: { kind: "invalid_input", text: "students have no invoice details", sqlstate: "22023" }, // save_billing_details
  subscription_not_found: { kind: "not_found", text: "subscription not found", sqlstate: "P0002" }, // ops_simulate
  super_admins_only_with_two_factor_on: { kind: "not_allowed", text: "super admins only, with two-factor on", sqlstate: "42501" }, // require_super_admin
  task_not_found: { kind: "not_found", text: "task not found", sqlstate: "P0002" }, // ops_close_task
  test_tools_only_work_on_test_subscriptions: { kind: "not_allowed", text: "test tools only work on test subscriptions", sqlstate: "42501" }, // ops_simulate
  that_bank_reference_is_already_recorded: { kind: "conflict", text: "that bank reference is already recorded", sqlstate: "23505" }, // ops_mark_invoice_paid
  that_payment_option_isn_t_available: { kind: "invalid_input", text: "that payment option isn't available", sqlstate: "22023" }, // create_add_on_checkout, create_checkout
  that_payment_option_isn_t_available_for_this: { kind: "invalid_input", text: "that payment option isn't available for this invoice", sqlstate: "22023" }, // create_invoice_checkout
  that_plan_has_no_price: { kind: "invalid_input", text: "that plan has no % price", sqlstate: "22023" }, // create_checkout, schedule_plan_change
  that_plan_isn_t_available_here: { kind: "not_found", text: "that plan isn't available here", sqlstate: "P0002" }, // create_checkout, schedule_plan_change
  that_plan_isn_t_for_this_kind_of: { kind: "invalid_input", text: "that plan isn't for this kind of account", sqlstate: "22023" }, // ops_comp_plan
  that_post_is_already_sponsored: { kind: "conflict", text: "that post is already sponsored", sqlstate: "23505" }, // create_add_on_checkout
  that_post_isn_t_paused: { kind: "not_found", text: "that post isn't paused", sqlstate: "P0002" }, // reopen_paused_job
  that_value_doesn_t_fit_entitlement: { kind: "invalid_input", text: "that value doesn't fit entitlement %", sqlstate: "22023" }, // check_grant
  the_trial_is_for_students: { kind: "not_allowed", text: "the trial is for students", sqlstate: "42501" }, // start_trial
  the_university_needs_a_verified_owner_first: { kind: "precondition", text: "the university needs a verified owner first", sqlstate: "55000" }, // ops_issue_licence
  there_s_no_paid_plan_to_change: { kind: "not_found", text: "there's no paid plan to change", sqlstate: "P0002" }, // schedule_plan_change
  there_s_no_plan_you_can_cancel_here: { kind: "not_found", text: "there's no plan you can cancel here", sqlstate: "P0002" }, // cancel_subscription
  this_account_already_has_a_plan_let_it: { kind: "precondition", text: "this account already has a plan; let it end or change it first", sqlstate: "55000" }, // ops_comp_plan
  this_fee_can_t_be_disputed_now: { kind: "precondition", text: "this fee can't be disputed now", sqlstate: "55000" }, // dispute_hire_fee
  this_invoice_is_already: { kind: "precondition", text: "this invoice is already %", sqlstate: "55000" }, // create_invoice_checkout, ops_mark_invoice_paid
  this_isn_t_included_in_any_plan: { kind: "precondition", text: "this isn't included in any plan", sqlstate: "PT402" }, // require_entitlement
  this_isn_t_included_in_your_plan: { kind: "precondition", text: "this isn't included in your plan", sqlstate: "PT402" }, // consume_quota
  turn_on_two_factor_sign_in_to_pay: { kind: "not_allowed", text: "turn on two-factor sign-in to pay for your organisation", sqlstate: "42501" }, // checkout_session
  turn_on_two_factor_sign_in_to_use: { kind: "not_allowed", text: "turn on two-factor sign-in to use the recruiter portal", sqlstate: "42501" }, // require_org
  turn_on_two_factor_sign_in_to_use_require_uni: { kind: "not_allowed", text: "turn on two-factor sign-in to use the university portal", sqlstate: "42501" }, // require_uni
  unknown_add_on: { kind: "invalid_input", text: "unknown add-on", sqlstate: "22023" }, // create_add_on_checkout
  unknown_entitlement_for_this_kind_of_account: { kind: "invalid_input", text: "unknown entitlement for this kind of account", sqlstate: "22023" }, // ops_grant
  unknown_plan: { kind: "not_found", text: "unknown plan", sqlstate: "P0002" }, // ops_set_plan_price
  unknown_subject: { kind: "invalid_input", text: "unknown subject", sqlstate: "22023" }, // billing_subject_of_caller, my_entitlements, ops_billing_subject
  unknown_test_action: { kind: "invalid_input", text: "unknown test action", sqlstate: "22023" }, // ops_simulate
  upgrades_are_paid_now_at_checkout: { kind: "precondition", text: "upgrades are paid now at checkout", sqlstate: "55000" }, // schedule_plan_change
  you_already_have_a_plan: { kind: "conflict", text: "you already have a plan", sqlstate: "23505" }, // start_trial
  you_already_have_student_pro: { kind: "conflict", text: "you already have Student Pro", sqlstate: "23505" }, // start_trial
  you_don_t_have_access_to_this_organisation: { kind: "not_allowed", text: "you don't have access to this organisation area", sqlstate: "42501" }, // require_org
  you_don_t_have_access_to_this_part: { kind: "not_allowed", text: "you don't have access to this part of the university portal", sqlstate: "42501" }, // require_uni
  you_re_already_on_this_plan: { kind: "conflict", text: "you're already on this plan", sqlstate: "23505" }, // create_checkout
  you_ve_already_used_your_free_trial: { kind: "conflict", text: "you've already used your free trial", sqlstate: "23505" }, // start_trial
  you_ve_used_this_period_s_allowance: { kind: "precondition", text: "you've used this period's allowance", sqlstate: "PT402" }, // consume_quota
  your_organisation_isn_t_verified_yet: { kind: "not_allowed", text: "your organisation isn't verified yet", sqlstate: "42501" }, // require_entitlement, require_org
  your_organisation_needs_to_be_verified_before_it: { kind: "not_allowed", text: "your organisation needs to be verified before it can buy a plan", sqlstate: "42501" }, // create_checkout
  your_organisation_needs_to_be_verified_first: { kind: "not_allowed", text: "your organisation needs to be verified first", sqlstate: "42501" }, // create_add_on_checkout
  your_plan_s_live_posts_are_all_in: { kind: "precondition", text: "your plan's live posts are all in use; close one or upgrade", sqlstate: "PT402" }, // reopen_paused_job
  not_configured: { kind: "precondition", text: "payments aren't available yet", sqlstate: "55000" }, // billing (W12)
  simulated_refused: { kind: "not_allowed", text: "payments open soon", sqlstate: "42501" }, // billing (W12)
  gateway_error: { kind: "precondition", text: "the payment page didn't open", sqlstate: "55000" }, // billing (W12)
  pro_is_free_during_beta: { kind: "precondition", text: "Pro plans available for free during beta phase", sqlstate: "55000" }, // billing (beta, 2026-12-02)
  invalid_input: { kind: "invalid_input", text: "invalid input", sqlstate: "22023" }, // billing (W12)
  unknown_gateway: { kind: "not_found", text: "unknown gateway", sqlstate: "P0002" }, // billing (W12)
  payout_account_not_found: { kind: "not_found", text: "payout account not found", sqlstate: "P0002" }, // paid tickets (3b)
  payout_account_paused: { kind: "precondition", text: "payouts for this host are paused", sqlstate: "55000" }, // paid tickets (3b)
  second_officer_required: { kind: "not_allowed", text: "a second society officer must confirm these payout details", sqlstate: "42501" }, // paid tickets (3b)
  checkout_expired: { kind: "precondition", text: "this ticket checkout has expired", sqlstate: "55000" }, // paid tickets (3b)
  payout_batch_not_found: { kind: "not_found", text: "payout batch not found", sqlstate: "P0002" }, // paid tickets (3b)
} as const satisfies Record<string, { kind: RefusalKind; text: string; sqlstate: string }>;

export type RefusalReason = keyof typeof REFUSALS;

/** A typed refusal with billing's reason code. */
export function refused(reason: RefusalReason): Refusal {
  return refuse(REFUSALS[reason].kind, reason);
}

/** A refusal whose wording carries values (amounts, statuses, a key's label). */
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

/** Whether a reason is a paid feature the subject lacks (web's upgrade sheet). */
export const isPaymentRequired = (reason: string | null): boolean => Boolean(reason && reason in REFUSALS && REFUSALS[reason as RefusalReason].sqlstate === "PT402");
