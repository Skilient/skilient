# W13 `web` re-point: status

Updated 2026-12-02, branch `azure` (work on `w13`, slices on `w13b`, `w13c`, `w13d`). One line per W13 item, with the evidence that ticks it. Format as `docs/azure/market-status.md`.

The W13 done-when is the PRD's build-plan row: "No Supabase import remains in `apps/web`; all end-to-end specs pass against the new backend except faculty portal specs". Phase A builds the foundation (the client layer, auth and the gate on identity, the E2E stack, identity and people pages); phase B re-points the rest in three slices (B social and real-time, C proof and record, D portals, staff and money); phases C and D review, merge and close.

Status values: **ticked** (evidence exists), **partial** (part ticked, the rest named), **pending** (not started), **pending Ahmed** (a decision or sign-off).

| # | Item | Evidence | Date | Status |
| --- | --- | --- | --- | --- |
| 1 | Call map | `docs/azure/web-call-map.md`: 707 SQL call sites over 660 functions, 111 table accesses over 44 tables, 71 storage, 80 auth, 10 realtime sites in 99 files; each with its page or action, the replacing method, whether it exists, and its slice | 2026-12-02 | ticked |
| 2 | `lib/services` | `apps/web/lib/services/`: `transport.ts` (platform's client over HTTP/2 to `CORE_A_URL`/`CORE_B_URL` as caller `web`, the user's token, a request id, a fresh idempotency key on every write; `ServiceError` with the reason and values), `server.ts` (`svc(Service)` bound to the request, `viewerClaims`, `viewerId`), `refusals.ts` + generated `refusal-wording.ts` (every service's reasons with today's wording and old SQLSTATE → today's ActionResult codes; `PT402` → `payment_required` opens the upgrade sheet), `action.ts` (`serviceAction`), `session.ts`, `refresh.ts`, `proxy-session.ts`, `session-actions.ts`, `placement.ts`; per-service files `identity.ts`, `people.ts`, `notify.ts`, `media.ts` (`uploadFile`) | 2026-12-02 | ticked |
| 3 | Auth and the gate on identity | `proxy.ts` verifies the access token against identity's keys (no call), refreshes it once per replica when due, reads the gate from the token's `gate` claim (with `has_factor`), market's `PortalsState` for signed-out portal paths; `lib/actions/auth.ts` (sign-up, recruiter sign-up, codes, password sign-in with SigninStatus throttling, the emailed code, Google with PKCE `lib/auth/google.ts`, reset, change, sign-out, everywhere, "not me"), `lib/actions/mfa.ts`, `/auth/callback`, `/auth/confirm` (`?email=&code=`), `/reset-password?token=`, `/api/session/token`; cookies `__Secure-skl-at`/`__Secure-skl-rt`, HttpOnly | 2026-12-02 | ticked |
| 4 | E2E harness | `tools/e2e-stack` (`up.ts`, `seed.ts`, `files.ts`, `fixtures.ts`, `portals.ts`): Postgres and Mailpit containers, every service's schema and role, the HEC universities open, the agreement versions, core-a / core-b / realtime as three hosts over HTTP/2, media's store over HTTP; `tests/e2e/support.ts` on the fixtures; `tests/e2e/slices.ts` names each spec's slice and whether it is ported (`E2E_SLICE`, `E2E_PORTED`); CI's E2E job runs on the stack; faculty portal specs skipped | 2026-12-02 | ticked |
| 5 | Identity and people pages | auth, agreement, onboarding wizard, welcome, profile and settings (profile, privacy's profile half, security, account deletion), friends and blocks, nav badges and the friends badge over the realtime socket (`lib/realtime/client.ts`), Explore's people tab, the shell (current user, tour, restriction from the token, last-active through notify), the domain directory, university requests | 2026-12-02 | partial: auth.spec passes on the stack; onboarding, friends, student-portal and explore specs wait for slices B to D (their pages land on the feed, profile tabs, feedback) and are finished in phase D |
| 6 | Sections per slice | `perf/budgets.json` (`$w13-a` … `$w13-d` markers), `docs/decisions.md` (W13 slice headings) | 2026-12-02 | ticked |
| 7 | Slice B (social and real-time) | branch `w13b` merged into `w13` (a76b55d): content, messaging and realtime (chat on `thread:`, badges on `user:`, the new-posts pill on `feed:`, typing signal), media uploads, notify; messaging `GetThread`, `ImageLinks`, `ReactionSummary` | 2026-12-03 | ticked (E2E: see Results) |
| 8 | Slice C (proof and record) | branch `w13c` merged (daf610f): work, ranking, community, credentials; work `GithubLoginOf`, `ClaimedSkills`, `MyContributions`, `EndorsementsGiven`, `OpsProofTasks`, `OpsSaveProofTask`, and (lead) `OpsSkills`, `OpsEditSkill`, `OpsRecomputeSkills`, `OpsGithubResync` | 2026-12-03 | ticked (E2E: see Results) |
| 9 | Slice D (portals, staff and money) | branch `w13d` merged (bdf2ab8): market, trust, billing; billing `PublicPlans`, `PublicPricingExtras`; market `MyUniAnnouncements`, `LandingStats`, a per-network limit on `SubmitSalesLead` | 2026-12-03 | ticked (E2E: see Results) |
| 10 | No Supabase import in `apps/web` | app code: none (`lib/supabase` deleted 9a37359; the CV signing helpers copied to `lib/cv/signing/`, Brevo to `lib/email/brevo.ts`); specs ported (the `adminClient` stub goes in phase D) | 2026-12-03 | partial |
| 11 | Every spec passes on the new backend, both themes, the portal pass | | | pending |

## Questions

Each is decided by the reading closest to today's behaviour, logged in `docs/decisions.md` (2026-12-02), and waits for Ahmed.

- Q1: identity rotates refresh tokens with no reuse grace. Web shares one refresh per token per replica for 30 s; with three web replicas a burst can still reach two replicas and end the session. Recommendation: a 10-second grace in identity (a reused token within 10 s of its rotation returns the same next session, stored sealed), as Supabase's reuse interval did.
- Q2: four emails are still sent by web through Brevo (`lib/email/send.ts`): the university request link (people's `RequestUniversity` takes web's token by design), and the university and organisation emails of slice D. prd.md "Traffic in and out" wants every call out from services. Recommendation: a notify `SendTransactional` method with these templates, before cutover (W14), so Brevo goes with Supabase.
- Q3: Cloudflare Turnstile is still verified by web on the marketing forms (request a university, talk to us); identity verifies it for sign-in and sign-up. Recommendation: the owners (people, market) take the token and verify it, as identity does.
- Q4: the agreement page shows "What changed" to an account that finished onboarding (it accepted an earlier version), since identity has no read of past acceptances. Recommendation: add `has_accepted_before` to `GetGateState` if a Google sign-up after onboarding ever needs the update wording.
- Q5: an account signed out elsewhere (password change, "sign out everywhere") keeps its access token until it expires (10 minutes at most) and is signed out at the next refresh, as decisions 2026-11-25 Q3 and Q11 set; the auth spec forces the refresh. Recommendation: keep.

## Left for later workstreams

- W14 cutover: web's env (`CORE_A_URL`, `CORE_B_URL`, `USER_TOKEN_JWKS_URL`, `SERVICE_TOKEN_KEY` from Key Vault, `NEXT_PUBLIC_REALTIME_URL`, `NEXT_PUBLIC_MEDIA_URL`, `GOOGLE_CLIENT_ID`) in deploy; identity's JWKS reachable from web and the services (`USER_TOKEN_JWKS_URL` is not set in `deploy/modules/apps.bicep` for the services yet).

## Results

Resume notes (2026-12-03): all slices are merged on `w13`; every spec is ported to the stack (A by the lead, C and D by porting agents, B by slice B). E2E passes run one at a time with `$CLAUDE_JOB_DIR/tmp/e2e-run.sh` under the shared lock. A and B: 103 passed, 11 failed before the fixes in "W13: chat keeps one bubble ..." (re-run pending); C and D: not yet run; the portal pass: not yet run.

Phase A (2026-12-02, local): `auth.spec.ts` 13 of 17 on the stack before the spec fixes (the composer test waits for slice B); identity contract tests (signup, security) 38 of 38; people's domain directory on both transports.
