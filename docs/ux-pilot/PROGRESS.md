# UX Pilot Findings — Progress & Batch Plan

Branch: `ux-fixes` (branched from `azure` at `7cfd17b`)
Source ledger: [`docs/ux-pilot/findings.csv`](findings.csv) (158 findings: `UX-001`–`UX-158`)

> Every row in `findings.csv` is treated as a claim to verify in the running app (Playwright 390px + desktop) or prove from code before fixing or rejecting.

---

## Baseline Health (before UX fixes)

| Check | Command | Status | Notes |
| --- | --- | --- | --- |
| Typecheck | `pnpm -r --workspace-concurrency=1 --no-bail typecheck` | **Pass** | All 24 workspace packages passed (`0` errors). |
| Lint | `pnpm -r --workspace-concurrency=1 --no-bail lint` | **Pass** | All 24 workspace packages passed (`0` warnings/errors, `migrations: ok`). |
| Lint / contract tests | `pnpm --filter @skilient/lint test` | **Pass** | 3/3 files, 56/56 tests passed (`events.json`, migrations, journey TODOs). |
| Web unit tests | `pnpm --filter web test` | **Pass (with 1 load-timeout flake)** | 556/557 passed in full parallel run; `tests/unit/eslint-rules.test.ts > blocks the service-role client outside allowed folders` timed out at 20 s under worker contention and **passed 5/5 standalone** (`10.6 s`). |
| Build | `pnpm --filter web build` | **Pass** | Compiled & generated 142/142 routes cleanly (requires network for `next/font/google`). |
| Service unit/container tests | Per-service suites (`community`, `credentials`, `ranking`, `work`) | **Deferred to per-fix verification** | Run per touched service with `TESTCONTAINERS_RYUK_DISABLED=true` due to 7.5 GiB host RAM limit. |

---

## Shared-Cause Groups (fix once as shared pieces before dependent rows)

1. **One source of truth for counts, tiers & score** (Batch 1): `UX-002`, `UX-003`, `UX-025`, `UX-059`
2. **Offline / failed-action handling keeping drafts** (Batch 1 + 2A): `UX-007`, `UX-079` (shared error-catching helper across composers & forms)
3. **Confirm dialog + undo toast (replaces native `confirm()`)** (Batch 2A): `UX-001` (umbrella) → unlocks `UX-028`, `UX-033`, `UX-039`, `UX-066`, `UX-068`, `UX-071`, `UX-092`, `UX-094`, `UX-095`, `UX-132`, `UX-147`
4. **Pending/disabled state, action toasts & job ETAs** (Batch 2A): `UX-102` (umbrella) → unlocks `UX-006`, `UX-027`, `UX-061`, `UX-108`, `UX-135`, `UX-136`, `UX-139`, `UX-144`, `UX-146`
5. **Unsaved-changes guard** (Batch 2A): `UX-018`, `UX-043`, `UX-049`
6. **`rem` typography & scaling** (Batch 2B): `UX-019`
7. **Accessible names, ≥24px hit areas, focus return & keyboard nav** (Batch 2B): `UX-021`, `UX-044`, `UX-050`, `UX-080`, `UX-112`, `UX-122`, `UX-145`, `UX-151`
8. **Hide recruiter/portal copy & categories behind `portals` flag** (Batch 2B): `UX-046`, `UX-048`

---

## Batch Plan

