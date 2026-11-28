# Trust: function tracking sheet (W10)

Date: 2026-11-28. Branch: `azure`. Source: `apps/web/supabase/migrations/` (`20260929070000_reports.sql`, `20261010000000_student_portal.sql` (feedback), `20261026000000_ops_shell.sql`, `20261027000000_sanctions_appeals.sql`, `20261028000000_users_view_as.sql`, `20261029000000_config_metrics.sql`, `20261030000000_ops_wrapup.sql`, `20261104000000_analytics.sql`, `20261105000000_alerts.sql`, and every later migration that adds a staff function, a `config_keys` row, a report target or an analytics call), each function at its latest definition on the local stack; the Edge Function logic in `supabase/functions/_shared/analytics/` and `analytics-worker`, and the alert watchdog.

The list was made by rule from the local stack's catalogue (`pg_proc`), not the migration text: every function in `public` or `private` named for reports, cases, sanctions, appeals, restrictions, staff checks, the audit log, the inbox, view-as, config, metrics, feedback, analytics or alerts (281). Each is in one of the five bins from "How each function is ported" in `docs/azure/prd.md`. Staff functions in these files that another service owns are listed at the end with their owner. Questions (Q1 to Q8) are in `docs/azure/trust-status.md`.

**Boundary.** Trust owns report cases, reports and copied chat context, sanctions (identity keeps its half: sessions, token version, the ban), appeals, its own audit log and the copy of every service's `audit.recorded`, feedback, the platform config (47 keys with their JSON schemas), service signals, web vitals, alert state, metrics series, and the analytics outbox. Staff roles, two-factor resets and the staff list are identity's (W1 built them, with web as caller; trust adds nothing). What was reported, and each queue in the inbox, is read from its owner in one batch call per owner.

## Edge Function logic replaced

| Source | What it did | Replaced by |
| --- | --- | --- |
| `_shared/analytics/worker.ts` `analyticsConfigFromEnv` | PostHog EU hosts only, project key shape | `src/domain/posthog.ts` `posthogConfig` (same rules; the key from Key Vault `trust-posthog`) |
| `_shared/analytics/worker.ts` `safeProps`, `toPostHogEvent` | flat safe properties only; `$geoip_disable` | `src/domain/posthog.ts` (verbatim) |
| `_shared/analytics/worker.ts` `runAnalyticsWorker` | read the pgmq outbox, drop muted and bad, one batch POST, give up after 5 tries | `src/store/analytics.ts` `drainAnalytics` (job `analytics-drain`, outbox table `trust.analytics_outbox`) |
| `_shared/analytics/worker.ts` `deletePerson` | PostHog bulk delete, retried hourly, never dropped | `src/domain/posthog.ts` `deletePerson`, the same drain |
| `analytics-worker/index.ts` | the Edge Function wrapper, woken by `wake-workers` | deleted: a job of trust's worker |
| `private.job_watchdog` and `alert_conditions` (cron `job-watchdog`) | conditions, alert state, emails through the notify queue | `src/domain/alerts.ts`, `src/store/alerts.ts` (schedule `job-watchdog`), notify's `QueueOpsAlert` |
| `app/api/webhooks/brevo` → `record_brevo_email_signal` | delivery and bounce counts | Azure Communication Services delivery reports through Event Grid to web, then `RecordEmailSignal` (W13 builds the route; `deploy/` holds the subscription) |

## Functions

