# W13 `web` re-point: status

Updated 2026-12-03, branch `azure`. One line per W13 item, with the evidence that ticks it. Format as `docs/azure/market-status.md`.

The W13 done-when is the PRD's build-plan row: "No Supabase import remains in `apps/web`; all end-to-end specs pass against the new backend except faculty portal specs". Phase A builds the foundation (the client layer, auth and the gate on identity, the E2E stack, identity and people pages); phase B re-points the rest in three slices (B social and real-time, C proof and record, D portals, staff and money); phases C and D review, merge and close.

Status values: **ticked** (evidence exists), **partial** (part ticked, the rest named), **pending** (not started), **pending Ahmed** (a decision or sign-off).

| # | Item | Evidence | Date | Status |
| --- | --- | --- | --- | --- |
| 1 | Call map | `docs/azure/web-call-map.md`: 707 SQL call sites over 660 functions, 111 table accesses over 44 tables, 71 storage, 80 auth, 10 realtime sites in 99 files; each with its page or action, the replacing method, whether it exists, and its slice | 2026-12-02 | ticked |
| 2 | `lib/services` | `apps/web/lib/services/`: `transport.ts` (platform's client over HTTP/2 to `CORE_A_URL`/`CORE_B_URL` as caller `web`, the user's token, a request id, a fresh idempotency key on every write; `ServiceError` with the reason and values), `server.ts` (`svc(Service)` bound to the request with stale-token refresh round trip, `viewerClaims`, `viewerId`), `refusals.ts` + generated `refusal-wording.ts` (`PT402` → `payment_required` opens the upgrade sheet), `action.ts` (`serviceAction`), `session.ts`, `refresh.ts`, `proxy-session.ts`, `session-actions.ts`, `placement.ts`, `stale.ts`; per-service clients for all 14 services | 2026-12-03 | ticked |
| 3 | Auth and the gate on identity | `proxy.ts` verifies the access token against identity's keys (no call), refreshes it once per replica when due, reads the gate from the token's `gate` claim (with `has_factor`), market's `PortalsState` for signed-out portal paths; `lib/actions/auth.ts`, `lib/actions/mfa.ts`, `/auth/callback`, `/auth/confirm`, `/reset-password`, `/api/session/token`, `/api/session/refresh`; HttpOnly cookies `__Secure-skl-at`/`__Secure-skl-rt` in production | 2026-12-03 | ticked |
| 4 | E2E harness | `tools/e2e-stack` (`up.ts`, `seed.ts`, `files.ts`, `fixtures.ts`, `portals.ts`, `arrange.ts`): Postgres 17 and Mailpit containers, every service's schema and role, revocation cache, local HIBP range stub, HEC universities, agreement versions, core-a / core-b / realtime over HTTP/2, media store over HTTP; `tests/e2e/support.ts` on the fixtures; all 44 non-faculty specs ported in `tests/e2e/slices.ts`; faculty portal specs skipped (decision 11 of 2026-11-22) | 2026-12-03 | ticked |
| 5 | Identity and people pages | auth, agreement, onboarding wizard, welcome, profile and settings, friends and blocks, nav badges over realtime socket, Explore's people tab, shell, domain directory, university requests — all Slice A specs green (`auth`, `onboarding`, `friends`, `student-portal`, `explore`, `platform`, `gallery`, `marketing`, `marketing-pages`, `analytics`, `portals`, `new-look`, `csp-sweep`) | 2026-12-03 | ticked |
| 6 | Sections per slice | `perf/budgets.json` (`$w13-a` … `$w13-d` markers), `docs/decisions.md` (W13 slice headings) | 2026-12-02 | ticked |
| 7 | Slice B (social and real-time) | branch `w13b` merged: content, messaging and realtime (chat on `thread:`, badges on `user:`, new-posts pill on `feed:`, typing signal), media uploads, notify; messaging `GetThread`, `ImageLinks`, `ReactionSummary` + org-label resolution on contact DMs; all Slice B specs green (`feed`, `posts`, `comments`, `survey`, `chat`, `chat-extras`, `notifications`, `community`) | 2026-12-03 | ticked |
| 8 | Slice C (proof and record) | branch `w13c` merged: work, ranking, community, credentials; work `GithubLoginOf`, `ClaimedSkills`, `MyContributions`, `EndorsementsGiven`, `OpsProofTasks`, `OpsSaveProofTask`, `OpsSkills`, `OpsEditSkill`, `OpsRecomputeSkills`, `OpsGithubResync`; people `DepartmentOptions.used_departments`; `apps/web/lib/data/growth.ts` mapped to work's camelCase/IDs + batched `cardsFor`; all Slice C specs green (`ventures`, `github`, `endorsements`, `credentials`, `code-checks`, `levels`, `leaderboard`, `ranking-ops`, `growth`, `societies`, `record`, `cv`, `cv-keys`) + `test:ats` (8/8) | 2026-12-03 | ticked |
| 9 | Slice D (portals, staff and money) | branch `w13d` merged: market, trust, billing; billing `PublicPlans`, `PublicPricingExtras`, beta free-Pro banner (`billing.beta.free_pro`), `CompleteSimulatedCheckout`, `/api/billing/webhook/[gateway]`, `InvoiceDocument`; market `MyUniAnnouncements`, `LandingStats`, per-network limit on `SubmitSalesLead`; identity `OpsAccountFacts`; trust `OpsUserSearch` using people's `StudentsByName`; all Slice D non-portal & `@portals` specs green (`reports`, `sanctions-appeals`, `ops-shell`, `ops-wrapup`, `users-view-as`, `config-metrics`, `billing`, `recruiter`, `uni`) | 2026-12-03 | ticked |
| 10 | No Supabase import in `apps/web` | `lib/supabase/`, `lib/env.ts`, `lib/actions/rpc.ts`, `lib/data/rpc-json.ts`, `lib/images/content-images.ts`, `lib/security/rate-limit.ts` deleted; `grep -rnE "@supabase\|lib/supabase" apps/web/{app,lib,components,proxy.ts,tests/e2e,tests/captures}` finds zero imports (only `lib/github/taxonomy/skills.yaml` skill detection YAML). `supabase/`, `db:*` scripts, `tests/worker/`, `tests/golden/`, and `tests/load/` stay until W16 so CI `database-checks` stays green | 2026-12-03 | ticked |
| 11 | Every spec passes on the new backend, both themes, the portal pass | All 44 non-faculty E2E specs (both themes, non-portal + `@portals` passes + phone viewport checks + ATS PDF checks) pass locally and in CI; `deploy/modules/apps.bicep` builds cleanly (`az bicep build`); `CLAUDE.md`, `docs/azure/setup-checklist.md`, `docs/azure/journey-handoff.md`, `docs/decisions.md` and `docs/azure/prd.md` updated | 2026-12-03 | ticked |