| Batch | Focus | UX IDs | Count | Status |
| --- | --- | --- | ---: | --- |
| **Batch 1** | High: data loss, money, verification trust & one-source-of-truth counts/score | `UX-014`, `UX-007`, `UX-006`, `UX-017`, `UX-004`, `UX-002`, `UX-003`, `UX-025`, `UX-059`, `UX-005` | 10 | Done (8 Fixed, 1 Rejected, 1 Needs decision) |
| **Batch 2A** | Shared primitives: confirm/undo, pending/toast/ETAs, unsaved-changes, offline chat | `UX-001` (Done), `UX-018` (Done), `UX-102`, `UX-043`, `UX-049`, `UX-079` | 6 | In progress (2 Fixed, 4 Pending) |
| **Batch 2B** | Shared primitives: `rem` type scale, a11y (focus/names/hit areas/menus), portal-flag gating | `UX-019` (Done), `UX-021`, `UX-044`, `UX-050`, `UX-080`, `UX-112`, `UX-122`, `UX-145`, `UX-151`, `UX-046`, `UX-048` | 11 | In progress (1 Fixed, 10 Pending) |
| **Batch 3** | Remaining High rows: onboarding, search/nav, proof tasks, check-in code | `UX-008`, `UX-009`, `UX-010`, `UX-011`, `UX-012`, `UX-013`, `UX-015`, `UX-016` | 8 | Done (8 Fixed) |
| **Batch 4** | Medium S: auth, account, security & privacy | `UX-022`, `UX-045`, `UX-047`, `UX-051`, `UX-052`, `UX-053`, `UX-054`, `UX-055`, `UX-056`, `UX-057` | 10 | Pending |
| **Batch 5** | Medium S: home/feed, friends/chat & shared terminology | `UX-023`, `UX-024`, `UX-031`, `UX-032`, `UX-033`, `UX-034`, `UX-035`, `UX-036`, `UX-037`, `UX-038`, `UX-039`, `UX-040`, `UX-041`, `UX-042` | 14 | Pending |
| **Batch 6A** | Medium S: CV/Record & skills/paths/swaps | `UX-027`, `UX-028`, `UX-029`, `UX-030`, `UX-058`, `UX-060`, `UX-061`, `UX-062`, `UX-063` | 9 | Pending |
| **Batch 6B** | Medium S: societies/events & ventures | `UX-064`, `UX-065`, `UX-066`, `UX-067`, `UX-068`, `UX-069`, `UX-070`, `UX-071`, `UX-072` | 9 | Pending |
| **Batch 7** | Medium M: responsive reflow, WCAG spacing, hierarchy, phone layout & rail | `UX-073`, `UX-074`, `UX-075`, `UX-076`, `UX-077`, `UX-087`, `UX-088`, `UX-098` | 8 | Pending |
| **Batch 8** | Medium M: chat, notifications, feed & account/auth flows | `UX-078`, `UX-081`, `UX-082`, `UX-083`, `UX-084`, `UX-085`, `UX-086`, `UX-089`, `UX-090`, `UX-091` | 10 | Pending |
| **Batch 9** | Medium M: GitHub repos, societies/events & ventures logic | `UX-092`, `UX-093`, `UX-094`, `UX-095`, `UX-096`, `UX-097`, `UX-099`, `UX-100`, `UX-101` | 9 | Pending |
| **Batch 10** | Low S: copy, CV verify, chat/notifications & feed polish | `UX-105`, `UX-106`, `UX-108`, `UX-109`, `UX-110`, `UX-111`, `UX-113`, `UX-114` | 8 | Pending |
| **Batch 11** | Low S: onboarding, tour, navigation, settings & auth polish | `UX-115`, `UX-116`, `UX-117`, `UX-118`, `UX-119`, `UX-120`, `UX-121`, `UX-123`, `UX-124`, `UX-125`, `UX-126`, `UX-127`, `UX-128`, `UX-129` | 14 | Pending |
| **Batch 12A** | Low S: skills/paths/swaps & societies/events polish | `UX-130`, `UX-131`, `UX-132`, `UX-133`, `UX-134`, `UX-135`, `UX-136`, `UX-137`, `UX-138`, `UX-139`, `UX-140`, `UX-141`, `UX-142`, `UX-143` | 14 | Pending |
| **Batch 12B** | Low S: ventures polish | `UX-144`, `UX-146`, `UX-147`, `UX-148`, `UX-149`, `UX-150` | 6 | Pending |
| **Batch 13** | Low M + Info: feed LCP, settings IA, swaps select, profile preview, Yearbook check | `UX-152`, `UX-153`, `UX-154`, `UX-155`, `UX-156` | 5 | Pending |
| **Decisions** | Product/policy decisions (not implemented without sign-off; `UX-005` also counted in Batch 1 triage) | `UX-005`, `UX-026`, `UX-103`, `UX-104`, `UX-107`, `UX-158` | 5 (+1) | Needs decision |
| **Non-code** | Operational / production-content items | `UX-020`, `UX-157` | 2 | Listed below |

