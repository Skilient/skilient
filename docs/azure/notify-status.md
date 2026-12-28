# W9 `notify`: status

Updated 2026-11-28, branch `azure`. One line per W9 item, with the evidence that ticks it. Format as `docs/azure/credentials-status.md`.

The W9 done-when is the PRD's build-plan row: "Email, push and digest tests pass with the fake email and push services; unused files are deleted". The notify half is this file; the file half is `docs/azure/media-status.md`. As in W2 to W8, the web specs (notifications, push, the notify-worker and notify-push worker tests) are met by service-level journeys on both transports; web parts are `it.todo` for W13.

Status values: **ticked** (evidence exists), **partial** (part ticked, the rest named), **pending Ahmed** (a decision or sign-off).

| # | Item | Evidence | Date | Status |
| --- | --- | --- | --- | --- |
| 1 | Tracking sheet | `docs/azure/notify-function-bins.md`: every notification, push, digest and delivery function at its latest definition on the local stack, and all 116 functions that call `private.notify()`, by bin, with what replaces each (60 by W9 events; 56 waiting for W10, W11, W12 or the faculty portal's events); the Edge Function logic replaced | 2026-11-28 | ticked |
| 2 | Goldens recorded on the local stack, stable | `packages/testing/test/notify.golden.test.ts` → `test/golden/notify/{bell,prefs,push}.json`: 4 cases (the bell from the stack's own triggers: a friend request and its answer, a comment with a mention, another university's request; marking; preferences; push), recorded from clean files and compared three more times; notices from one transaction moved apart as the owner (`apartSql`); every dependent step checked | 2026-11-28 | ticked |
| 3 | Contract and generated code | `packages/contracts/proto/skilient/notify/v1/notify.proto` (13 methods, own request and response each; reads NO_SIDE_EFFECTS only with one database trip); added for notify: content `CommentExcerpts`, messaging `MessageExcerpts`, work, community and credentials `NoticeFacts`, ranking `ScoredStudents`, people `ClaimLaunchRecipients`, identity `EmailsOf` and community `RecordFacts` callers (all additive); `pnpm contracts:gen` | 2026-11-28 | ticked |
| 4 | Migrations | `services/notify/migrations/0001_notify.sql`: 12 tables (the 20 categories and 132 types seeded from the stack), forced row-level security and one policy for `svc_notify` each, a grant for every statement | 2026-11-28 | ticked |
| 5 | Service | `services/notify/src/`: event-to-notice map (`domain/notices.ts`), web's wording, templates and Web Push verbatim (`domain/`), email through Azure Communication Services (`domain/mail.ts`), the one writer (`store/write.ts`), the bell (`store/bell.ts`), the email and push drains (`store/email.ts`, `store/push.ts`), consumers, jobs, authorize; in `packages/host`; 13 lines in `perf/budgets.json` (and 7 for the owners' new reads) | 2026-11-28 | ticked |
| 6 | Events | publishes `badge.count_changed {notifications}` and `user.deletion_confirmed`; handles `block.changed`, `user.deleted` and the 44 notice events (`NOTICE_EVENTS`, owner-checked); `events.json` lists notify on `block.changed` and `config.changed`; events lint passes | 2026-11-28 | ticked |
| 7 | Owed by others, picked up | people (friend requests, launch emails), content (post, comment), messaging (sent, read, deleted), work (applications, invites, ventures, members, endorsements, code checks, credentials, tasks, reviews, swaps), ranking (tier: no notice, Q2), community (societies, invites, joins, terms, inductions, events, registrations, reminders, co-hosts, staff, messages, payments, methods), credentials (record sealed, revoked, awaiting, mistakes, claim email, CV refreshed and revoked), identity (deletion) | 2026-11-28 | ticked |
| 8 | Unit and refusal tests | `test/unit/` 13 (the wording and templates equal to web's for every type and data shape; Web Push decrypted with a device's keys; the allowlist; the secret; the event map); `test/refusal/tables.test.ts` 15 | 2026-11-28 | ticked |
| 9 | Golden replays | `test/golden/notify.golden.test.ts` 4: all recorded cases match (the producers' events through notify's own consumer code) | 2026-11-28 | ticked |
| 10 | Contract tests on both transports | `test/contract/notify.test.ts` (4 × 2): callers, a real friend request to the bell and the badge, marking, a block, preferences, push devices, deletion; each owner's new read in its own test (`content/test/contract/comment-excerpts.test.ts`, `messaging/.../message-excerpts.test.ts`, `work/.../notice-facts.test.ts`, `community/.../notice-facts.test.ts`, `credentials/.../notice-facts.test.ts`, `ranking/.../scored-students.test.ts`, `people/.../launch-recipients.test.ts`) | 2026-11-28 | ticked |
| 11 | Journeys | `test/journeys/email.journey.test.ts` (4 × 2) and `push.journey.test.ts` (1 × 2); the hand-off to-dos: `content/test/journeys/notices.journey.test.ts` (comment and mention notices) | 2026-11-28 | ticked |
| 12 | Done-when | see Results | 2026-11-28 | ticked |
| 13 | Docs | this file, `docs/decisions.md`, the code-map line in `CLAUDE.md`, the Azure email resources and `notify-vapid-keys` in `docs/azure/setup-checklist.md`, the VAPID cutover command in `docs/azure/prd.md`, `docs/azure/journey-handoff.md` regenerated | 2026-11-28 | ticked |
| 14 | Lint | the no-foreign-schema rule now reads only SQL-shaped names and skips listed config keys (Q1, approved); `pnpm lint` green | 2026-11-28 | ticked |