| Function (latest definition) | Bin | Replaced by | Callers today |
| --- | --- | --- | --- |
| `private.active_restriction(p_user uuid)` | Trigger or internal helper | store/sanctions.ts activeRestriction (identity keeps its half for tokens) | sanctions, my_restriction |
| `private.alert_conditions()` | Trigger or internal helper | domain/alerts.ts and store/alerts.ts (platform.job_health, signals, vitals, database) | job_watchdog |
| `private.alert_limit(p_name text)` | Trigger or internal helper | alerts.limits from trust's config | alert_conditions |
| `private.analytics_agreement_accepted()` | Trigger or internal helper | the analytics consumer (domain/analytics.ts map; Q7 for sources no event carries yet) | trigger |
| `private.analytics_application()` | Trigger or internal helper | the analytics consumer (domain/analytics.ts map; Q7 for sources no event carries yet) | trigger |
| `private.analytics_chat_message()` | Trigger or internal helper | the analytics consumer (domain/analytics.ts map; Q7 for sources no event carries yet) | trigger |
| `private.analytics_comment()` | Trigger or internal helper | the analytics consumer (domain/analytics.ts map; Q7 for sources no event carries yet) | trigger |
| `private.analytics_contact_accepted()` | Trigger or internal helper | the analytics consumer (domain/analytics.ts map; Q7 for sources no event carries yet) | trigger |
| `private.analytics_contact_sent()` | Trigger or internal helper | the analytics consumer (domain/analytics.ts map; Q7 for sources no event carries yet) | trigger |
| `private.analytics_contribution()` | Trigger or internal helper | the analytics consumer (domain/analytics.ts map; Q7 for sources no event carries yet) | trigger |
| `private.analytics_cv_exported()` | Trigger or internal helper | the analytics consumer (domain/analytics.ts map; Q7 for sources no event carries yet) | trigger |
| `private.analytics_email_verified()` | Trigger or internal helper | the analytics consumer (domain/analytics.ts map; Q7 for sources no event carries yet) | trigger |
| `private.analytics_feedback()` | Trigger or internal helper | the analytics consumer (domain/analytics.ts map; Q7 for sources no event carries yet) | trigger |
| `private.analytics_first_l2()` | Trigger or internal helper | the analytics consumer (domain/analytics.ts map; Q7 for sources no event carries yet) | trigger |
| `private.analytics_forget_user()` | Trigger or internal helper | user.deleted: delete_person | trigger on auth.users |
| `private.analytics_github_connected()` | Trigger or internal helper | the analytics consumer (domain/analytics.ts map; Q7 for sources no event carries yet) | trigger |
| `private.analytics_hire()` | Trigger or internal helper | the analytics consumer (domain/analytics.ts map; Q7 for sources no event carries yet) | trigger |
| `private.analytics_onboarding()` | Trigger or internal helper | the analytics consumer (domain/analytics.ts map; Q7 for sources no event carries yet) | trigger |
| `private.analytics_post()` | Trigger or internal helper | the analytics consumer (domain/analytics.ts map; Q7 for sources no event carries yet) | trigger |
| `private.analytics_profile_changed()` | Trigger or internal helper | the analytics consumer (domain/analytics.ts map; Q7 for sources no event carries yet) | trigger |
| `private.analytics_profile_created()` | Trigger or internal helper | the analytics consumer (domain/analytics.ts map; Q7 for sources no event carries yet) | trigger |
| `private.analytics_subscription()` | Trigger or internal helper | the analytics consumer (domain/analytics.ts map; Q7 for sources no event carries yet) | trigger |
| `private.analytics_survey()` | Trigger or internal helper | the analytics consumer (domain/analytics.ts map; Q7 for sources no event carries yet) | trigger |
| `private.analytics_tier()` | Trigger or internal helper | the analytics consumer (domain/analytics.ts map; Q7 for sources no event carries yet) | trigger |
| `private.analytics_tour()` | Trigger or internal helper | the analytics consumer (domain/analytics.ts map; Q7 for sources no event carries yet) | trigger |
| `private.analytics_venture_completed()` | Trigger or internal helper | the analytics consumer (domain/analytics.ts map; Q7 for sources no event carries yet) | trigger |
| `private.analytics_venture_created()` | Trigger or internal helper | the analytics consumer (domain/analytics.ts map; Q7 for sources no event carries yet) | trigger |
| `private.analytics_venture_joined()` | Trigger or internal helper | the analytics consumer (domain/analytics.ts map; Q7 for sources no event carries yet) | trigger |
| `private.appeal_subject(p_type appeal_decision_type, p_id uuid)` | Trigger or internal helper | domain/appeals.ts and owners' AppealSubjects (work, credentials) | appeals |
| `private.appeals_guard()` | Trigger or internal helper | store/appeals.ts (pending-only updates, decider check) | trigger on appeals |
| `private.appropriate_signal()` | Trigger or internal helper | content keeps the survey's soft signal (Q8); trust opens no case from it until content publishes one | micro_survey trigger |
| `private.can_report(p_type report_target, p_target uuid)` | Trigger or internal helper | owners' ReportTargets (reportable for the viewer) | submit_report |
| `private.can_report_v16(p_type report_target, p_target uuid)` | Trigger or internal helper | as can_report | can_report |
| `private.claim_appeal(p_id uuid, p_claim boolean)` | Command called by the app | ClaimAppeal (audited) | web /ops/appeals/[id] |
| `private.claim_case(p_case uuid, p_claim boolean)` | Command called by the app | ClaimCase (audited) | web /ops/reports/[id], inbox claim |
| `private.config(p_key text)` | Read called by the app | ConfigValues (and each copier's config.changed copy) | every service |
| `private.decide_appeal(p_id uuid, p_outcome text, p_reason text)` | Command called by the app | DecideAppeal (audited; appeal_decided notice) | web /ops/appeals/[id] |
| `private.feedback_case(p_id uuid)` | Read called by the app | FeedbackCase (media's DownloadLinks for the screenshot) | web /ops/feedback/[id] |
| `private.feedback_file_unused(p_name text)` | Trigger or internal helper | media releases the file when trust publishes feedback.deleted | storage cleanup |
| `private.feedback_queue(p_open boolean)` | Read called by the app | FeedbackQueue | web /ops/feedback |
| `private.feedback_upload_allowed(p_name text)` | Trigger or internal helper | media's upload rules (W9) | storage policy |
| `private.file_appeal(p_type appeal_decision_type, p_id uuid, p_body text, p_appellant uuid, p_filed_by uuid)` | Trigger or internal helper | store/appeals.ts fileAppeal | submit_appeal, ops_file_appeal |
| `private.grant_staff_role(p_email text, p_role staff_role, p_reason text)` | Command called by the app | identity's GrantStaffRole (W1; audited there, copied by audit.recorded) | web /ops/staff |
| `private.job_watchdog()` | Scheduled job | schedule job-watchdog, then notify's QueueOpsAlert | cron job-watchdog |
| `private.lift_sanction(p_id uuid, p_reason text)` | Command called by the app | LiftSanction (then identity's LiftSanction) | web /ops/sanctions |
| `private.lift_sanction_row(p_id uuid, p_staff uuid, p_reason text)` | Trigger or internal helper | store/sanctions.ts liftRow | lift_sanction, overturn |
| `private.my_appealable()` | Read called by the app | MyAppealable | web /appeals |
| `private.my_appeals()` | Read called by the app | MyAppeals | web /appeals |
| `private.my_feedback()` | Read called by the app | MyFeedback | web /feedback |
| `private.my_moderation_notice(p_case uuid)` | Read called by the app | MyModerationNotice | web /moderation/[id] |
| `private.my_restriction()` | Read called by the app | MyRestriction | web restriction banner |
| `private.open_case(p_type report_target, p_target uuid, p_owner uuid, p_snapshot jsonb, p_report boolean, p_soft boolean)` | Trigger or internal helper | store/cases.ts openCase (also on payment.disputed) | submit_report, payment disputes |
| `private.ops_appeal_case(p_id uuid)` | Read called by the app | OpsAppealCase | web /ops/appeals/[id] |
| `private.ops_appeals(p_open boolean)` | Read called by the app | OpsAppeals | web /ops/appeals |
| `private.ops_audit_export(p_reason text, p_staff uuid, p_action text, p_target_type text, p_from timestamp with time zone, p_to timestamp with time zone)` | Command called by the app | OpsAuditExport (super admin, audited, reply not stored) | web /api/ops/audit/export |
| `private.ops_audit_filters()` | Read called by the app | OpsAuditFilters | web /ops/audit |
| `private.ops_audit_log_append_only()` | Trigger or internal helper | grants: trust may only insert and select its audit log | trigger on ops_audit_log |
| `private.ops_audit_search(p_staff uuid, p_action text, p_target_type text, p_target_id text, p_from timestamp with time zone, p_to timestamp with time zone, p_before timestamp with time zone, p_limit integer)` | Read called by the app | OpsAuditSearch (trust's rows and copies of audit.recorded) | web /ops/audit |
| `private.ops_case(p_case uuid)` | Read called by the app | OpsCase | web /ops/reports/[id] |
| `private.ops_case_owner(p_case uuid)` | Read called by the app | OpsCaseOwner | web report case page |
| `private.ops_config_history(p_key text)` | Read called by the app | OpsConfigHistory | web /ops/config/[key] |
| `private.ops_config_keys()` | Read called by the app | OpsConfigKeys | web /ops/config |
| `private.ops_edit_skill(p_action text, p_id text, p_name text, p_category text, p_parent text, p_reason text)` | Command called by the app | work (Q5: no command there yet) | web /ops/config/skills |
| `private.ops_file_appeal(p_type text, p_id uuid, p_body text, p_reason text)` | Command called by the app | OpsFileAppeal (audited) | web /ops/appeals |
| `private.ops_find_account(p_query text)` | Read called by the app | OpsFindAccount (identity's ResolveEmails, people's ProfileCards) | web /ops/sanctions |
| `private.ops_github_resync(p_user uuid, p_reason text)` | Command called by the app | work's RequestGithubResync (W5) | web /ops/users/[id] |
| `private.ops_inbox(p_queue text)` | Read called by the app | OpsInbox (own queues; RankingFlagQueue, OpsSocieties and work's three queues in parallel) | web /ops |
| `private.ops_metrics()` | Read called by the app | OpsMetrics (series kept from events) | web /ops/metrics |
| `private.ops_plan_history(p_plan text)` | Read called by the app | billing (W12) | web /ops/config/plans |
| `private.ops_plans()` | Read called by the app | billing (W12) | web /ops/config/plans |
| `private.ops_queue(p_status text)` | Read called by the app | OpsQueue | web /ops/reports |
| `private.ops_recompute_skills(p_user uuid, p_reason text)` | Command called by the app | work (W5) | web /ops/users/[id] |
| `private.ops_reset_mfa(p_user uuid, p_identity_note text)` | Command called by the app | identity's OpsResetMfa (W1); the mfa_reset notice from user.mfa_reset (notify) | web /ops/users/[id] |
| `private.ops_sanctions(p_active boolean)` | Read called by the app | OpsSanctions | web /ops/sanctions |
| `private.ops_set_config(p_key text, p_value jsonb, p_reason text, p_expected integer)` | Command called by the app | OpsSetConfig (Zod from the key's JSON schema; config.changed, config.portals_changed) | web /ops/config/[key] |
| `private.ops_set_plan_price(p_plan text, p_price_pkr numeric, p_price_usd numeric, p_reason text)` | Command called by the app | billing (W12) | web /ops/config/plans |
| `private.ops_skills()` | Read called by the app | work's SkillCatalogue (W5) | web /ops/config/skills |
| `private.ops_staff()` | Read called by the app | identity's OpsStaff (W1; web calls identity) | web /ops/staff |
| `private.ops_user_record(p_user uuid)` | Read called by the app | OpsUserRecord (trust's half; the rest from owners in W13, Q3) | web /ops/users/[id] |
| `private.ops_user_search(p_query text)` | Read called by the app | OpsUserSearch (identity's ResolveEmails for an address, people's ProfileCards, sanctions) | web /ops/users |
| `private.ops_view_as_page(p_user uuid, p_page text)` | Command called by the app | OpsViewAsPage (records the page; the documents, Q3) | web /ops/users/[id]/view/[page] |
| `private.ops_view_as_start(p_user uuid, p_reason text)` | Command called by the app | OpsViewAsStart (audited; account_viewed) | web /ops/users/[id] |
| `private.org_throttle_check()` | Trigger or internal helper | market (W11) from sanction.changed | trigger on contact_requests |
| `private.overturn_decision(a appeals, p_staff uuid, p_reason text)` | Trigger or internal helper | store/appeals.ts: trust's own decisions here; appeal.overturned for work and credentials | decide_appeal |
| `private.overturn_decision_base(a appeals, p_staff uuid, p_reason text)` | Trigger or internal helper | as overturn_decision | overturn_decision |
| `private.purge_analytics_queue()` | Scheduled job | schedule purge-analytics | cron |
| `private.purge_monitoring()` | Scheduled job | schedule purge-monitoring | cron |
| `private.queue_alert_email(p_key text, p_state text, p_title text, p_detail text, p_since timestamp with time zone)` | Trigger or internal helper | notify's QueueOpsAlert (W9) | job_watchdog |
| `private.record_brevo_email_signal(p_event_key text, p_kind text)` | Command called by the app | RecordEmailSignal (Event Grid, then web, then trust; decision 2026-11-28) | web /api/webhooks/brevo |
| `private.record_service_signal(p_kind text, p_value numeric)` | Command called by the app | RecordServiceSignal (services and web) | web billing webhook, GitHub worker |
| `private.record_web_vitals(p_route text, p_metrics jsonb)` | Command called by the app | RecordWebVitals | web /api/vitals |
| `private.refresh_ops_metrics()` | Scheduled job | schedule ops-metrics (backlog snapshot); the series by the metrics consumer | cron ops-metrics |
| `private.refuse_if_restricted()` | Trigger or internal helper | platform refuseIfRestricted (token claim), in each owner | triggers on created-content tables |
| `private.report_snapshot(p_type report_target, p_target uuid)` | Trigger or internal helper | owners' ReportTargets (snapshot fields) and people's ProfileCards (names) | submit_report |
| `private.report_snapshot_v16(p_type report_target, p_target uuid)` | Trigger or internal helper | as report_snapshot | report_snapshot |
| `private.require_accounts()` | Trigger or internal helper | authorize.ts requireStaff('accounts') | org sanctions |
| `private.require_any_staff()` | Trigger or internal helper | authorize.ts requireStaff(null) | staff reads |
| `private.require_appeal_decider(a appeals)` | Trigger or internal helper | domain/appeals.ts decider check | claim_appeal, decide_appeal |
| `private.require_moderator()` | Trigger or internal helper | authorize.ts requireStaff('moderator') over identity's StaffRolesOf | moderator methods |
| `private.require_super_admin()` | Trigger or internal helper | authorize.ts requireStaff('super_admin') | config, audit export, bans |
| `private.require_trust_reviewer()` | Trigger or internal helper | authorize.ts (and each owner's own copy) | evidence methods |
| `private.resolve_case(p_case uuid, p_action text, p_reason text, p_severity text)` | Command called by the app | ResolveCase (audited; moderation.removed, case.resolved, notices) | web /ops/reports/[id] |
| `private.revoke_staff_role(p_user uuid, p_role staff_role, p_reason text)` | Command called by the app | identity's RevokeStaffRole (W1) | web /ops/staff |
| `private.sanction_json(s sanctions)` | Trigger or internal helper | store/sanctions.ts sanctionJson | audit rows |
| `private.sanction_org(p_org uuid, p_kind text, p_until timestamp with time zone, p_per_day integer, p_reason text)` | Command called by the app | SanctionOrg (sanction.changed for market's throttle, W11) | web /ops/orgs/[id] |
| `private.sanction_user(p_user uuid, p_kind text, p_until timestamp with time zone, p_reason text, p_case uuid)` | Command called by the app | SanctionUser (then identity's SanctionUser with the staff token) | web /ops/sanctions, report case page |
| `private.sanctions_role_limits()` | Trigger or internal helper | domain/sanctions.ts checkLimits, in the handler; grants allow no update but the lift columns | trigger on sanctions |
| `private.staff_roles_of(p_user uuid)` | Trigger or internal helper | identity's StaffRolesOf | staff checks |
| `private.submit_appeal(p_type text, p_id uuid, p_body text)` | Command called by the app | SubmitAppeal | web /appeals |
| `private.submit_feedback(p_type feedback_type, p_body text, p_screenshot text, p_page text, p_device text, p_version text)` | Command called by the app | SubmitFeedback (screenshot in media's feedback bucket) | web /feedback |
| `private.submit_report(p_type report_target, p_target uuid, p_reason report_reason, p_detail text, p_messages uuid[])` | Command called by the app | SubmitReport (owners' ReportTargets batch read, one per owner; messaging's earlier messages) | web: report button |
| `private.track(p_user uuid, p_event text, p_props jsonb, p_set jsonb, p_set_once jsonb)` | Trigger or internal helper | store/analytics.ts outbox (the analytics consumer) | analytics triggers |
| `private.track_once(p_user uuid, p_once text, p_event text, p_props jsonb, p_set jsonb)` | Trigger or internal helper | store/analytics.ts with analytics_once | analytics triggers |
| `private.wake_analytics_worker()` | Wrapper or plumbing | deleted: the outbox drain is a job | wake-workers |
| `public.claim_appeal(p_id uuid, p_claim boolean)` | Wrapper or plumbing | deleted: wrapper for private.claim_appeal | web through supabase-js |
| `public.claim_case(p_case uuid, p_claim boolean)` | Wrapper or plumbing | deleted: wrapper for private.claim_case | web through supabase-js |
| `public.decide_appeal(p_id uuid, p_outcome text, p_reason text)` | Wrapper or plumbing | deleted: wrapper for private.decide_appeal | web through supabase-js |
| `public.feedback_case(p_id uuid)` | Wrapper or plumbing | deleted: wrapper for private.feedback_case | web through supabase-js |
| `public.feedback_queue(p_open boolean)` | Wrapper or plumbing | deleted: wrapper for private.feedback_queue | web through supabase-js |
| `public.grant_staff_role(p_email text, p_role staff_role, p_reason text)` | Wrapper or plumbing | deleted: wrapper for private.grant_staff_role | web through supabase-js |
| `public.lift_sanction(p_id uuid, p_reason text)` | Wrapper or plumbing | deleted: wrapper for private.lift_sanction | web through supabase-js |
| `public.my_appealable()` | Wrapper or plumbing | deleted: wrapper for private.my_appealable | web through supabase-js |
| `public.my_appeals()` | Wrapper or plumbing | deleted: wrapper for private.my_appeals | web through supabase-js |
| `public.my_feedback()` | Wrapper or plumbing | deleted: wrapper for private.my_feedback | web through supabase-js |
| `public.my_moderation_notice(p_case uuid)` | Wrapper or plumbing | deleted: wrapper for private.my_moderation_notice | web through supabase-js |
| `public.my_restriction()` | Wrapper or plumbing | deleted: wrapper for private.my_restriction | web through supabase-js |
| `public.ops_appeal_case(p_id uuid)` | Wrapper or plumbing | deleted: wrapper for private.ops_appeal_case | web through supabase-js |
| `public.ops_appeals(p_open boolean)` | Wrapper or plumbing | deleted: wrapper for private.ops_appeals | web through supabase-js |
| `public.ops_audit_export(p_reason text, p_staff uuid, p_action text, p_target_type text, p_from timestamp with time zone, p_to timestamp with time zone)` | Wrapper or plumbing | deleted: wrapper for private.ops_audit_export | web through supabase-js |
| `public.ops_audit_filters()` | Wrapper or plumbing | deleted: wrapper for private.ops_audit_filters | web through supabase-js |
| `public.ops_audit_search(p_staff uuid, p_action text, p_target_type text, p_target_id text, p_from timestamp with time zone, p_to timestamp with time zone, p_before timestamp with time zone, p_limit integer)` | Wrapper or plumbing | deleted: wrapper for private.ops_audit_search | web through supabase-js |
| `public.ops_case(p_case uuid)` | Wrapper or plumbing | deleted: wrapper for private.ops_case | web through supabase-js |
| `public.ops_case_owner(p_case uuid)` | Wrapper or plumbing | deleted: wrapper for private.ops_case_owner | web through supabase-js |
| `public.ops_config_history(p_key text)` | Wrapper or plumbing | deleted: wrapper for private.ops_config_history | web through supabase-js |
| `public.ops_config_keys()` | Wrapper or plumbing | deleted: wrapper for private.ops_config_keys | web through supabase-js |
| `public.ops_edit_skill(p_action text, p_id text, p_name text, p_category text, p_parent text, p_reason text)` | Wrapper or plumbing | deleted: wrapper for private.ops_edit_skill | web through supabase-js |
| `public.ops_file_appeal(p_type text, p_id uuid, p_body text, p_reason text)` | Wrapper or plumbing | deleted: wrapper for private.ops_file_appeal | web through supabase-js |
| `public.ops_find_account(p_query text)` | Wrapper or plumbing | deleted: wrapper for private.ops_find_account | web through supabase-js |
| `public.ops_github_resync(p_user uuid, p_reason text)` | Wrapper or plumbing | deleted: wrapper for private.ops_github_resync | web through supabase-js |
| `public.ops_inbox(p_queue text)` | Wrapper or plumbing | deleted: wrapper for private.ops_inbox | web through supabase-js |
| `public.ops_metrics()` | Wrapper or plumbing | deleted: wrapper for private.ops_metrics | web through supabase-js |
| `public.ops_queue(p_status text)` | Wrapper or plumbing | deleted: wrapper for private.ops_queue | web through supabase-js |
| `public.ops_recompute_skills(p_user uuid, p_reason text)` | Wrapper or plumbing | deleted: wrapper for private.ops_recompute_skills | web through supabase-js |
| `public.ops_reset_mfa(p_user uuid, p_identity_note text)` | Wrapper or plumbing | deleted: wrapper for private.ops_reset_mfa | web through supabase-js |
| `public.ops_sanctions(p_active boolean)` | Wrapper or plumbing | deleted: wrapper for private.ops_sanctions | web through supabase-js |
| `public.ops_set_config(p_key text, p_value jsonb, p_reason text, p_expected integer)` | Wrapper or plumbing | deleted: wrapper for private.ops_set_config | web through supabase-js |
| `public.ops_skills()` | Wrapper or plumbing | deleted: wrapper for private.ops_skills | web through supabase-js |
| `public.ops_staff()` | Wrapper or plumbing | deleted: wrapper for private.ops_staff | web through supabase-js |
| `public.ops_user_record(p_user uuid)` | Wrapper or plumbing | deleted: wrapper for private.ops_user_record | web through supabase-js |
| `public.ops_user_search(p_query text)` | Wrapper or plumbing | deleted: wrapper for private.ops_user_search | web through supabase-js |
| `public.ops_view_as_page(p_user uuid, p_page text)` | Wrapper or plumbing | deleted: wrapper for private.ops_view_as_page | web through supabase-js |
| `public.ops_view_as_start(p_user uuid, p_reason text)` | Wrapper or plumbing | deleted: wrapper for private.ops_view_as_start | web through supabase-js |
| `public.record_brevo_email_signal(p_event_key text, p_kind text)` | Wrapper or plumbing | deleted: wrapper for private.record_brevo_email_signal | web through supabase-js |
| `public.record_service_signal(p_kind text, p_value numeric)` | Wrapper or plumbing | deleted: wrapper for private.record_service_signal | web through supabase-js |
| `public.record_web_vitals(p_route text, p_metrics jsonb)` | Wrapper or plumbing | deleted: wrapper for private.record_web_vitals | web through supabase-js |
| `public.resolve_case(p_case uuid, p_action text, p_reason text, p_severity text)` | Wrapper or plumbing | deleted: wrapper for private.resolve_case | web through supabase-js |
| `public.revoke_staff_role(p_user uuid, p_role staff_role, p_reason text)` | Wrapper or plumbing | deleted: wrapper for private.revoke_staff_role | web through supabase-js |
| `public.sanction_org(p_org uuid, p_kind text, p_until timestamp with time zone, p_per_day integer, p_reason text)` | Wrapper or plumbing | deleted: wrapper for private.sanction_org | web through supabase-js |
| `public.sanction_user(p_user uuid, p_kind text, p_until timestamp with time zone, p_reason text, p_case uuid)` | Wrapper or plumbing | deleted: wrapper for private.sanction_user | web through supabase-js |
| `public.submit_appeal(p_type text, p_id uuid, p_body text)` | Wrapper or plumbing | deleted: wrapper for private.submit_appeal | web through supabase-js |
| `public.submit_feedback(p_type feedback_type, p_body text, p_screenshot text, p_page text, p_device text, p_version text)` | Wrapper or plumbing | deleted: wrapper for private.submit_feedback | web through supabase-js |
| `public.submit_report(p_type report_target, p_target uuid, p_reason report_reason, p_detail text, p_messages uuid[])` | Wrapper or plumbing | deleted: wrapper for private.submit_report | web through supabase-js |

### Staff functions in the same files that other services own

| Function | Owner |
| --- | --- |
| `private.ops_add_uni_domain(p_university uuid, p_domain text, p_kind text, p_reason text)` | people (W2, built) or market (W11) |
| `private.ops_assign_uni_owner(p_university uuid, p_email text, p_reason text)` | market (W11) |
| `private.ops_batches()` | people (W2, built) or market (W11) |
| `private.ops_billing_search(p_q text)` | billing (W12) |
| `private.ops_billing_subject(p_type text, p_id uuid)` | billing (W12) |
| `private.ops_billing_tasks()` | billing (W12) |
| `private.ops_close_task(p_task uuid, p_note text)` | billing (W12) |
| `private.ops_comp_plan(p_type text, p_id uuid, p_plan text, p_months integer, p_reason text, p_po text)` | billing (W12) |
| `private.ops_competitions(p_status text)` | market (W11) |
| `private.ops_cv_records(p_query text)` | credentials (W8, built) |
| `private.ops_end_subscription(p_sub uuid, p_reason text)` | billing (W12) |
| `private.ops_gateway_activity()` | billing (W12) |
| `private.ops_grant(p_type text, p_id uuid, p_key text, p_value jsonb, p_ends_at timestamp with time zone, p_reason text)` | billing (W12) |
| `private.ops_issue_licence(p_university uuid, p_level text, p_starts date, p_po text, p_reason text)` | billing (W12) |
| `private.ops_mark_invoice_paid(p_invoice uuid, p_reference text, p_reason text)` | billing (W12) |
| `private.ops_open_all_universities(p_reason text)` | people (W2, built) or market (W11) |
| `private.ops_org_case(p_org uuid)` | market (W11) |
| `private.ops_org_document(p_org uuid)` | market (W11) |
| `private.ops_org_reputation(p_org uuid)` | market (W11) |
| `private.ops_orgs(p_status text)` | market (W11) |
| `private.ops_proof_tasks()` | work (W5, built) |
| `private.ops_quota_override(p_type text, p_id uuid, p_key text, p_used integer, p_reason text)` | billing (W12) |
| `private.ops_record_entry(p_code text)` | credentials (W8, built) |
| `private.ops_refund(p_payment uuid, p_amount numeric, p_reason text)` | billing (W12) |
| `private.ops_remove_uni_question(p_id uuid, p_reason text)` | people (W2, built) or market (W11) |
| `private.ops_resolve_hire_fee(p_fee uuid, p_outcome text, p_reason text)` | billing (W12) |
| `private.ops_resolve_spam_review(p_id uuid, p_action text, p_reason text)` | market (W11) |
| `private.ops_revenue()` | billing (W12) |
| `private.ops_review_competition(p_id uuid, p_approve boolean, p_reason text)` | market (W11) |
| `private.ops_revoke_cv(p_record uuid, p_all boolean, p_reason text)` | credentials (W8, built) |
| `private.ops_revoke_grant(p_grant uuid, p_reason text)` | billing (W12) |
| `private.ops_sales_leads()` | market (W11) |
| `private.ops_save_proof_task(p_id uuid, p jsonb, p_reason text)` | work (W5, built) |
| `private.ops_set_final_year_batch(p_university uuid, p_batch smallint, p_reason text)` | people (W2, built) or market (W11) |
| `private.ops_set_tax_rate(p_province text, p_label text, p_rate numeric, p_from date, p_reason text)` | billing (W12) |
| `private.ops_set_university_live(p_university uuid, p_live boolean, p_reason text)` | people (W2, built) or market (W11) |
| `private.ops_simulate(p_sub uuid, p_action text, p_reason text)` | billing (W12) |
| `private.ops_societies(p_status text)` | community (W7, built) |
| `private.ops_society_case(p_society uuid)` | community (W7, built) |
| `private.ops_spam_reviews(p_status text)` | market (W11) |
| `private.ops_uni_claim(p_id uuid)` | market (W11) |
| `private.ops_uni_list(p_query text)` | market (W11) |
| `private.ops_uni_questions()` | market (W11) |
| `private.ops_uni_queue(p_q text)` | market (W11) |
| `private.ops_uni_record(p_id uuid)` | market (W11) |
| `private.ops_universities()` | market (W11) |
| `private.ops_university_hides(p_case uuid)` | market (W11) |
| `private.ops_university_requests()` | people (W2, built) or market (W11) |
| `private.ops_update_sales_lead(p_id uuid, p_status sales_lead_status, p_note text)` | market (W11) |
| `private.ops_void_invoice(p_invoice uuid, p_reason text)` | billing (W12) |
| `private.require_accounts_or_admin(p_university uuid)` | the owning service's authorize.ts |
| `private.require_api_admin()` | the owning service's authorize.ts |
| `private.require_contributor(p_venture uuid)` | the owning service's authorize.ts |
| `private.require_entitlement(p_key text)` | the owning service's authorize.ts |
| `private.require_entry_officer(p_entry uuid)` | the owning service's authorize.ts |
| `private.require_event_officer(p_event uuid)` | the owning service's authorize.ts |
| `private.require_event_staff(p_event uuid)` | the owning service's authorize.ts |
| `private.require_open(v ventures)` | the owning service's authorize.ts |
| `private.require_org(p_roles org_role[], p_need_verified boolean)` | the owning service's authorize.ts |
| `private.require_org_entitled(p_key text)` | the owning service's authorize.ts |
| `private.require_society_officer(p_society uuid, p_president boolean)` | the owning service's authorize.ts |
| `private.require_swap_member(p_swap uuid, p_lock boolean)` | the owning service's authorize.ts |
| `private.require_teacher()` | the owning service's authorize.ts |
| `private.require_uni(p_roles uni_admin_role[])` | the owning service's authorize.ts |
| `private.require_user()` | the owning service's authorize.ts |
| `public.ops_add_uni_domain(p_university uuid, p_domain text, p_kind text, p_reason text)` | people (W2, built) or market (W11) |
| `public.ops_assign_uni_owner(p_university uuid, p_email text, p_reason text)` | market (W11) |
| `public.ops_batches()` | people (W2, built) or market (W11) |
| `public.ops_billing_search(p_q text)` | billing (W12) |
| `public.ops_billing_subject(p_type text, p_id uuid)` | billing (W12) |
| `public.ops_billing_tasks()` | billing (W12) |
| `public.ops_close_task(p_task uuid, p_note text)` | billing (W12) |
| `public.ops_comp_plan(p_type text, p_id uuid, p_plan text, p_months integer, p_reason text, p_po text)` | billing (W12) |
| `public.ops_competitions(p_status text)` | market (W11) |
| `public.ops_cv_records(p_query text)` | credentials (W8, built) |
| `public.ops_end_subscription(p_sub uuid, p_reason text)` | billing (W12) |
| `public.ops_gateway_activity()` | billing (W12) |
| `public.ops_grant(p_type text, p_id uuid, p_key text, p_value jsonb, p_ends_at timestamp with time zone, p_reason text)` | billing (W12) |
| `public.ops_issue_licence(p_university uuid, p_level text, p_starts date, p_po text, p_reason text)` | billing (W12) |
| `public.ops_mark_invoice_paid(p_invoice uuid, p_reference text, p_reason text)` | billing (W12) |
| `public.ops_open_all_universities(p_reason text)` | people (W2, built) or market (W11) |
| `public.ops_org_case(p_org uuid)` | market (W11) |
| `public.ops_org_document(p_org uuid)` | market (W11) |
| `public.ops_org_reputation(p_org uuid)` | market (W11) |
| `public.ops_orgs(p_status text)` | market (W11) |
| `public.ops_plan_history(p_plan text)` | billing (W12) |
| `public.ops_plans()` | billing (W12) |
| `public.ops_proof_tasks()` | work (W5, built) |
| `public.ops_quota_override(p_type text, p_id uuid, p_key text, p_used integer, p_reason text)` | billing (W12) |
| `public.ops_record_entry(p_code text)` | credentials (W8, built) |
| `public.ops_refund(p_payment uuid, p_amount numeric, p_reason text)` | billing (W12) |
| `public.ops_remove_uni_question(p_id uuid, p_reason text)` | people (W2, built) or market (W11) |
| `public.ops_resolve_hire_fee(p_fee uuid, p_outcome text, p_reason text)` | billing (W12) |
| `public.ops_resolve_spam_review(p_id uuid, p_action text, p_reason text)` | market (W11) |
| `public.ops_revenue()` | billing (W12) |
| `public.ops_review_competition(p_id uuid, p_approve boolean, p_reason text)` | market (W11) |
| `public.ops_revoke_cv(p_record uuid, p_all boolean, p_reason text)` | credentials (W8, built) |
| `public.ops_revoke_grant(p_grant uuid, p_reason text)` | billing (W12) |
| `public.ops_sales_leads()` | market (W11) |
| `public.ops_save_proof_task(p_id uuid, p jsonb, p_reason text)` | work (W5, built) |
| `public.ops_set_final_year_batch(p_university uuid, p_batch smallint, p_reason text)` | people (W2, built) or market (W11) |
| `public.ops_set_plan_price(p_plan text, p_price_pkr numeric, p_price_usd numeric, p_reason text)` | billing (W12) |
| `public.ops_set_tax_rate(p_province text, p_label text, p_rate numeric, p_from date, p_reason text)` | billing (W12) |
| `public.ops_set_university_live(p_university uuid, p_live boolean, p_reason text)` | people (W2, built) or market (W11) |
| `public.ops_simulate(p_sub uuid, p_action text, p_reason text)` | billing (W12) |
| `public.ops_societies(p_status text)` | community (W7, built) |
| `public.ops_society_case(p_society uuid)` | community (W7, built) |
| `public.ops_spam_reviews(p_status text)` | market (W11) |
| `public.ops_uni_claim(p_id uuid)` | market (W11) |
| `public.ops_uni_list(p_query text)` | market (W11) |
| `public.ops_uni_questions()` | market (W11) |
| `public.ops_uni_queue(p_q text)` | market (W11) |
| `public.ops_uni_record(p_id uuid)` | market (W11) |
| `public.ops_universities()` | market (W11) |
| `public.ops_university_hides(p_case uuid)` | market (W11) |
| `public.ops_university_requests()` | people (W2, built) or market (W11) |
| `public.ops_update_sales_lead(p_id uuid, p_status sales_lead_status, p_note text)` | market (W11) |
| `public.ops_void_invoice(p_invoice uuid, p_reason text)` | billing (W12) |
| `public.require_entitlement(p_key text)` | the owning service's authorize.ts |

## Golden cases

`packages/testing/test/trust.golden.test.ts` records 12 cases into `packages/testing/test/golden/trust/`: `reports.json` (submit: refusals, two reporters, the queue and case; decide: claim rules, reasons, severities, removal, the owner's notice; dismiss_warn), `sanctions.json` (moderator limits, one restriction at a time, lifts by role; bans), `appeals.json` (a removal appealed and overturned, the original decider kept out; a sanction appeal filed by staff and upheld), `feedback.json`, `config.json` (super admins, schema, optimistic version, history, the 43 keys and schemas), `audit.json` (search, filters and an audited export over the fixture's rows), `inbox.json` (counts, ages and claims by role) and `signals.json` (vitals and service and email signals). `services/trust/test/golden/trust.golden.test.ts` replays all 12 against the port (rules in its header).