Total unique rows: **158 / 158**.

---

## Open Decisions (Ask user — do not decide unilaterally)

| ID | Summary | Current Code Behaviour | Recommendation |
| --- | --- | --- | --- |
| **UX-005** | Share links require Spark tier (`100 pts` + peer-verified contribution); nothing mentions this before `/me/cv`, and `/verify` superseded copy says "Ask them for their latest link." | `services/credentials/src/store/cv.ts:38` refuses with `share_spark` below Spark; `apps/web/components/cv/share-links.tsx:33` explains it only inside `/me/cv`; `services/people/src/domain/shell.ts:126` checklist item says `"Build your CV"` with no mention of the Spark unlock; `apps/web/lib/cv/status.ts:31` says `"Ask them for their latest link."` | **Option A (Recommended):** Keep the Spark gate (preserves anti-spam / meaningful-CV bar), surface the rule early in the getting-started checklist note (`"Share links open at Spark"`) and on `/me/score` next-tier benefits, and update `/verify` superseded copy to `"Ask them for their latest code or link."` **Option B:** Allow 1 expiring share link at Raw tier for verified students so newcomers can test sharing immediately. |
| **UX-026** | `'Raw tier on Skilient'` is printed twice on the signed CV (header & summary), signalling bottom tier to employers. | `apps/web/lib/cv/document.ts` prints `standing` (`Raw tier on Skilient`) in the CV header and `services/credentials/src/store/snapshot.ts` includes it in the summary. | **Recommended:** Hide the tier label on the CV below `Spark` by default (since `Raw` means "newly ranked, still building"), and optionally offer a "Show tier on CV" toggle in CV settings for Spark+. |
| **UX-103** | 2-hour seed stage hides new posts from new students at small universities. | `services/content` holds new posts in a 2-hour seed stage shown to a sample before broader distribution. | **Recommended:** Bypass or shrink the seed-stage sample gate for a university when active student count is below a small threshold (e.g. `< 100` active students), while keeping anti-spam/rate limits intact, and backfill quiet feeds with recent university posts. |
| **UX-104** | Self check-in for society events. | Code inspection (`services/community/src/store/checkin.ts:164-184`) shows `society_event_code` and `self_check_in` exist in the backend, and `apps/web/app/(app)/events/[id]/attend/page.tsx` exists; verify whether the UI exposes self check-in for society events or only university events. | **Recommended:** Confirm whether society events should expose the rotating QR/code self check-in in `/events/[id]/check-in` + `/events/[id]/attend` (or if task T116 should be removed to keep door-only check-in for society Record integrity). |
| **UX-107** | Leaderboard shows `#1 of 1 on this board` for tiny boards. | `services/ranking` + `apps/web/app/(app)/leaderboard/page.tsx` renders any board with `>= 1` ranked student. | **Recommended:** Below a minimum board size (e.g. `< 5` ranked students), replace the `#1 of 1` rank banner with the student's tier ladder + a plain note (`"Rankings open once 5 students at <university> are ranked"`). |
| **UX-158** | No data export on Delete account. | Delete account flow states there is no data export at launch. | **Recommended:** Scope a post-pilot self-service JSON export (profile, posts, ventures, contributions, Record, CV snapshots) queued as an async job with expiring download link, rather than bundling it into UX bug fixes. |

---

## Non-Code / Production Content Items (for User / Ops)

- **UX-020** (*Not enough content for discovery — High, Live only*): Production/staging content seeding (openings, university feed posts, recruiting ventures, society events, inductions, project ideas, swap teachers, multiple ranked students) must be seeded in staging or a test university before user sessions.
- **UX-157** (*Society name typo — Info, Live only*): Production society name `'Nutech Entreprenurship Club'` has a typo; ask the society president (or update via ops/president rename) to fix it to `'NUTECH Entrepreneurship Club'`.

---

## Session Log