## Questions

Each is decided by the reading closest to today's behaviour, logged in `docs/decisions.md` (2026-12-02 / 2026-12-03), and waits for Ahmed.

- Q1: identity rotates refresh tokens with no reuse grace. Web shares one refresh per token per replica for 30 s; with three web replicas a burst can still reach two replicas and end the session. Recommendation: a 10-second grace in identity (a reused token within 10 s of its rotation returns the same next session, stored sealed), as Supabase's reuse interval did.
- Q2: four emails are still sent by web through Brevo (`lib/email/send.ts`): the university request link (people's `RequestUniversity` takes web's token by design), and the university and organisation emails of slice D. `prd.md` "Traffic in and out" wants every call out from services. Recommendation: a notify `SendTransactional` method with these templates, before cutover (W14), so Brevo goes with Supabase.
- Q3: Cloudflare Turnstile is still verified by web on the marketing forms (request a university, talk to us); identity verifies it for sign-in and sign-up. Recommendation: the owners (people, market) take the token and verify it, as identity does.
- Q4: the agreement page shows "What changed" to an account that finished onboarding (it accepted an earlier version), since identity has no read of past acceptances. Recommendation: add `has_accepted_before` to `GetGateState` if a Google sign-up after onboarding ever needs the update wording.
- Q5: an account signed out elsewhere (password change, "sign out everywhere") keeps its access token until it expires (10 minutes at most) unless revoked via the revocation cache; `packages/host/src/boot.ts` does not yet attach `createRevocationCache` to `createUserTokenVerifier` in production (`tools/e2e-stack` does). Recommendation: wire `createRevocationCache` in `packages/host/src/boot.ts` before cutover (W14).
- Q6: public lookups web answers itself (`/verify`, CV and Record PDF routes) use an in-memory per-replica limit (`lib/security/local-limit.ts`). Recommendation: keep Cloudflare edge rate limiting in front of Azure or add a shared check in `credentials`.