## Questions

- Q1 (approved 2026-11-28, Ahmed; done): the no-foreign-schema lint flags any string with `<schema>.<letter>`, case-insensitive, and so flags two strings in notify that are not queries: web's wording "Your verified CV was refreshed with this month's work. It has a new code." (`src/domain/describe.ts`; it must stay verbatim) and the config key `ranking.formula` (`src/domain/notices.ts` and its unit test). I did not bypass or reshape around the rule. Recommendation: make the rule's identifier after the dot case-sensitive and require no space after the dot (`work. It` is prose), with a lint unit test for both, and allow `ranking.formula` as a known config key in services other than ranking (a short allowlist of config keys in `tools/lint/src/schemas.mjs`). Done: the rule is tightened as recommended, with lint tests.
- Q2 (approved 2026-11-28, Ahmed): the brief asks for "the tier-up notice from `tier.changed`", but the stack has no tier notification (no type in `notification_types`, no wording in `describe.ts`). Notify handles `tier.changed` and writes nothing. If a tier-up notice is wanted, it needs a type, a category and wording first.
- Q3 (approved 2026-11-28, Ahmed): the stack's push functions called `require_user()`, which also refused before onboarding finished. Notify has no onboarding fact (it is people's); web's gate keeps un-onboarded users in onboarding, so push settings are refused only when signed out.

- Q4 (pending Ahmed): Azure's SPF check wants skilient.com's SPF to end in `-all`; it ends in `~all` (Zoho's). Hardening it affects every sender of skilient.com mail, including production's Brevo until the cutover. Recommendation: switch to `-all` after the cutover, when Brevo is off, or now if Brevo's sends are DKIM-aligned (they pass DMARC without our SPF). Until SPF verifies, the domain isn't linked to `skilient-comms` and no Azure email can go out.

## December rework, part 3.2 (2026-12-14): guest emails

Email kind `guest_event` (migration `0005`): status, reminders, host messages, changes and cancellation for guests, built from `event.*` by `guestEmails` and sent with names and addresses read through community's `GuestContacts` at send time. Emails off skips reminders, messages and changes. Covered in `test/journeys/email.journey.test.ts`.

## Left for later workstreams

- W10 trust: publish `config.changed` (notify starts the formula notice from it) and call `QueueOpsAlert` from the watchdog with `alerts.recipients`; email delivery signals (`record_brevo_email_signal`, now from Azure); the account and moderation notices (content_removed, moderation_warning, account_restricted, restriction_lifted, appeal_decided, account_viewed, mfa_reset, deletion_requested and cancelled, content_hidden_by_university, content_restored, feedback_update) from trust's and identity's events.
- W11 market: the recruiter, university and Openings notices (contact requests, job applications and stages, org decisions, university claims and domains, awards, fairs, competitions, saved searches; 21 functions in the sheet).
- W12 billing: the billing notices (always instant; 9 functions in the sheet).
- Faculty portal: the faculty notices and the weekly teacher digest (not built; the template is not ported).
- W13 web: `/notifications`, the bell, Settings → Notifications and push, the service worker; web may drop its copy of `describe.ts` once the bell reads notify (the unit test keeps them equal until then).
- W14 cutover: import `notifications`, `notification_prefs`, `notification_push_prefs`, `push_subscriptions`, `user_activity` and blocks into notify's tables; move the VAPID keys with the command in `docs/azure/prd.md`; switch Brevo off once Azure email sends.

## Results

- Done-when, email and digest: `test/journeys/email.journey.test.ts` passes on both transports with the fake Azure Communication Services Email (it checks the token, the path and the repeatability id): an instant friend-request email sent once from notify@ to the confirmed address; the daily digest of a comment and a mention (none to the active student or the commenter, none again the next day); the 60-a-day cap parks the rest until tomorrow while an ops alert goes past it; a 503 retries and the delivery ledger keeps one send.
- Done-when, push: `test/journeys/push.journey.test.ts` passes on both transports with the fake push service, which checks each VAPID signature and decrypts each message with the device's own keys: a chat message pushes (and a second, collapsed into the same notice, pushes again), turning messages off stops it, and a 410 removes the device.
- Goldens: 4 recorded cases, stable over three further comparisons; 4 replays match.
- Full `pnpm -r test`: green except three flakes already listed as known. Messaging's realtime budget and web's eslint-rules passed when rerun alone. Content's feed budget failed twice on timing only (AnswerSurvey p95 45 ms against 40, load average 6.5), never with an error; W9 doesn't touch that path.
- Flakes seen: two test-container starts timed out ("Log stream ended"), both passed on the retry after removing leftover containers (memory at about 2 GB free).

## App pushes (2026-12-28, `docs/mobile/plan.md` §6)

Migration `0008_app_push.sql` adds `notify.push_devices` (the Android app's phones; `SaveAppDevice`, `DeleteAppDevice`). The push drain (`src/store/push.ts`) sends to browsers and phones as two independent channels: Web Push with `notify-vapid-keys`, and Firebase (`src/domain/fcm.ts`) with `notify-fcm-service-account`, whose payload is encrypted to the phone's key. Without the secret, app pushes are dropped and logged. "Has a device" now means a browser or a phone (`HAS_DEVICE` in `src/store/db.ts`), so migration 0008 has to run before the code that reads it, as deploys already do.