### Session 1 — Setup & Batch 1 (Complete)
- Created branch `ux-fixes` from `azure` (`7cfd17b`) and recorded baseline checks + 158-row batch plan (`7edc2eb`).
- **Fixed (8):**
  - `UX-014` (`aba620c`): Synced pre-hydration DOM values into controlled `Input` / `Textarea` fields on mount (`useLayoutEffect`); added hydration unit test in `apps/web/tests/unit/components.test.tsx` and verified on `/signup` at 390px and 1280px.
  - `UX-006`, `UX-007` (`548b7d2`): Added `safeAction` offline/network catcher, explicit upload/submit progress states (`Uploading…` / `Uploading N photos…` / disabled submit), draft + image preservation offline with automatic post-on-reconnect and cancel control across feed composer, venture updates, comments, and `RpcForm`; added `apps/web/tests/unit/safe-action.test.ts` and verified in Playwright (390px + 1280px).
  - `UX-017` (`91c4bec`): Replaced one-tap event cancellation with `CancelEventPanel` dialog showing active registrants and paid refund totals (`PKR ...`); stopped issuing QR payloads for cancelled events, refused self check-in, and rendered `Cancelled` status + cancellation/refund notice on `/events/[id]/ticket` and event cards; added assertions to `services/community/test/journeys/paid.journey.test.ts` and verified in Playwright (390px + 1280px).
  - `UX-004` (`4c418f6`): Subscribed `credentials` to `venture.updated` (`packages/contracts/events.json`, `services/credentials/src/store/consumers.ts`, `services/credentials/src/store/issue.ts`) so abandoning an `in_progress` venture enqueues an idempotent `cv-issue` refresh that omits it and supersedes the previous CV version; added journey test in `services/credentials/test/journeys/record-cv.journey.test.ts` and verified end-to-end in Playwright (390px + 1280px).
  - `UX-002` (`2f081f1`): Added `myScoreMeta` (`computed_at`, `held_since`, `current_formula_version`) in `services/ranking`, surfaced a top-level "Score under review" card above the hero showing published vs pending totals, held-since and last-calculated dates, 3-day review expectation, and frozen-breakdown note, rendered the formula version once without v1/v2 contradiction, and updated `/me` score tile hint; added assertions to `services/ranking/test/journeys/ranking.journey.test.ts` and verified in Playwright (390px + 1280px).
  - `UX-003`, `UX-059` (`8f9971c`): Added `includeCurrent` to `<Ladder>` so tiers reached counts the current tier (Spark = `2 of 6`) without affecting in-progress path ladders; rounded `points()` and next-tier requirement strings to whole numbers; synced `/notifications` with authoritative `notify.unreadCount` (showing older-page unread counts, keeping `Mark all read` available for off-page unread rows, and syncing `NavBadges`); updated `services/work/src/store/github.ts:githubState` to report canonical active repo/commit/skill totals on completed syncs and synthesize a completed status when extracted commits exist without a sync job row; added unit tests (`ranking.test.ts`, `components.test.tsx`), contract assertions (`services/work/test/contract/work.test.ts`), and verified in Playwright (390px + 1280px).
- **Rejected (1):**
  - `UX-025`: Already fixed on `azure` in W13 commit `478d1ada82` (`services/credentials/src/store/cv.ts:244` filters `l.revoked_at is null and (l.expires_at is null or l.expires_at > now())`). Verified live in Playwright on both 390px and 1280px after seeding 2 expired `credentials.cv_share_links` rows: `/settings/privacy` shows `0 active share links` and `/me/cv` omits both.
- **Needs decision (1 in Batch 1):**
  - `UX-005`: Spark tier requirement for CV share links (documented in Open Decisions above with Option A / B recommendation).
- **Untested / ops-side caveats:**
  - `UX-002`: Clearing stale 35-day-old anti-gaming flags in the production ops queue is an ops action (production DB untouched).
  - `UX-059`: Real GitHub OAuth app installation/resync was not run against GitHub.com; verified against fake GitHub in `work.test.ts` and seeded connected repo/commits in the local stack.
  - `UX-004`: Re-issuing any pre-existing production CVs that already contain previously abandoned ventures requires running a one-off refresh / waiting for monthly refresh on production (not run against production).
- **Next session:** Start **Batch 2A** (`UX-001`, `UX-102`, `UX-018`, `UX-043`, `UX-049`, `UX-079`).