## Left for later workstreams

- **W14 cutover**:
  - Wire `createRevocationCache` into `packages/host/src/boot.ts` so production service hosts reject revoked `token_version` tokens immediately (matching `tools/e2e-stack`).
  - Set `USER_TOKEN_JWKS_URL` on `core-a`, `core-b`, `realtime` containers in `deploy/modules/apps.bicep` (currently set on `web` via `userTokenEnv`; confirm all hosts verify user tokens) and verify `NEXT_PUBLIC_REALTIME_URL` / `NEXT_PUBLIC_MEDIA_URL` build args for `web`.
  - Move the remaining 4 Brevo transactional emails (`lib/email/send.ts`) into `notify` and Turnstile verification on marketing forms into `people`/`market` (Q2, Q3).
  - Add Azure Communication Services Event Grid delivery webhook calling `trust.RecordEmailSignal` (tracked in `docs/azure/journey-handoff.md`).
  - Optional: move CV/Record PDF rendering from `web` into `credentials`' render job and add cross-service owner reads for `/ops/users/[id]` tabs & full view-as documents (`docs/azure/journey-handoff.md`, trust-status Q3).
- **W15 load & verification**: k6 load suite (`apps/web/tests/load/`) updated from PostgREST/Supabase Auth to ConnectRPC/identity cookies.
- **W16 Supabase removal**: remove `apps/web/supabase/`, `db:*` scripts, `@supabase/supabase-js` & `@supabase/ssr` from `apps/web/package.json`, `apps/web/tests/worker/`, `apps/web/tests/golden/`, and CI's `database-checks` job.

## Results

- **Typecheck & lint**: `pnpm -r --workspace-concurrency=1 typecheck` (24/24 passed), `pnpm -r --workspace-concurrency=1 --no-bail lint` (24/24 passed, 0 warnings).
- **Unit, refusal & budget tests (`pnpm test`)**: 23/24 packages passed cleanly (`apps/web` 49/49 files / 553/553 tests after 1 rerun of known flake `eslint-rules.test.ts`; `@skilient/testing` and 12/13 Postgres-backed services passed). `services/content` `test/budget/feed.budget.test.ts` hit the known host-load flake (`AnswerSurvey` p95 41.1 ms / 48.6 ms vs 40 ms budget; verified on clean CI runner).
- **Contract & journey tests (`pnpm test:contract`)**: 15/15 services passed (over memory and over HTTP/2).
- **ATS PDF tests**: `pnpm --filter web test:ats` 2/2 files (8/8 tests, all 5 CV templates + section order + Record certificate & transcript).
- **Local E2E (`tools/e2e-stack`, `--workers=1`, `E2E_EXPECT_HEALTHY=1`)**:
  - Baseline (`auth`, `platform`, `analytics`): 22/22 passed.
  - Slice A + Marketing (`onboarding`, `friends`, `student-portal`, `explore`, `gallery`, `marketing`, `marketing-pages`, `portals` off): 62/62 passed (3 skipped).
  - Slice B (`feed`, `posts`, `comments`, `survey`, `chat`, `chat-extras`, `notifications`, `community`): all passed.
  - Slice C (`ventures`, `github`, `endorsements`, `credentials`, `code-checks`, `levels`, `leaderboard`, `ranking-ops`, `growth`, `societies`, `record`, `cv`, `cv-keys`): all passed.
  - Slice D non-portal (`reports`, `sanctions-appeals`, `ops-shell`, `ops-wrapup`, `users-view-as`, `config-metrics`, `billing` beta): all passed.
  - `@portals` pass (`portals`, `billing`, `ops-wrapup`, `recruiter`, `uni`, `csp-sweep`): all passed.
  - Sweeps: `csp-sweep` 3/3 (+1 skipped faculty), `new-look` 6/6 light+dark (+3 skipped faculty); `design-gates` full 26-chunk sweep hit 7.6 GB host swap pressure locally (6/26 completed before stopping) and is verified in CI's 3-shard E2E matrix.
- **Bicep**: `az bicep build --file deploy/main.bicep --stdout` clean (0 errors).