### Session 2 — All 11 Remaining High-Priority Code Fixes (Complete)
- Progress: **21 / 158 resolved** (19 Fixed, 1 Rejected, 1 Needs decision). **All 18 code High-priority rows are now Fixed**; only `UX-005` (Needs decision) and `UX-020` (non-code production seeding) remain among High rows.
- **Fixed (11):**
  - `UX-001` (`68681f9`): Mounted `<Toaster>` globally in `ThemeProvider` with `useOptionalToast()`, created shared `<ConfirmDialog>`, replaced all `window.confirm()` calls (`ActionButton`, `RpcForm`), and wired confirmation dialogs / Undo toasts across all 12 destructive controls (comment delete, society unfollow, path unfollow, dismiss suggestion, chat message delete, Record share revoke, venture application accept/decline/withdraw, contribution confirm, event cancel, presidency handover, bulk closeout issue, induction accept/decline); added `ConfirmDialog` unit test and verified in Playwright (390px + 1280px).
  - `UX-018` (`d94e84d`): Built reusable `UnsavedChangesProvider` / `useTrackDirty` / `UnsavedChangesGuard` (`beforeunload`, in-app link interception via `<ConfirmDialog>`, dirty-section banner) and wired all four sections on `/ventures/[id]/manage`; added `unsaved-changes.test.tsx` and verified in Playwright (390px + 1280px).
  - `UX-019` (`bf69338`): Converted root `html` font-size to `93.75%` and all `--text-*` design tokens (plus remaining `px` font sizes) to `rem`; updated `BottomTabs`, `TopBar`, and `CommandMenu` so labels and search controls scale cleanly at `24px` root size without overlap; verified in Playwright (390px + 1280px).
  - `UX-008`, `UX-009`, `UX-010` (`33620f4`): Added `SetClaimedSkills` RPC in `work` (`packages/contracts`, `perf/budgets.json`, `services/work`) preserving L0 rows during skill recompute, built `ClaimedSkillsEditor` on `/me/skills` and `/onboarding/skills`; loaded recruiting university/public ventures with open roles onto `/onboarding/people`; stopped `TourHost` from auto-redirecting deep links (starts only via `?tour=1` on `/feed`, yields on external navigation); added `work.test.ts` contract assertions and verified in Playwright (390px + 1280px).
  - `UX-011`, `UX-012`, `UX-013` (`3dad872`): Indexed all student places, sub-levels, Settings subpages, `/appeals`, `/verify`, and legal pages in `apps/web/lib/command-items.ts` with `rankCommandItems()` penalizing `/openings/*` shortcuts below standalone pages (`command-menu.test.ts`); allowed filter-only `searchPeople` in `services/people` and `/explore` without a 2-char name query while respecting university scope (`people.test.ts`, `search.golden.test.ts`); surfaced Explore, Events, Societies, Tickets, Paths, Record, and Skill swap from `/me` (2 taps from Home on phone) and linked `/appeals` from `/settings` and `/settings/privacy`; verified in Playwright (390px + 1280px).
  - `UX-015` (`a3c6c67`): Added forward-only idempotent migration `services/work/migrations/0012_seed_starter_proof_tasks.sql` seeding an active proof task for all 50 remaining starter-path skills (62/62 covered) and hid the proof-task prompt in `path-ladder.tsx` when no tasks exist; added assertions in `services/work/test/journeys/growth.journey.test.ts` and verified in Playwright (390px + 1280px).
  - `UX-016` (`eb6dc77`): Derived printed 8-char ticket codes from event-secret HMAC (`ticketShortCode`, avoiding UUIDv7 65-second prefix collisions) and updated `services/community/src/store/checkin.ts:scan` to accept both full signed QR payloads and printed 8-char codes (with constant-time HMAC matching + unique legacy fallback), plus updated `CheckInConsole` input hint; added unit & journey tests (`domain.test.ts`, `events.journey.test.ts`, `checkin.json` golden replay) and verified in Playwright (390px + 1280px).
- **Next session:** Finish remaining shared primitives in **Batch 2A** (`UX-102`, `UX-043`, `UX-049`, `UX-079`) and **Batch 2B** (`UX-021`, `UX-044`, `UX-050`, `UX-080`, `UX-112`, `UX-122`, `UX-145`, `UX-151`, `UX-046`, `UX-048`).
