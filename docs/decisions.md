# Decisions log

Append-only. One dated entry per product decision, with the reason. Carried over from the planning sessions (TechShiner repo, `.claude/wiki/decisions.md`); the PRD already reflects every entry below. Add new entries at the bottom.

- 2026-09-24: Product renamed TechShiner → Skilient. The PRD is re-scoped
  from MVP to the full production platform plus business model; the stack
  stays on Next.js. Why: Ahmed's call via comments on the rebuild PRD doc.
- 2026-09-25: Rebuild PRD is one single launch of the full platform (no
  R1–R4 releases). Visual direction "Editorial": Spectral for the platform,
  Montserrat only in the wordmark, logo ink #0E0D0B + vermillion #C03910.
  No Claude/AI API anywhere. Mentorship and the other revenue streams are
  post-launch (separate doc). Why: Ahmed's calls while fleshing out the PRD.
- 2026-09-25: Ranking v1 = Proof (Work 45, Skills 20, Endorsements 15,
  Credentials 5) + Momentum 15; creator 1.3x; decay after 14 idle days,
  paused in exam periods. Why: Ahmed resolved the formula conflict.
- 2026-09-25: University records of individual students only on Growth and
  Campus plans, no student opt-out (covered by the signup user agreement);
  the student sees who viewed their record only on Pro.
- 2026-09-25: Student portal: five tabs (Home, Opportunities, Ventures, Chat,
  Me), progress card on the feed, opportunities hub, graduate accounts. No
  installable app or web push at launch (in-app + email only), and no
  "download my data" export.
- 2026-09-25: Admin portal (`/ops`): four staff roles (moderator, trust
  reviewer, accounts, super admin) with 2FA and an append-only audit log;
  read-only "view as user", logged and the user is notified; one appeal
  per decision, decided by different staff, final; recruiter orgs are
  verified manually before contact requests; prices, weights and flags are
  editable in the ops UI (versioned); staff see only the chat messages
  attached to a report.
- 2026-09-25: Signup/onboarding: students need a verified university email
  AND a student ID card reviewed by Trust staff before full access (they can
  finish onboarding while pending; ID images deleted 30 days after review).
  Google sign-in allowed only for university-domain accounts. GitHub step
  skippable. Guided nav tour auto-starts; nav tooltips, first-visit tips and
  a getting-started checklist included. No help centre at launch; a feedback
  centre instead. User agreement ships as a headings-only template that
  Ahmed will write later.
- 2026-09-25: Student ID card check dropped. Students sign up with their
  university email (or university Google account) only.
- 2026-09-25: Feed has no likes, reactions, saves or share-to-chat. The
  micro-survey replaces likes; the only public signal is "X find this
  informative / X find this interesting". A hidden algorithm ranks posts
  from trigger conditions (seed -> full -> global boost), survey answers
  and comments, with time decay. Two feeds: University Feed and Global Feed.
  Invite posts always link a venture. No image alt text.
- 2026-09-25: Ventures: max 6 members; deliverables and chat are members
  only; cross-university allowed for public ventures. Chat: images only (no
  PDFs), typing indicator, DM read receipts that can be turned off, no
  friend group chats.
- 2026-09-25: Micro-survey is a permanent tick/cross strip under every
  surveyable post: readers may ignore it but can't dismiss or skip it. Up to
  3 questions per reader per post, drawn from 12 dimensions (~25 questions).
  Full per-post survey breakdown for authors is a paid feature
  (entitlement `insights.post_survey`).
- 2026-09-25: Micro-survey: one question per reader per post (replaces
  "up to 3"). The question is assigned on first view and never changes;
  dimensions are balanced by target shares (Informative 25%, Interesting
  25%, the rest split the other 50%).
- 2026-09-25: Landing page: hero subline "Build with classmates, prove your
  skills with real work, and get recognised by recruiters. No more rejected
  CVs."; feed line "Posts go viral because they provide value, not
  entertainment"; evidence levels not explained on the landing page.
  Marketing pages default to dark. No fade-and-rise reveals: one focal hero
  sequence plus a scroll-linked tier ladder (impeccable/taste-skill
  compliant). Separate /recruiters, /universities, /faculty pages;
  university email field with live detection; live numbers shown once each
  passes 200; no per-university landing pages; /demo dropped; English only.
- 2026-09-25: Theme: marketing pages and the signed-in app both follow the
  device setting (next-themes default "system"), with a manual toggle.
  Supersedes the earlier "marketing pages default to dark" line.
- 2026-09-25: Performance: baseline is a mid-range Android on 4G (3G must
  work). Hosting in Mumbai (Supabase ap-south-1, Vercel bom1). Launch
  capacity 5,000 accounts, 500 daily actives, 100 online at once, sized for
  a 3x busy-moment peak (300 online). No video in posts (images only). No
  data-saver mode. CI performance budgets are report-only with ~10% leeway,
  never blocking a merge.
- 2026-09-25: Observability: Sentry for errors, Axiom for logs (30 days),
  PostHog (EU cloud) for product analytics plus session replays and heatmaps
  on the free tier only (billing limit $0, 20% replay sampling, content
  masked, chat/billing/ops/auth pages never recorded). Alerts by email to
  Ahmed. No public status page.
- 2026-09-25: Security: two-factor (TOTP) required for recruiters,
  university admins and staff, optional for students and faculty.
  Cloudflare Turnstile on signup, repeated failed sign-ins and public forms.
  Supabase's included daily backups only (no paid PITR). Free security
  testing route (ASVS L1 checklist, ZAP scan, per-PR security review), no
  paid pen test. Profiles visible only to signed-in users. New-device
  sign-in email alerts.
- 2026-09-25: Typography stays as in the Figma frames: Spectral (display, h1,
  h2), Barlow (h3 down and body), JetBrains Mono (code/data). Montserrat only
  in the SVG wordmark.
- 2026-09-25: Skill taxonomy is owned by Skilient Trust staff (edited in
  /ops; faculty/student suggestions via the feedback centre; quarterly
  review). Landing trust-gap cards use three verified stats: ResumeLab 2023
  (70% admit CV lies), Gallup Pakistan 2020 (~5,000 of ~25,000 IT grads hired
  by leading firms; P@SHA 10% employable), PBS LFS 2024-25 (23.9% of female
  degree holders unemployed). Recheck against primary reports before launch.
- 2026-09-25: Build order is vertical slice first (student journey end to end, then widen), with no calendar dates. Closed beta at NUTECH. Public launch opens signup to every HEC university at once. The PRD is handed to Claude Code as split Markdown files in a new repo, one phase per session.
- 2026-09-27 (phase 0): Dark-mode error text. The spec's dark error #E83030
  is only 4.34:1 on bg/surface and 3.94:1 on bg/elevated, below 4.5:1 for
  body text. Added `text/error` (light #C41010, dark #F04848, ≥ 4.6:1 on every
  dark surface) for error text; #E83030 stays for icons and borders.
  **Needs Ahmed's OK** (colour change to the Figma system).
- 2026-09-27 (phase 0): Contrast fixes found by axe-core on the gallery.
  Badges keep their text on text tokens and carry tone in the border and
  icon (dark primary-on-primary-subtle was 4.04:1, accent 4.1:1, light
  success on surface 4.32:1). Placeholders use text/secondary (dark
  text/muted on bg/subtle is 4.42:1). Skeletons use bg/subtle (dark bg/muted
  is invisible on bg/surface).
- 2026-09-27 (phase 0): Added `verified-subtle` token (teal 50 light, teal
  900 dark) because the Verified Stamp in 9.4 tints to it but 9.3 doesn't
  define it.
- 2026-09-27 (phase 0): The service-role client lives in its own module
  `lib/supabase/service.ts` (PRD 7 put it in `server.ts`) so ESLint can
  restrict it by import. Allowed: `lib/jobs/**`, `lib/billing/**`,
  `app/api/webhooks/**`, `app/api/jobs/**`. Only `service.ts` may read
  `SUPABASE_SERVICE_ROLE_KEY`.
- 2026-09-27 (phase 0): Phase 0 installs only the dependencies it uses. The
  rest of the PRD 7 list (resend, octokit, puppeteer/chromium, posthog,
  react-query, react-hook-form, noble-ed25519, qrcode, floating-ui) is added
  in the phase that first needs it, so versions get pinned when they're used.
  Also added: more Radix primitives (Select, Checkbox, Switch, Avatar, Slot),
  clsx + tailwind-merge, server-only.
- 2026-09-27 (phase 0): Security headers ship now from `next.config.ts`
  (HSTS, frame-ancestors 'none', referrer, permissions, nosniff). The full
  nonce-based CSP comes with phase 1's `proxy.ts` gates, when auth pages
  exist to test it against.
- 2026-09-27 (phase 0): Env additions: `NEXT_PUBLIC_SENTRY_DSN` (the browser
  SDK can't read `SENTRY_DSN`), `SENTRY_ORG` / `SENTRY_PROJECT` (source map
  upload), `ENABLE_UI_GALLERY` (serve the dev-only gallery from a production
  build in CI).
- 2026-09-27 (phase 0): `/api/health` uses the publishable key only:
  `health_check()` RPC, Storage `/storage/v1/status`, and a Realtime channel
  join over the WebSocket (5 s budget). Changed from `/realtime/v1/api/ping`
  after it failed on the hosted project: that route is only served by the
  local stack. If the project is ever set to private-channels-only, the
  probe needs an allowing policy.
- 2026-09-27 (phase 0): Visual regression starts as report-only. CI attaches
  gallery screenshots (both themes, desktop and phone) to the Playwright
  report. Pixel baselines get committed once CI's runner has produced them,
  because local and CI font rendering differ.
- 2026-09-27 (phase 0): gitleaks runs from its pinned Docker image
  (`zricethezav/gitleaks:v8.28.0`), not gitleaks-action, which needs a paid
  licence for organisation-owned repos.
- 2026-09-27: Supabase CLI runs only in CI (Ahmed's call). Every PR:
  local stack → db reset → pgTAP → stale types → `db advisors --fail-on
  warn`. Merge to `main`: link with `SUPABASE_ACCESS_TOKEN` /
  `SUPABASE_PROJECT_REF` / `SUPABASE_DB_PASSWORD` and `supabase db push`,
  after every gate passes; runs on main are never cancelled mid-push. For
  now this pushes to the single hosted project; the PRD's staging project
  and per-PR branches come later. Vercel builds `main` in parallel, so an app
  change that needs a new column should land after its migration.
- 2026-09-27: Supabase agent skills (`supabase`, `supabase-postgres-best-
  practices`) vendored in `.claude/skills/` via `npx skills add` (pinned in
  `skills-lock.json`). Rule: use the Postgres skill for every migration, RLS
  policy and query; the PRD and this log win where they differ.
- 2026-09-27: Phase 0 migration reviewed against the Postgres skill.
  `job_run_start` / `job_run_finish` changed from security definer to
  security invoker (only service_role calls them and it already bypasses
  RLS, so definer rights only added risk in the exposed schema). The
  migration hadn't been applied to any hosted database, so it was edited in
  place. New pgTAP guard: no security definer function in `public` may be
  executable by anon or authenticated. Kept despite the skill: uuid v4
  primary keys (`gen_random_uuid()`, PRD 6 convention; Postgres 17 has no
  built-in uuidv7) and Postgres enums (PRD 6).
- 2026-09-27: Design-gate skills vendored in `.claude/skills/` via `npx
  skills add` (pinned in `skills-lock.json`): `impeccable` (Gate A critique,
  Gate B audit/polish) and `design-taste-frontend` from taste-skill (Gate A
  pre-flight). Installed skill-only: impeccable's edit hooks are off (enable
  with `impeccable hooks on` if wanted); its launcher downloads a
  checksum-verified engine binary from GitHub releases on first use.
  taste-skill targets landing pages and marketing surfaces, so for app screens
  only its pre-flight checklist applies, as the screen spec requires.
- 2026-09-27: GitHub Actions pinned to full commit SHAs with the release as a
  comment (checkout v7.0.1, setup-node v7.0.0, upload-artifact v7.0.1,
  pnpm/action-setup v6.1.0), superseding Dependabot PRs #2–#5. Dependabot
  updates SHA pins and now groups all Actions bumps into one PR. Fixed:
  Lighthouse reports weren't uploaded (`.lighthouseci/` is hidden;
  `include-hidden-files: true`). The gitleaks Docker image is still pinned
  by tag, not digest.
- 2026-09-27: SessionStart hook (`.claude/hooks/session-start.sh`, cloud
  sessions only, synchronous): `pnpm install`, start Docker, point Playwright
  at the preinstalled Chromium. Local Supabase stays on demand (`pnpm
  db:start`) to keep startup around 5 s; CI remains the gate for pgTAP.
- 2026-09-27 (phase 1): HEC universities load through a generated data migration,
  not seed.sql, because `supabase db push` never runs seed.sql on the hosted project.
  `supabase/seed/hec_universities.csv` is the source; `node scripts/universities.mjs
  --write` turns it into a `*_sync_hec_universities.sql` migration that calls the
  idempotent `private.sync_hec_universities()` (upserts by name, keeps ops-added
  domains, never deletes universities). A unit test fails CI if the CSV changes without
  a new sync migration. Only name, city, province and domains load; the other columns
  are reference notes.
- 2026-09-27 (phase 1): **Launch blocker:** only NUTECH's domain (`nutech.edu.pk`,
  status `confirmed`) is verified. The other 282 rows' domains are seeded and live for
  signup but still need human verification before public launch (edit the CSV, then
  run the script). `preston.edu.pk` is shared by Preston Karachi and Preston Kohat
  (the signup picker handles it); 5 universities have no domain and can't sign up
  students yet; the notes flag military academies and two institutes with stopped
  admissions as "probably exclude".
- 2026-09-27 (phase 1): Domain matching is exact (`student.uet.edu.pk` must be listed
  itself; no subdomain wildcard), per 5.27 "rejects any email whose domain isn't in
  university_domains". Seeded domains are `kind = both` since the CSV doesn't say.
- 2026-09-27 (phase 1): Security-definer functions live in an unexposed `private`
  schema (Supabase guidance; keeps the phase 0 pgTAP guard and advisors green). Where
  users need one over the API, a `public` security-invoker wrapper calls it and the
  private function checks `auth.uid()` itself.
- 2026-09-27 (phase 1): Phase 1 opens student signup only. `validate_signup()` refuses
  faculty, recruiter and university-admin roles until their phases add their checks.
  Besides the before-user-created hook, `handle_new_user()` itself refuses a
  non-university domain (so an unconfigured hook can't let one through), and a trigger
  refuses an email change to a domain outside the student's university.
- 2026-09-27 (phase 1): `profiles_public_card` is a trigger-maintained table with no
  direct access; restricted viewers read it only through `get_profile_card(username)`
  (exact username), so it can't be listed or scraped. `is_friend_of()` and
  `is_blocked_with()` are stubs returning false until phase 3 creates friendships and
  blocks (friends-only profiles stay owner-only until then).
- 2026-09-27 (phase 1): `looking_for` follows 5.27 (multi-select: internships, jobs,
  teammates, competitions, learning) rather than 5.4's free text ≤ 120 chars.
  `recruiter_visible` defaults to off until the student chooses in onboarding step 5.
  Batch is stored as `graduation_year`. *Settled 2026-09-28 (below): new options.*
- 2026-09-27 (phase 1): Failed sign-in throttling (Turnstile after 5 failures for the
  account or the IP; after 10 the account, never the IP, is locked for 15 minutes and
  the owner emailed) lives in `signin_status()`/`signin_failed()` and guards the
  app's sign-in form. Direct calls to Supabase Auth's password endpoint bypass it and
  fall back to Supabase's own per-IP limits; the Pro-plan-only password verification
  hook would close that gap. Throttling rows are purged daily by pg_cron
  (`purge-security-data`, logged in `job_runs`), security events after a year.
- 2026-09-27 (phase 1): Staff roles count only on a two-factor (`aal2`) session;
  `super_admin` implies every role. Staff can now read `job_runs`. The first super
  admin has to be granted by a human in the SQL editor until the ops UI (phase 11).
- 2026-09-27 (phase 1): Supabase auth cookies stay readable by the browser (the
  `@supabase/ssr` default), not HttpOnly as PRD 10 lists: the browser client needs the
  session for `onAuthStateChange` (PRD 5.2's check-inbox screen and CurrentUserProvider)
  and for Realtime later. The app's own cookies (device id, pending verification,
  agreement intent) are HttpOnly, Secure and SameSite=Lax. *Approved 2026-09-28 (below).*
- 2026-09-27 (phase 1): Email links (confirm, reset, email change) use `token_hash` and
  land on `/auth/confirm`, so they work on any device, not only in the browser that
  started the flow (PKCE). `/auth/callback` handles Google only, honours a validated
  `next`, and re-checks the university domain on every sign-in. The confirmation email
  carries both the 6-digit code and the link.
- 2026-09-27 (phase 1): Turnstile is verified by the app (`lib/security/turnstile.ts`),
  not Supabase's built-in CAPTCHA, because Vercel has real keys on Production and test
  keys on Preview while Supabase takes one secret per project. Direct calls to the Auth
  API skip Turnstile and the app's breached-password check; the domain hook still
  applies, and Supabase's own leaked-password protection and per-IP limits (dashboard)
  cover that path.
- 2026-09-27 (phase 1): New-device alerts and security events are recorded on the app's
  sign-in paths (password, code, link, Google, reset). A device is a random HttpOnly
  cookie, stored hashed. The alert's "This wasn't me" link opens a confirm page (mail
  scanners prefetch links); the button deletes every session of the account and sends a
  reset email. Alert and lock emails go through Resend's API and need `EMAIL_FROM`.
- 2026-09-27 (phase 1): New env vars: `EMAIL_FROM` (verified sender for the app's
  security emails) and `IP_HASH_SECRET` (HMAC key for IP hashes and rate-limit keys).
  Without them locally the app skips the emails and falls back to plain hashes.
- 2026-09-27 (phase 1): Two-factor (TOTP) plumbing: enrol/remove in Settings → Security,
  a `/signin/mfa` step whenever an enrolled account's session is aal1, and aal2 required
  by `proxy.ts` for `/ops`, `/uni`, `/recruit`, `/org`. **Open question for Ahmed:**
  Supabase Auth has no recovery codes (PRD 10 wants them shown once at setup). Options:
  let people enrol a second authenticator as a backup (built in), or build our own codes
  with a staff-assisted reset in ops. Needed before recruiters and admins (phase 8/9).
- 2026-09-27 (phase 1): The full nonce-based CSP now ships from `proxy.ts` (every page
  renders dynamically, as nonces require). `CurrentUserProvider` is seeded in the
  signed-in `(app)` layout rather than the root layout, so public pages don't pay an
  Auth round trip. `/feed` is a teaching empty state until phase 3. The signup form
  offers the student role only (faculty with phase 7), and for a domain only one
  university uses, "Not your university?" explains that instead of opening a
  one-item picker.
- 2026-09-27 (phase 1): Profile images are re-encoded by the app, not a Supabase Edge
  Function (PRD 10's build note): a server action decodes with sharp (already in the
  tree through Next), detects the type from the bytes, refuses anything over 6,000 px,
  and writes a fresh WebP (512×512 avatar, 1500×500 cover) with no metadata to
  `avatars/` or `covers/{user_id}/{uuid}.webp`, then deletes the old file. Edge
  Functions' CPU limit can't decode large phone photos. The browser crops first
  (react-easy-crop), so uploads stay far under Vercel's 4.5 MB request cap; the action
  body limit is 9 MB to honour the PRD's 5/8 MB. Buckets are public-read with
  unguessable paths, so avatars need no signed URL per render.
- 2026-09-27 (phase 1): Onboarding steps 3, 4 and 6 are honest shells until their data
  exists: GitHub offers "Skip for now" (the App arrives in phase 2), Skills explains
  levels over an empty state, and Find your people lists classmates (same university,
  department and batch, RLS-visible) without a friend button (phase 3) and with no
  ventures yet (phase 2). Departments are a platform-wide list until universities set
  their own (phase 9); programme is free text.
- 2026-09-27 (phase 1): Profile overview lives at `/profile/[username]`; Ventures,
  Skills and Activity are nested segments with teaching empty states until their phases.
  Add friend, Message and Report arrive with phase 3. Opening someone else's profile
  counts toward PRD 10's 300 profiles a day.
- 2026-09-27 (phase 1): Known limitation: `signin_failed()` is callable over the API by
  signed-out visitors (the sign-in action runs as them), so a script that knows a
  student's email can keep that account locked in 15-minute windows without passing
  Turnstile. This is inherent to any lockout (ten wrong passwords in the form do the
  same, only slower); the owner is emailed once per lock. Closing it needs a caller the
  database can trust without the service-role key (e.g. a Vault-held HMAC shared with
  the app) or Supabase's password verification hook (Team plan). Revisit before launch.
- 2026-09-27 (phase 1 audit): Supabase Auth's per-IP limits can't see students' IPs.
  Sign-up, sign-in, code checks, resets and the proxy's token refresh run on the
  server, so Supabase counts Vercel's IPs, shared by every user. Passing the real IP
  (`Sb-Forwarded-For`) needs the secret key, which CLAUDE.md bars from actions acting
  for a user. PRD 5.2's "sign-in 30/h, sign-up 10/h per IP" can't simply move into the
  app either: a campus shares one or a few public IPs, so 10 sign-ups an hour would
  stall a signup drive in a single lab. Today these paths are held by Turnstile on
  every sign-up, per-email limits on codes, resends and resets, Turnstile after 5
  failures per account or IP, and 15-minute account locks after 10. Proposal: no hard
  per-IP cap; raise Supabase's sign-up/sign-in, token-verification and token-refresh
  limits (Auth → Rate Limits) well above the defaults, since they now meter our
  servers, and raise the email limit once Resend is the SMTP sender. **Needs Ahmed's
  OK.**
- 2026-09-27 (phase 1 audit): `/profile/edit` redirects to `/settings/profile` (screen
  spec route note). The `/projects` and `/startups` redirects to `/ventures` come with
  ventures in phase 2. Image actions now log `orphan_left` when deleting the old file
  fails, and an E2E test proves replace and remove leave no stray objects (5.4
  done-when).
- 2026-09-27 (phase 2): GitHub identity binding (PRD 5.5 P0) runs through a ticket. The
  callback checks `state` against the signed-in student, stores GitHub's one-time code
  in a ticket under the student's own `auth.uid()` (`start_github_link`), and calls the
  `github-link` Edge Function with only the ticket id. The function claims the ticket
  once, exchanges the code with GitHub, reads `GET /user`, and records the numeric
  GitHub id GitHub returned. The browser never names a GitHub account, and the Next app
  never holds the App's client secret or private key: those are Supabase Edge Function
  secrets. A GitHub account already linked to someone else goes to
  `github_link_clashes` (trust reviewers on two-factor); switching to a different
  GitHub account needs a disconnect first.
- 2026-09-27 (phase 2): The GitHub Edge Functions connect to Postgres directly
  (`SUPABASE_DB_URL`, postgres.js) instead of the Data API, so pgmq, Vault and the
  `private` schema stay unexposed. Neither uses the gateway's JWT check: `github-link`
  trusts only the ticket, and `github-worker` only a bearer secret that the migration
  generates into Vault (never in the repo). pg_cron wakes the worker each minute while
  the queue has work, which needs a Vault secret `project_url` set once by hand. Their
  shared code lives in `supabase/functions/_shared/github/` (not `lib/github/` as the
  PRD's build note says) because Edge Functions bundle only what's under
  `supabase/functions`. Vitest runs it from Node against the local database with a
  fake GitHub (`pnpm test:worker`, in CI after pgTAP).
- 2026-09-27 (phase 2): GitHub data model: installations are many-to-many with
  students, since a club's organisation installation can serve several of them.
  Repository metadata is shared, with a per-student row for kind and exclusion.
  Repository names, private ones included, are owner-only. The GitHub login is readable
  by anyone who can read the student's full profile, for the profile's GitHub link (shown
  from slice 4). User tokens (8 hours, refresh tokens 6 months) live in Vault; a refused
  refresh marks the link revoked (evidence stays, syncing stops until reconnect).
  Disconnect deletes the link, installations and repository rows; the worker revokes the
  grant at GitHub, then deletes the Vault secrets. Evidence rules for disconnect come
  with the evidence tables (slice 3).
- 2026-09-27 (phase 2): The webhook route stays at `/api/github/webhook` (setup checklist)
  and is added to the service-role allowlist, since a webhook acts for no user. It checks
  the signature on the raw body, trims each delivery to ids and flags (no commit
  messages, emails, file names or other people's logins), stores it once per delivery id
  (a replay is a no-op) and queues it. Deliveries are purged after 30 days (PRD 10: logs 30
  days). `pg_net` is installed in the `extensions` schema (advisor lint 0014).
- 2026-09-27 (phase 2): CI now also runs the Edge Functions (a boot check) and deploys
  them on merge to `main` (`supabase functions deploy --use-api`). The
  `SUPABASE_ACCESS_TOKEN` secret must be allowed to deploy Edge Functions. The Vercel app
  needs a new `GITHUB_APP_SLUG` for install links.
- 2026-09-27 (phase 2): Skill taxonomy v1 has 158 skills: 30 languages, 34 frameworks,
  47 libraries, 20 tools, 22 platforms and 5 practices. It's weighted to what Pakistani
  CS/SE/EE students build, so it includes CodeIgniter, Flutter, Arduino, Verilog/VHDL and
  MATLAB. It lives in `lib/github/taxonomy/skills.yaml` and loads through generated sync
  migrations (`pnpm skills:sync`, the same pattern as the HEC list). Ids are stable slugs;
  a skill dropped from the YAML is retired, not deleted. Ecosystem shorthands (npm, PyPI,
  Maven/JVM, NuGet, Composer, Go, gems, pub) are expanded at sync time into plain
  file / path / manifest / import detectors, stored in `skills.detectors`, so the worker
  runs data rather than code and ops can edit the taxonomy later (phase 11). Every skill
  carries at least one fixture (100% coverage; the PRD asks for ≥ 95%). The test suite
  fails if the YAML changes without a new sync migration.
- 2026-09-27 (phase 2): Detector rules as built: only added lines and added or changed
  files count. Commits touching more than 100 files, pure renames and pure reformatting
  (the same text in as out once whitespace is ignored) are skipped. Vendored, built, lock,
  source-map and `.gitattributes` generated/vendored files are ignored. Meaningful lines
  are non-blank added lines in files a language skill claims, capped at 400 per commit and
  shared in proportion across languages. The engine is
  `supabase/functions/_shared/github/detectors.ts`, not `lib/github/detectors/` as the
  PRD's build note says (same Edge Function bundling reason as the worker).
- 2026-09-28 (Ahmed): Sign-in rate limits. Supabase's per-IP auth limits only see our
  Vercel servers, so they are raised in the dashboard to stop blocking real users. The
  app enforces: per account, Turnstile after 3 wrong passwords in 15 minutes and a
  growing delay from the 10th (below); per network, a generous 100 sign-in, code,
  signup and reset requests per 10 minutes on the real client IP
  (`x-vercel-forwarded-for`, `rateLimit("auth_ip", …)`), and Turnstile after 5 failures
  from one network. There is no strict per-IP cap, because a campus shares one Wi-Fi
  address. *Changed from the phase 1 build:* Turnstile moves from 5 account failures to
  3; the per-IP limit is new; local runs (loopback) skip it.
- 2026-09-28 (Ahmed): No hard account lockout. From the 10th wrong password in 15
  minutes, each try waits 2, 4, 8, 16, 32, then at most 60 seconds (`signin_status()`
  returns `retry_after_seconds`), with Turnstile. The student gets a "someone is trying
  to sign in" email, at most once an hour (`sign_in_alert` security event). The emailed
  sign-in code (`/signin/code`, `signInWithOtp` with `shouldCreateUser: false`, same
  answer for unknown addresses, Turnstile, 5 codes an hour per address) and university
  Google are never throttled by password failures, so an attacker can't lock a real
  student out. *Changed from the phase 1 build:* the 15-minute lock
  (`private.auth_lockouts`) and its "locked" email are removed; old `account_locked`
  events stay readable. This also settles the phase 1 "known limitation" on
  `signin_failed()`: a script calling it can now only slow password sign-in by up to a
  minute and trigger one email an hour. The Supabase sign-in email template
  (`supabase/templates/magic_link.html`, subject "Your Skilient sign-in code: {{ .Token
  }}") must be pasted into the hosted project's Magic Link template.
- 2026-09-28 (Ahmed): "Looking for" is a multi-select (5.27 wins over 5.4) with five
  options: teammates, a project to join, an internship, a job, faculty mentorship. It is
  stored structured, as the `looking_for_option[]` enum array with a GIN index, ready for
  matching. *Changed from the phase 1 build:* enum values renamed (`internships` →
  `internship`, `jobs` → `job`, `competitions` → `project`, `learning` → `mentorship`);
  profiles that had picked the old "competitions" or "learning" lose those picks, since
  the new options mean something different. This replaces the 2026-09-27 entry awaiting
  Ahmed's OK.
- 2026-09-28 (Ahmed): Auth cookies stay browser-readable (not HttpOnly), as
  `@supabase/ssr` needs for the browser session and Realtime; this answers the
  2026-09-27 entry awaiting Ahmed's OK. The XSS defences are mandatory: the strict nonce
  CSP on every page (already in `proxy.ts`); never rendering raw user HTML (now a lint
  error: `react/no-danger`, and no `innerHTML`/`outerHTML`/`insertAdjacentHTML`);
  short-lived access tokens (1 hour) with refresh-token rotation and reuse detection
  (already in `config.toml`; check the hosted project's Auth settings match).
- 2026-09-28 (Ahmed): Two-factor recovery. Backup codes are our own: 10 single-use codes
  (xxxxx-xxxxx from an unambiguous alphabet) made in the database, stored as SHA-256
  hashes (`private.mfa_backup_codes`), shown once when two-factor is first turned on,
  and regenerable from Settings → Security (needs an aal2 session; the old codes stop
  working). Students may also add more authenticators (up to 5); any of them works at
  sign-in. Supabase can only reach aal2 through a real factor, so a used backup code
  signs the student in with two-factor switched off (authenticators and the other codes
  are removed) and sends them to set it up again. Each use is logged
  (`mfa_backup_code_used`) and emailed. Removing the last authenticator deletes the
  codes. This answers the phase 1 open question.
- 2026-09-28 (Ahmed): A staff "reset 2FA" action in `/ops` is the last resort. It needs
  an identity-check note, is recorded in `ops_audit_log`, and emails the student. It is
  built in phase 11 with the rest of `/ops` (added to the build plan).
- 2026-09-28 (phase 2): Commit import. Harvest lists each shared repository's
  default-branch commits for the student's login (newest 500) and keeps only those whose
  `author.id` is their GitHub id; the extract stage fetches each commit and checks it
  again, so a spoofed `user.email` never counts. Commits pushed after connecting arrive
  from the `push` webhook (default branch only) with the push time. Only SHAs, paths,
  line counts and blob hashes are stored.
- 2026-09-28 (phase 2): Recency (PRD 5.5 "never the author date"). Commits seen through a
  push webhook use the push time. Commits from before connecting have no trustworthy push
  time, so they use the commit (committer) time, never later than when we first saw them.
  The backdating flag therefore applies only to pushed commits.
- 2026-09-28 (phase 2): Levels are computed from all current evidence. "Never downgrades"
  holds against time (old evidence keeps counting), but removing evidence lowers a level:
  disconnecting, excluding or unsharing a repository, a history rewrite, or an upheld flag.
  L3/L4 (phase 4 sources) are never lowered by this computation. Days are counted in
  Pakistan time. L2 hits: frameworks and libraries need 3 import or manifest hits; tools,
  platforms and practices count any file, path, manifest or import hit.
- 2026-09-28 (phase 2): Anti-gaming as built: bulk import (a first commit over 2,000
  lines or 50 files) is excluded but still shows the skill as present (L1); a fork's or
  template's original files (matching blob hashes from the upstream tree) are dropped
  before detection; burst (over 50 commits or 5,000 lines in one day), backdating and
  cross-account duplicates are held as review flags; a complete listing without a
  previously counted commit marks it rewritten and drops its evidence. The duplicate check
  compares only files a commit adds with 20+ non-blank lines, in different repositories,
  so licences, empty files and a team's shared repository don't trip it. Trust reviewers
  resolve flags with `resolve_review_flag` (aal2, note required); the /ops queue comes in
  phase 11. The student sees only that something is under review.
- 2026-09-28 (phase 2): The `prs` stage (merged pull requests and reviews) moves to phase 4
  with L3, its only consumer; `pull_request` webhooks are recorded until then. A nightly
  sync (02:17 PKT) re-reads every linked student as the reconcile.
- 2026-09-28 (phase 2): Who sees what about a skill. Other students (wherever they can
  read the full profile) see a skill's name, level and "last used"; the counts behind it
  (active days, lines, hits, repositories) and the evidence are the owner's only.
  `user_skills` is now column-granted (`user_id, skill_id, level, last_used_at`) and the
  owner reads the counts through `my_skills()`. The skill drawer shows the owner their
  commits (repository, commit link, what was detected, "being reviewed" / "not counted")
  and how to reach the next level; everyone else sees the level ladder and that the
  evidence is private. The profile links the student's GitHub login.
- 2026-09-28 (phase 2): `/me/skills` (with the private L0 list) is a student-portal screen
  (screen spec, phase 6), so this phase shows skills on the profile's Overview (top 8) and
  Skills tab instead. L0 "skills I'm building" arrives with it.
- 2026-09-28 (phase 2): Slice 5 (ventures) ships in two PRs: 5a is the database, functions,
  RLS and tests; 5b is the screens and E2E. Every venture write goes through a
  security-definer function that checks `auth.uid()` and the caller's role itself (the
  tables grant reads only), and membership changes lock the venture row. A trigger on
  `venture_members` re-checks the 6-member cap and the post-completion lock, so a 7th
  member is refused even under parallel accepts or a direct insert.
- 2026-09-28 (phase 2): Parts of PRD 5.7/5.15/5.28 that need later phases are wired then:
  the venture group chat on accept (chat, phase 3), invite posts and the Shipped post
  (feed, phase 3), notifications to the owner and both sides of a transfer (phase 3),
  endorsement prompts and the complexity score on completion (phase 4), and "peer-verified
  contributions from 2+ members" before completion (contribution log, slice 6). Until
  then completing needs 2+ members and 1+ deliverable. Updates are text only until the
  phase 3 image pipeline for posts.
- 2026-09-28 (phase 2): Venture visibility as built: Public to every signed-in student,
  University-only to its university (others can't see or apply), Unlisted to members and
  invitees only; anyone with the link opens an Unlisted venture's public face through
  `venture_by_link()`, but joins only by invite, and an outsider applying is told it
  doesn't exist. Everything respects blocks (a stub until phase 3). Applications are
  accepted while a venture is recruiting or in progress; membership locks only on
  completion (PRD 5.15). The owner must transfer ownership before leaving; pending
  applications follow the new owner. Ownership is `ventures.owner_id`; member rows carry
  the team role (lead, developer, designer, researcher, other).
- 2026-09-28 (phase 2): `ventures.owner_id` restricts account deletion: the account
  deletion flow (later phase) must transfer or abandon a student's ventures first.
  Deleting a member's account still removes them, even from a completed venture.
- 2026-09-28 (phase 2): Venture screens (slice 5b). A venture's team cards (name,
  username, avatar, venture role) are visible wherever the venture is: they're
  part of what a student judges before applying (`venture_team()`). Requests show
  only the other side of your own applications and invites (`application_people()`),
  never a general profile lookup. The venture page has About, Team, Updates,
  Deliverables and (owner) Manage tabs. Contributions arrives with the contribution log
  (slice 6), Reviews with teachers (phase 7), group chat with chat (phase 3). Outsiders
  see how many deliverables a team has, not the links. Old `/projects*` and
  `/startups*` URLs permanently redirect to `/ventures` (startups to the Startups tab).
  Ventures and Requests sit in the minimal header until the phase 6 shell.
- 2026-09-28 (phase 2): Contribution log (slice 6, PRD 5.14). Insert-only: the tables grant
  reads only and every row comes from a SQL function. A correction is a new row pointing
  at the original, made only by its author within 24 h of the original and only against
  the original (not another correction); the timeline shows the newest one. A
  confirmation belongs to the version it confirmed, so a corrected entry needs a fresh
  confirmation to be peer-verified. GitHub entries are never confirmed (they are verified
  already) and never corrected. The log is readable wherever the venture is; confirmations
  and logging lock when the venture completes or is abandoned.
- 2026-09-28 (phase 2): GitHub-sourced contributions: one entry per *counted* commit (not
  pending, held or excluded) by a current member in the linked repository, made on or after
  the day the venture was created, so older history can't pad a new venture. They're added
  when the repo is linked, when a member joins, and when a commit becomes counted.
  Commit messages aren't stored (PRD 5.5), so the entry reads "Commit abc1234 to
  owner/repo (N meaningful lines)" and links to the commit.
- 2026-09-28 (phase 2): Completion needs peer-verified contributions from at least 2
  *current* members (PRD 5.15). Entries by people who left or were removed stay on the log,
  marked, but don't count. `last_activity_at` for reputation decay doesn't exist yet; decay
  (phase 5) will read the newest contribution instead of a separate column.
- 2026-09-28 (phase 2, owner review): Venture decisions confirmed as logged: outsiders see a
  deliverable count, not the links; a corrected contribution needs a fresh confirmation;
  completion counts current members only. With these changes:
  - Team cards follow each member's own profile visibility: everyone on the team is listed
    by name, but the profile link and photo show only where the viewer may see that
    member's profile. Blocks hide a member from the team list in both directions
    (`venture_team()`, via `private.can_view_profile()`; blocks are a stub until phase 3).
  - Members who leave or are removed keep their peer-verified contributions on their own
    record: the profile's Ventures tab lists those ventures as "Former member" with the
    count, and the CV (phase 5) will include them. They still don't count toward the
    2-member completion rule.
  - GitHub import also takes a member's counted commits from up to 6 months before the
    venture was created, marked "before Skilient". They count (peer-verified) only once
    another member confirms them. Commits made after creation are verified as before;
    older than 6 months, never imported. Replaces the "since the venture was created"
    rule above.
- 2026-09-28 (ops): Supabase runs on the **Free plan** by choice: the project may pause
  when idle and there are no daily backups. Accepted for now; revisit before the closed
  beta (Pro plan for backups and no pausing). Noted in the setup checklist.
- 2026-09-28 (ops): No staging environment until a production build exists. Checks the
  build plan runs "on staging" (the phase 3 end-to-end slice check) run on production with
  test accounts instead. Phase 0 closed: production `/api/health` is 200 with database,
  storage and realtime ok.
- 2026-09-28 (Ahmed, phase 3 plan): Phase 3 ships in nine slices, one PR each: friends and
  blocks; notifications; posts; comments, hides, mutes and link previews; micro-survey;
  feed algorithm; chat core; chat extras and Explore; reports and a minimal `/ops`.
- 2026-09-28 (Ahmed): Phase 3 moderation is dismiss, remove content and warn. Suspensions
  and bans move to phase 11 (CV revocation needs phase 5). Until then staff follow the
  emergency procedure in `docs/emergency-ban.md`: ban sign-in from the Supabase dashboard,
  then record it by hand in `ops_audit_log`.
- 2026-09-28 (Ahmed): In a venture group chat, a teammate you blocked (or who blocked you)
  still shows, labelled "Blocked member" with no profile link or photo, so the team can
  keep working. Everywhere else a block hides each person from the other.
- 2026-09-28 (Ahmed): Venture updates reach followers as unscored feed cards, placed after
  the ranked posts; they are never surveyed or scored.
- 2026-09-28 (Ahmed): Until phases 7 and 9 only staff post Announcements (platform news).
- 2026-09-28 (Ahmed): Notification defaults: instant email for friend requests,
  applications, invites and ownership transfers (and only those four); the daily digest for
  comments, mentions and messages; in-app only for the rest. Resend is on the free plan
  (about 100 emails a day, 3,000 a month), so the digest goes only to people with unread
  activity who haven't been active in the last 24 hours, never empty, and a warning is
  logged once daily sends pass 80.
- 2026-09-28 (Ahmed): "Same program" in feed seeding and relevance means same department
  and graduation year until programmes are structured.
- 2026-09-28 (Ahmed): Post, venture-update and chat images go through the phase 1 sharp
  re-encode in a server action (not a direct browser upload), so EXIF and GPS are always
  stripped. The browser downscales first (longest side about 2,000 px) to stay under
  Vercel's ~4.5 MB request limit and refuses a file that is still too big, with a clear
  message.
- 2026-09-28 (phase 3, slice 1): Friends and blocks as built. The friend functions take a
  username (what every screen has) and work from `auth.uid()`. Asking someone who already
  asked you accepts their request instead of refusing it. A person who blocked you is "not
  found" everywhere, including when you send them a request, so a block is never revealed;
  the blocker also loses the blocked profile and undoes it from Friends → Blocked. Blocking
  ends the pair's friendship and requests only; shared venture membership, applications
  and invites stay (the venture functions already refuse blocked pairs). The phase 1 stubs
  `is_friend_of()` / `is_blocked_with()` are now security definer, so every existing
  policy and card function honours friendships and blocks in both directions.
- 2026-09-28 (phase 3, slice 1): `ops_audit_log` is created now (append-only by trigger,
  staff read on aal2) rather than with `/ops` in slice 9, so the emergency-ban procedure
  has somewhere to record staff actions from today.
- 2026-09-28 (phase 3, slice 1): Profile visibility follows PRD 8's table literally: a
  friend at another university reads a `friends` profile but only the card of a
  `university` profile. *Changed 2026-09-28 (below): friends see university profiles too.*
- 2026-09-28 (Ahmed): Profile visibility is one ladder: friends ⊂ university ⊂ global. A
  friend sees whatever a classmate could, so friends read `friends` and `university`
  profiles wherever they study. There is one full profile, never a separate friends view.
  (Answers the slice 1 question above.)
- 2026-09-28 (Ahmed): Claude merges each phase 3 slice PR itself once CI is green, and
  keeps open questions in `docs/phase-3-questions.md` for Ahmed to answer at the end.
- 2026-09-29 (phase 3, slice 2): Notifications as built. Types live in a lookup table
  (`notification_types`, grouped into `notification_categories`) so later slices add
  types with an insert. Email preferences are per category (friend requests,
  applications, invites, ownership transfers, your teams; later comments, mentions,
  messages), not per type; in-app notifications are always on. Confirmations that need no
  action (request accepted, invite answered, application withdrawn) are never emailed.
  A cancelled friend request or revoked invite deletes its unread notification.
  Notifications from someone blocked (either way) are hidden and new ones aren't created.
- 2026-09-29 (phase 3, slice 2): Emails go through the pgmq queue `notification_emails`
  and the `notify-worker` Edge Function (pg_cron wakes it each minute, like the GitHub
  worker), sending via Resend's HTTP API with an `Idempotency-Key`. An instant email is
  skipped if the notification was read first, and dropped (in-app only) if it couldn't be
  sent within 12 hours. The digest is queued daily at 18:07 PKT for people with unread
  digest items who weren't active in the last 24 hours ("active" = any signed-in page,
  recorded at most once an hour in `private.user_activity`); it lists up to 20 items and
  is never sent empty or twice in a day. Past 80 sends in a UTC day the worker logs
  `notify.daily_threshold` (warn); on Resend's `daily_quota_exceeded` it parks the whole
  queue until 00:05 UTC. Read notifications are purged after 90 days, unread after a year.
- 2026-09-29 (phase 3, slice 3): Posts as built. General, Venture invite, Event (RSVP
  Going / Interested), Poll (2 to 4 options, 1 to 7 days, one vote, results after voting,
  on close, or to the author), Announcement (staff only for now, sent as platform news to
  every feed, pinnable up to 7 days, one pinned at a time) and Shipped (created when a
  venture completes, authored by the owner, starting at Full; none for Unlisted ventures).
  Images (up to 4) go on General, Invite and Event posts. Invites: owner only, recruiting
  or in-progress ventures, never Unlisted; a University-only venture posts to the
  University Feed only. The feed is newest-first until slice 6 ranks it. Edits change the
  body only, within 15 minutes; the author deletes a post with its images, votes and RSVPs.
- 2026-09-29 (phase 3, slice 3): Post and update images live in a public-read `post-media`
  bucket with unguessable paths (like avatars), written only as the server's WebP
  re-encode into the author's folder; the post function checks each path is the caller's
  own uploaded object. The browser shrinks images to about 2,000 px first and refuses a
  set over 4 MB; the server fits them within 2,000 px again. Deleting a teammate's venture
  update as owner leaves that teammate's image files (storage lets people delete only
  their own), unreferenced.
- 2026-09-29 (phase 3, slice 4): Comments, hides, mutes and link previews as built.
  Comments: 1 to 1,000 characters, one level of replies (enforced by a trigger too), 10 s
  cooldown, oldest first with the post author's one pinned comment on top; deleting keeps
  a "Comment deleted" placeholder so replies keep their context; the post author may
  delete any comment on their post; no reactions. The post author, the person replied to
  and up to 5 @mentioned people who can see the post are notified (new categories
  Comments and Mentions, digest by default, never instant). "Not for me" hides a post and
  Mute takes someone's posts out of your feeds (not off their profile), each with Undo on
  the card; muted people are listed under Friends → Blocked with Unmute.
- 2026-09-29 (phase 3, slice 4): Link previews come from the first http(s) link in a post:
  the `link_previews` queue and `link-preview` Edge Function fetch it with DNS resolved
  over HTTPS (Cloudflare) and refuse private, loopback, link-local, CGNAT, multicast and
  reserved addresses (IPv4 and IPv6, including mapped forms) at every hop, ports 80/443
  only, at most 3 redirects, 3 s for the whole fetch, HTML only, first 256 KB. Results
  (and failures) are cached 7 days. The card shows the site, title and description but no
  preview image: the CSP allows images only from Skilient and Supabase, and loading a
  third-party image would tell the linked site who is reading. Known limit: the address
  is checked before the fetch, not pinned for it (a DNS-rebinding host could answer
  differently in between); the fetch sends no cookies or credentials and reads HTML only.
- 2026-09-29 (phase 3, slice 5): Micro-survey as built. `platform_config` (versioned,
  append-only, staff-readable) holds `survey.*` now and `feed.*` from slice 6; the /ops
  editor is phase 11. Twelve dimensions and 25 wordings are seeded. A reader's question is
  assigned the first time `post_cards` includes the post and never changes; the dimension
  furthest below its target share is measured by readers *assigned* so far (not answers),
  so the shares balance even before people answer. Answers need a qualified view (the
  client batches views every 10 s and sends a post's view first when answering) and at
  least 0.8 s since the strip came on screen; one answer per reader per post, changeable
  for 10 minutes. Weights multiply (friend or venture teammate of the author 0.5, account
  under 3 days 0.5, 20+ identical answers 0.3) and are fixed when the answer is given.
  The public line counts raw people from 3 ticks ("12 people find this informative · 8
  find this interesting"); the author sees the public line and an Insights button, which
  is refused (`private.has_entitlement()` returns false until phase 10's registry).
  Appropriate crosses from non-friends are counted in `post_stats.appropriate_flags` for
  the /ops soft signal (slice 9).
- 2026-09-29 (phase 3, slice 6): Ranked feed as built. `feed-stage` runs every 5 minutes
  (`private.compute_stage`): Seed → Full on 5+ answers at 40%+ positive or 3+ non-friend
  commenters; Seed → Limited after 2 hours or 30 views; Global boost for Global posts at
  10+ answers and 50%+ positive or 5+ commenters from 2+ universities; Demoted at 10+
  Credible answers with 30%+ negative, or 30%+ hides once a post has 10+ views; Held at 3
  reports (at once, by trigger). Full is sticky. `private.feed_score` is the PRD formula
  (Q, E, R, D, gravity 1.5) plus placement (Limited outside the seed audience × 0.4, Global
  boost × 1.5, Demoted × 0.3, Shipped × 1.5 for 24 hours); relevance "same program" means
  same department, graduation year and university, "same batch" same graduation year,
  and skills overlap adds 0.1 per shared L1+ skill up to 1.3. Seed posts reach only their
  seed audience plus 1 exploration slot in every 5. `feed_page` stores each ordered list
  in `feed_sessions` keyed by its own session id (each tab keeps its own; up to 10 per
  reader); a session older than 10 minutes is re-ranked without the posts already
  served. The pinned announcement sits above and venture updates for followers below the
  ranked list. Every weight is in `platform_config` (`feed.*`).
- 2026-09-29 (phase 3, slice 6): Dates on cards (post times, event times, poll closing,
  comment and notification times) are formatted on the server and passed as text: Node's
  and browsers' ICU format en-GB dates differently, which broke hydration. Three older
  client components (skill list, GitHub sync status, two-factor panel) still format
  dates in the browser; they move to server-formatted labels when next touched.
- 2026-09-29 (phase 3): E2E axe checks wait for the streamed `<title>` first (Next 16
  streams metadata, so `<title>` can land after the body).
- 2026-09-29 (phase 3, slice 7): Chat core. A DM opens between friends or the two sides
  of an accepted application (PRD 5.9 "people you work with"), never across a block; a
  block closes the DM (hidden from the list, no new messages, history unreadable) and
  unblocking reopens it. Threads and memberships have no insert policies; only SQL
  functions create them. Each venture gets one group chat whose membership follows
  `venture_members` by trigger (existing ventures backfilled). Messages: up to 10,000
  characters and/or one image, 30 a minute; the sender can edit (marked "edited") and
  delete (the text is blanked and the row keeps its place, the image file is removed).
  Chat images are the server's WebP re-encode in the private `chat-media` bucket, read
  through 1-hour signed URLs. Messages arrive over Realtime `postgres_changes` (RLS
  applies to the stream). One unread message notification per thread (digest category
  `messages`); opening the thread marks it and the thread read. Typing, read receipts,
  replies, reactions, pins and search come with slice 8.
- 2026-09-29 (phase 3, slice 7): Muting a thread (8 hours, a week, or until unmuted)
  stops its notifications and leaves it out of the header's unread count; the thread
  list still shows its unread number so nothing is lost.
- 2026-09-29 (phase 3, slice 8): Chat extras. Replies quote a message in the same
  thread (not a deleted one). Reactions are the fixed six (👍 ❤️ 😂 🎉 😮 🙏), several
  per person, one of each, members only; blocked people's reactions are left out of
  counts. Pins: venture team chats only, by the venture owner, up to 3 (serialised per
  thread). DM read receipts are a per-person setting (`profiles.chat_read_receipts`, on
  by default, `/settings/chat`); `dm_receipt()` returns the other person's read mark only
  when both have them on, and a person with them off sends no "read" ping at all.
  Typing and "changed" pings (reactions, pins, read) go over a private Realtime
  broadcast channel `thread:{id}` whose `realtime.messages` policies admit members only;
  a ping carries no data, the receiver re-reads through SQL, so blocks and settings
  still apply. Chat search: a `tsvector` on messages with prefix matching of whole
  words (single letters dropped), across your threads or within one, newest first, 30
  results; the thread opens at a hit (`#m-{id}`) when it's among the loaded messages.
  Links in messages reuse the posts' preview queue; a preview appears once fetched
  (on the next load), not live.
- 2026-09-29 (phase 3, slice 8): Explore follows PRD 5.10 over the phase 1 note that the
  public card "can't be listed": people search lists card fields (name, username,
  department, batch, university) to any signed-in student, with photo and skills only
  where the profile is visible and the skill filter matching only visible skills.
  Never self or anyone blocked either way; at least 2 characters (no browsing the
  directory), 20 a page up to 200 deep, 60 searches a minute (shared with venture
  search). Venture search follows `browse_ventures` visibility (never Unlisted, never a
  blocked owner, University-only within the university) and returns the same row.
  Ranking is text match only (exact username first, then name similarity); nothing
  paid affects order. Listed in phase-3-questions.md (item 8).
- 2026-09-29 (phase 3, slice 9): Reports and minimal /ops. Reports cover posts, comments,
  chat messages, profiles (including the restricted card, which now carries the user id)
  and ventures; one per reporter and target, 60 s apart (`rate_limit`), never on your
  own content, only on things you can see. Reports on one target form one case
  (`report_cases`) holding a snapshot taken at report time; a resolved case reopens,
  unclaimed, when a new report arrives. A message report may attach up to 10 earlier
  messages from the same chat; they are copied into `report_messages` so later edits
  don't erase them, and staff read chat content only there. Each distinct post
  reporter raises `post_stats.reports` (3 hold the post, slice 6); 3 Appropriate
  crosses from non-friends open a soft-signal case with no reporter.
- 2026-09-29 (phase 3, slice 9): Moderators (`is_staff('moderator')`, so two-factor) see
  the queue oldest first, must claim a case before acting (another moderator can't take
  it), and choose dismiss, remove or warn with a reason; every claim, release and
  decision writes `ops_audit_log` in the same transaction. Dismiss resets a held post's
  report count and restores its computed stage. Remove hides posts from everyone (the
  author too) via `can_view_post`, and blanks comments and chat messages; a removed
  message's image file stays in the private bucket (only its sender can delete files)
  and is unreachable from the app. Profiles and ventures can only be warned here.
  Warnings are rows in `sanctions` (kind warn); suspend and ban wait for phase 11. The
  owner gets an in-app notification (category "Account and safety", in-app by default
  per the 2026-09-28 email rules) linking to `/moderation/[id]`, which shows the content
  excerpt and the moderator's reason, never who reported or decided. Appeals: phase 11.
- 2026-09-30 (phase 3 answers): Email budget. Supabase Auth's emails (verification codes,
  magic links) go through the same Resend account (custom SMTP), so the free plan's ~100
  a day is shared by auth, security and notification emails. The notify-worker now stops
  notification emails at 60 in a UTC day (`DAILY_CAP`) and parks the rest until the next
  day; instant ones older than 12 hours by then fall back to in-app only. Auth and
  security emails never pass through that queue, so they are never counted or held.
  Replaces the 80-a-day warning (2026-09-28). Upgrade Resend to a paid plan before the
  closed beta (setup checklist).
- 2026-09-30 (phase 3 answers): Digest stays at 18:07 PKT; staff announcements and
  Shipped posts stay as built in slice 3; link previews stay without images.
- 2026-09-30 (phase 3 answers): Post images stay in the public bucket, and files are now
  always deleted when no longer used: triggers queue the path (pgmq `storage_cleanup`)
  when a post's images go (post deleted, or removed by moderation, which also drops its
  image rows), when a chat image's message is deleted or removed, and when a profile photo
  is replaced or cleared. The `storage-cleanup` Edge Function (woken each minute by
  pg_cron, service role, Storage API) deletes them in batches per bucket; a failure is
  retried a minute later, up to 5 times.
- 2026-09-30 (phase 3 answers): Explore people search. Names and usernames are found at
  every university (card fields only; the 2-character minimum, 20-a-page, 200-deep and
  60-a-minute guards stay). Department and batch, whether as filters or as words in the
  query, only reach the searcher's own university plus profiles set to Global. Explore
  gains a batch filter.
- 2026-09-30 (phase 3 answers): Chat reactions are one per person per message: choosing a
  different emoji replaces yours, the same one takes it back (primary key
  `(message_id, user_id)`; duplicates from before were collapsed to the latest).
- 2026-09-30 (phase 3 answers): Moderation notices ("Account and safety": removals,
  clears, unlisting, warnings) are instant email by default.
- 2026-09-30 (phase 3 answers): Moderators may also clear a profile's bio and photo
  (`clear_profile`; the photo file is deleted) and unlist a venture (`unlist`), each with a
  reason, the before/after in `ops_audit_log`, and an instant-email notice to the owner
  saying which action was taken. Suspend and ban stay in phase 11 (emergency procedure
  until then).
- 2026-09-30 (phase 3): Production end-to-end check done by Ahmed (signup → GitHub →
  venture → post → survey → chat on production with real accounts); Phase 3 complete.
  Phase 4 starts in a new session.
- 2026-09-30 (tests): `01_job_runs` uses its own job name (`pgtap-probe`) instead of
  `feed-stage`, which the real every-5-minutes cron job also writes; the old name made
  the test fail whenever that job had run on the database first.
- 2026-09-30 (Ahmed, phase 4 plan): Phase 4 ships in six slices, one PR each: endorsements;
  L3 and L4 levels; credentials with the /ops trust queue; code checks; the ranking engine;
  leaderboard, /me/score and tier badges. Claude merges each slice once CI is green and keeps
  open points in `docs/phase-4-questions.md`.
- 2026-09-30 (Ahmed, phase 4 answers): Endorsements. "5 skills per teammate per venture" is
  per (endorser → endorsee, venture). Only current members of a shared in-progress or completed
  venture endorse each other; blocked pairs are refused. Endorsers can't withdraw; the endorsee
  hides and unhides. Endorser weight by the endorser's tier from the previous nightly run: Raw
  0.5, Spark 0.7, Flare 0.9, Shine 1.1, Radiant 1.3, Luminary 1.5, not ranked 0.5 (teachers
  1.5 from phase 7). Mutual: if B has endorsed A anywhere, both directions count × 0.5.
- 2026-09-30 (Ahmed): L4 from endorsements needs evidence-tied endorsements of the skill from
  at least 2 different teammates, who may come from any of the student's ventures (so a
  2-person team can still reach L4 through a second venture). The evidence is one of the
  endorsee's contribution entries in that venture that is tagged with, or detected as, the
  skill. A teacher's evidence-tied endorsement counts alone from phase 7.
- 2026-09-30 (Ahmed): Ring detection. Reciprocity alone is not a ring (every honest team
  endorses each other after completion; the mutual × 0.5 covers it). A group where every pair
  endorsed each other within 180 days is a ring only when none of the ventures they endorsed
  through has outside evidence (completed with a deliverable, or counted GitHub commits from the
  endorsee). Ring endorsements count 0 and raise an `anti_gaming_flags` row; a trust reviewer
  clears it (weight restored) or upholds it (stays 0). Thresholds live in `platform_config`.
- 2026-09-30 (Ahmed): L3 and L4 sources. Manual contribution entries get up to 3 optional skill
  tags from the venture's tags; a teammate's confirmation makes those skills L3. A confirmed
  "before Skilient" commit entry gives L3 for the skills detected in that commit. Commits made
  after the venture started (auto-verified, never confirmed) don't give L3. L3 and L4 don't need
  a lower level first, except the code check, which needs L2 code. Merged PRs count for L3 (and
  Work) only when merged or approved by a different, non-bot GitHub account at least 90 days
  old at merge time, in a repository whose owner isn't the student (organisation repositories
  count); PRs are found through GitHub search (public) plus the student's installation
  (private).
- 2026-09-30 (Ahmed): Code checks. Until teachers (phase 7) every check goes straight to /ops;
  graders are trust reviewers (and super admins) on two-factor, never a friend or venture
  teammate of the student. Moderators keep reports only (PRD 5.26 over the "moderator or
  trust_reviewer" wording in the phase brief). Claude drafts about 8 fixed, generic change
  requests per skill category for Ahmed to review; skill-specific ones come with teachers and the
  ops editor. The 30-day clock starts when the code is first shown; a timeout counts as an
  attempt and submits what was saved; ungraded checks stay in the queue marked overdue after
  72 h; answers ≤ 2,000 characters. Rubric: 4 parts pass/fail with a comment, pass = 3 of 4.
  The student requests a check from the skill drawer and answers at `/me/code-checks/[id]`.
- 2026-09-30 (Ahmed): Credentials. PDF limit is **5 MB** (not the PRD's 10 MB): Supabase stays
  on the Free plan, whose storage is 1 GB in total. Images are shrunk in the browser and
  re-encoded on the server (EXIF/GPS stripped); PDFs go from the browser straight to the private
  bucket as-is. Recognised issuers seed: HEC, NAVTTC, PSEB, PIAIC, National Freelance Training
  Programme (NFTP), DigiSkills, Google, Microsoft, AWS, Cisco, Oracle, Meta, IBM, CompTIA,
  Linux Foundation, Red Hat, Huawei; the reviewer picks the issuer when approving. Approved
  credentials show on the profile (title, issuer, dates) wherever the full profile is visible;
  files are owner and reviewer only. Review target 72 h (age timer, no automatic action). A
  student may delete any credential.
- 2026-09-30 (Ahmed): Supabase stays on the **Free plan** by choice; nothing is planned around
  a Pro upgrade (this corrects the phase 4 plan's note). Credential storage has to fit in 1 GB,
  so storage use is reported (bytes per bucket against the 1 GB quota) where staff see it
  coming.
- 2026-09-30 (Ahmed): Formula v1 details. Creator 1.3× goes to the owner at completion. Verified
  share: GitHub entries count once per active day (PKT), peer-verified manual entries 1 each,
  unconfirmed manual entries 0.25; the median is over current members at completion; a median
  of 0 gives a share of 1 to anyone with an entry. Complexity = 0.8 + 0.5 × the average of
  (team size − 2)/4, (weeks − 1)/15 clamped, min(skill tags, 8)/8 and min(deliverables − 1, 3)/3,
  stored at completion (existing completed ventures backfilled). Post quality index = the feed's
  Q × 100 for surveyable posts with ≥ 5 answers, ≥ 3 of them from non-friends; Content quality
  = min(175, average index × log2(1 + posts)). Consistency counts the last 12 ISO weeks (PKT);
  content quality and citizenship are all-time; decay applies to the Momentum total.
  Citizenship: +4 per join request answered within 72 h (up to 40) and +2 per teammate entry
  confirmed (up to 40).
- 2026-09-30 (Ahmed): Decay is linear: 2 points of every 100 of Momentum per full inactive week
  after day 14, never below 40% of the peak. A post, a contribution logged or confirmed, a
  verified PR or an answered join request resets the clock. Exam days don't count toward the
  inactive weeks. Decay is computed from the data in the nightly run (reproducible), not
  applied by a separate stateful job. Until university admins (phase 9), `accounts` staff enter
  exam periods at `/ops/exam-periods` (≤ 45 days each, with a reason, audited). None are seeded
  or imported; NUTECH's are entered by hand once the page ships.
- 2026-09-30 (Ahmed): Tiers. A student drops a tier only after 14 straight days failing it
  (points or any other requirement, percentile included), down to the highest tier still met;
  rising is immediate; no points band; exam periods don't pause this clock. "Active in ≥ 2
  ventures" = a peer-verified entry in each of 2 in-progress or completed ventures; "3
  endorsements" = 3 that count (not hidden, weight above 0); "ranked" = at least one
  peer-verified contribution. Luminary is out of reach until phase 7 or 8.
- 2026-09-30 (Ahmed): Penalties. Remove and Warn in /ops gain a severity (low 50, medium 150,
  high 300 points); a penalty lasts 12 months.
- 2026-09-30 (Ahmed): Rapid gain. Gains from venture completions that pass every completion
  rule and have no open ring flag are exempt. Still flagged: more than 2 completions in 7 days,
  and any gain over 150 in 24 hours that doesn't come from a completion. The first computation
  and formula changes are exempt. While a flag is open the published score and tier stay at the
  day before; clear lets the gain count from the next nightly run; uphold records a negative
  adjustment equal to the held gain.
- 2026-09-30 (Ahmed): Nightly ranking is one SQL procedure run by pg_cron at 03:07 PKT in
  committed batches of 500: rings → components → rapid-gain holds → percentiles and tiers →
  Sunday snapshot. It replaces the PRD's Edge Function and separate 03:00/04:00/05:00 jobs,
  because a gain has to be held before it counts.
- 2026-09-30 (Ahmed): Leaderboard. University scope (default) with department and batch filters,
  and Global with no filters (the Explore rule: department and batch reach only your own
  university). Rows show name, username and university, the photo only where the profile is
  visible, rank, tier and weekly rank change; points are never shown to others; blocked people
  are hidden; ties share a rank (1, 2, 2, 4). Everyone is on the boards by default, with an
  opt-out in Settings → Privacy. Tier badges on the profile, post cards, Explore rows, team cards
  and the leaderboard, not in chat. Phase 4 notifications form a "Trust and ranking" category,
  in-app only by default. The /ops evidence queue gains a GitHub flags tab for the phase 2
  `resolve_review_flag`.
- 2026-09-30 (phase 4, slice 1): Endorsements as built. `endorse(endorsee, venture, items,
  note)` takes up to 5 skills in one call, each with an optional evidence entry (one of the
  endorsee's original entries in that venture), and one note for the call; each endorser's
  calls are serialised (advisory lock) so the limits hold under parallel requests. The limits
  live in `platform_config` (`endorsements.limits`). The endorsee gets one "Trust and ranking"
  notification per call naming the skills; completing a venture sends every member, the owner
  included, an "Endorse your teammates" notification that opens the Team tab's sheet
  (`?endorse=1`). The endorser reads what they gave from the table but never the hidden flag;
  everyone else reads through `endorsements_for()`: whoever may see the full profile sees the
  shown endorsements, with the endorser's name always (they are a teammate), their profile
  link and photo only where that endorser's own profile is visible, and the venture's title
  only where the venture is. Peer-verified (2+ different teammates, hidden ones not counted) is
  kept on `user_skills.peer_verified` by triggers and shows as a check on the skill chip and a
  line in the drawer. Endorsements show on the profile's Overview, grouped by skill; the owner
  hides or shows each one there. Ring weights and the L4 rule come with slices 5 and 2.
- 2026-09-30 (phase 4, slice 2): L3 and L4 as built. Levels are now computed from all
  current evidence, L3/L4 included: `recompute_user_skills` merges L1–L2 from commits with
  L3 proofs (`l3_skills`: counted pull requests; manual entries tagged with the skill whose
  current version a teammate confirmed; confirmed "before Skilient" commit entries, for the
  skills found in that commit) and L4 proofs (`l4_skills`: evidence-tied endorsements from 2+
  different teammates across any ventures, the evidence entry showing that skill). A skill
  with only L3/L4 proofs gets a level without any GitHub evidence. A correction needs a fresh
  confirmation; hiding an endorsement can lower L4 to L3. This replaces the phase 2 rule that
  L3/L4 are "never lowered": nothing set by hand survives a recompute.
- 2026-09-30 (phase 4, slice 2): Contribution entries take up to 3 of the venture's skill
  tags (`contributions.skill_ids`; corrections carry their own). Endorsement evidence must
  now show the skill it vouches for (tagged with it, or a GitHub entry whose commit shows it);
  the endorse sheet offers only matching entries per skill.
- 2026-09-30 (phase 4, slice 2): The GitHub `prs` stage runs after each discovery (outside the
  sync's progress count): one search of the student's newest 100 merged pull requests
  (`type:pr is:merged author:<login>`, user token), then one `pr` message per pull request not
  recorded before. A pull request counts when its base repository's owner isn't the student
  and the merger, or else an approving reviewer, is a person (not a bot) other than the author
  whose GitHub account was at least 90 days old at merge time; its files (only for counted ones)
  go through the commit detectors. `github_pull_requests` / `github_pr_skills` keep ids, paths
  and flags only, owner-only, and survive a disconnect. Merged `pull_request` and approving
  `pull_request_review` webhooks queue that pull request again. Search's own small rate limit
  (30 a minute) no longer counts against a token's core budget. Private pull requests the
  student's token can't read are skipped.
- 2026-09-30 (phase 4, slice 3): Credentials as built. A PDF (up to 5 MB) goes from the browser
  straight into the student's own folder of the private `credentials` bucket (storage policy:
  own folder, a fresh uuid name, a cap on files); the server action then downloads it, checks
  it starts with `%PDF-`, and only then attaches it; anything else is deleted. An image is
  shrunk in the browser (2,000 px) and re-encoded to WebP on the server with sharp (EXIF and
  GPS stripped) before it is stored. `submit_credential` takes the type and size from storage,
  not the browser, and refuses a future issue date, an expiry before the issue date, a file
  already attached, more than 5 waiting or 20 kept (`credentials.limits`), and more than 10
  submissions a day. Profiles show approved, unexpired credentials (title, issuer, dates,
  "Recognised issuer", the student's optional verification link) wherever the full profile is
  visible; files are readable only by their owner and trust reviewers on two-factor (60-second
  signed URLs). `/me/credentials` is reached from Settings until the phase 6 "Me" area.
- 2026-09-30 (phase 4, slice 3): /ops is open to every staff role on two-factor; each area
  checks its own role (moderators: Reports; trust reviewers: Evidence). `/ops/evidence` has
  Credentials (oldest first, with a suggested recognised issuer), Reviewed credentials (30
  days) and GitHub flags. Credentials and GitHub review flags are claimed before they're
  decided (`claim_credential`, `claim_review_flag`; a reviewer can't take their own), and every
  claim, release and decision writes `ops_audit_log` with its reason; `resolve_review_flag`
  now requires the claim and writes the audit row too. The student is notified of each
  decision (Trust and ranking, in-app) and reads the reason on `/me/credentials`; the
  reviewer's name is never shown to them. A daily job (00:13 PKT) expires approved
  credentials past their date, deletes rejected files after 30 days and uploads never attached
  after a day, through the storage-cleanup queue (which now accepts the credentials bucket and
  its PDFs). Staff see storage use against the Free plan's 1 GB on every /ops page, marked
  "Nearly full" from 80% (`storage_usage()`, `storage.quota_bytes`).
- 2026-09-30 (tests): Two E2E races seen under `--workers=2` fixed in the tests: the chat test now
  waits for the optimistic "sending" mark to clear before the other person opens the thread,
  and the credentials test waits for the delete dialog to close (an open dialog hides the page
  from the accessibility tree, so "gone" checks passed early).
- 2026-09-30 (phase 4, slice 4): Code checks as built. A student asks for one from the skill
  drawer; they need GitHub linked and the skill at L2 from their own commits (the L2 counts on
  `user_skills`, whatever the shown level), no open check, no pass yet, and no attempt on that
  skill in the last 30 days (5 requests a day). The GitHub worker's `code_check` stage picks a
  run of 20–40 consecutive lines the student added in one of their counted commits for the
  skill (the commit's patch, numbered as in the new file) and records only the repository,
  commit, path and line range. The `code-check` Edge Function shows those lines, read from
  GitHub's contents API at that commit each time and never stored, only to the student during
  the attempt or to the trust reviewer who claimed it on two-factor; it checks the caller's
  token with Supabase Auth (`/auth/v1/user`) and takes aal from its claims. The Next server
  calls it with the user's session (no browser CORS). The 10 minutes and the 30-day clock start
  when the code is first shown, not when Start is pressed, so a GitHub or network failure never
  costs an attempt: code GitHub no longer shows before it was seen makes the check unavailable
  (not an attempt). The change request stays hidden until the code is shown. Answers autosave
  and are handed in at zero; the server takes nothing after 30 s of grace. A 5-minute job hands
  in timed-out checks (failing those with no answers), expires checks not started within 7 days
  and gives up on ones never prepared or never shown. The bank of 48 generic change requests (8
  per category) is sent to Ahmed for review.
- 2026-09-30 (phase 4, slice 4): Grading: every check goes to /ops (Evidence → Code checks)
  until teachers (phase 7). A grader can't be the student, a friend or a venture teammate. The
  reviewer claims a check (the code shows only then), marks the four rubric parts met or not
  with optional comments and writes feedback; 3 of 4 passes. Claim and grade are in
  `ops_audit_log`; the student is notified and reads the rubric and feedback, never who graded.
  A pass makes the skill L4 (`l4_skills` now includes passed checks) and shows in the drawer's
  proofs. Checks waiting more than 72 hours are marked overdue in the queue; nothing happens to
  them automatically.
- 2026-09-30 (phase 4, slice 5): The nightly ranking is a small state machine instead of one
  SQL procedure. A procedure that commits between batches can't pin its `search_path`, and the
  advisors gate (`function_search_path_mutable`, fail on warn) requires every function to pin
  it. So `ranking-nightly` (03:07 PKT) starts a run (`ranking_runs`, one per PKT day, with the
  formula and an as-of time fixed for every batch) and the per-minute `ranking-step` job does
  one committed step: rings → students in batches of 500 (compute, rapid-gain check, publish)
  → percentiles and tiers → the Sunday snapshot. Each run is in `job_runs`. A failed step marks
  the run failed; the next night starts a new one. `private.ranking_run_all()` runs a whole
  night in one call (pgTAP, or a manual rerun from the SQL editor).
- 2026-09-30 (phase 4, slice 5): Every weight is in `platform_config` `ranking.formula` (caps,
  Work, complexity, skill points and bonus, endorser weights, credential points, the three
  Momentum parts, decay, penalties, tier points and milestones, ring window, rapid-gain limits,
  batch size); the version of that row is the formula version each score records. One SQL
  function per component (`score_work`, `score_skills`, `score_endorsements`,
  `score_credentials`, `score_momentum`, plus `score_adjustments`) returns capped points and the
  evidence ids; `compute_ranking(user, as_of)` is pure over the data. Components are rounded to
  2 decimals after their caps and the total is their sum, never below 0. The 10 reference
  students are worked by hand in `docs/ranking-reference.md` (pgTAP `32_ranking_reference`).
- 2026-09-30 (phase 4, slice 5): Work details. A completed venture's owner, team, weeks
  (created to completed), tags, deliverables, verified members and each member's units are
  frozen at completion (`venture_completions`, `venture_completion_members`; earlier
  completions backfilled from the venture as it stood). A venture counts only if those pass
  every completion rule (≥ 2 members, a deliverable, ≥ 2 verified members). A confirmed
  "before Skilient" GitHub entry counts as a GitHub day; an unconfirmed one counts 0.25 like
  any unconfirmed entry. Completion also creates the Shipped post, which counts as activity.
- 2026-09-30 (phase 4, slice 5): Tiers are cumulative: each tier needs its own milestone and
  every lower tier's (a top-10% student with no L3 skill stays Flare). Percentile is
  `percent_rank()` of the published total over ranked students on the whole platform; "top
  X%" means a percentile of at least 1 − X (with 1,000 distinct totals, exactly the top 100 and
  top 20). Tier and percentile change only in the tiers stage, so every endorsement in a run is
  weighed by its endorser's tier from the previous run. Tested on 1,000 synthetic students
  (`33_ranking_tiers`).
- 2026-09-30 (phase 4, slice 5): Momentum's peak is the highest Momentum earned before decay;
  the 40% floor never lifts Momentum above what the student earned now. Consistency counts a
  student's contribution entries (GitHub ones included), counted pull requests and posts that
  weren't removed; removed posts don't count anywhere.
- 2026-09-30 (phase 4, slice 5): Rings as built. "Endorsed each other within 180 days" means
  the two endorsements are within 180 days of each other (a ring doesn't expire with time).
  Outside evidence is checked per endorsement: its venture is completed with a deliverable, or
  the person endorsed has a GitHub entry in it. A pair is already a ring; connected rings share
  one flag. Endorsements a reviewer decided stay decided (a later endorsement between the same
  people is a new flag); an open flag follows its group and closes itself (cleared, no
  reviewer) once the group is no longer a ring.
- 2026-09-30 (phase 4, slice 5): Rapid gain as built. The gain is measured against the
  published total (or, after a clear, the cleared total). New completions are exempt up to the
  Work gain, except for a student in an open ring. "More than 2 completions in 7 days" is
  flagged when a new completion arrives. An upheld gain becomes a negative adjustment that
  doesn't expire. The first computation and formula changes are exempt.
- 2026-09-30 (phase 4, slice 5): Penalties as built. Every decision that upholds a report
  (Remove, Clear bio and photo, Unlist, Warn) needs a severity (low 50, medium 150, high 300);
  Clear and Unlist are Remove for profiles and ventures, so they take one too. The penalty goes
  to the content's owner, lasts 12 months from the decision, and is in the audit log.
- 2026-09-30 (phase 4, slice 5): Exam periods as built: `accounts` staff (and super admins) on
  two-factor add and remove them at `/ops/exam-periods` with a reason, each audited; at most 45
  days both ends included; one university's periods never overlap. Students read their own
  university's periods (for the score page's pause notice). None are seeded.
- 2026-09-30 (phase 4, slice 5): Snapshots keep points per component only, not the evidence
  lists, so a year of weekly history stays small on the Free plan's 500 MB database.
- 2026-09-30 (phase 4, slice 6): Leaderboards as built. A board is every ranked student with
  onboarding done who hasn't opted out: the viewer's university (optionally one department and
  one batch) or global. Ranks come from the published totals (ties share a rank, then name
  order), so they only move with the nightly run. Ranks are computed before hiding people
  blocked with the viewer, so everyone sees the same rank for the same student (blocked rows
  just don't show). Weekly change is the rank change on the same board since the last Sunday
  snapshot before today, "New" for anyone not on it then. Pages of 50. The viewer's own place
  is pinned above the board with their points (the only place, with /me/score, where points
  show). The opt-out lives in Settings → Privacy (`profiles.leaderboard_opt_out`).
- 2026-09-30 (phase 4, slice 6): Tier badges come from one `tiers_for(ids)` call per page (none
  for people blocked with the viewer) and show on the profile header (restricted card
  included), post cards, Explore people rows, venture team cards and the leaderboard; not in
  chat. The header gets a "Leaderboard" link until the phase 6 shell.
- 2026-09-30 (phase 4, slice 6): /me/score shows the published score: total, tier and this
  week's change; each component with its points, its cap, the change since Sunday and the
  evidence behind it (ventures with role, complexity and share; skills; endorsers with weight,
  mutual and ring marks; credentials; scored posts; active weeks; citizenship; penalties
  linking to the moderation notice); notices for a held gain, an exam pause, decay and a
  pending tier drop (with its date); and what the next tier needs (`next_tier_requirements`).
- 2026-09-30 (Ahmed, phase 4 wrap-up): Phase 4 answers. "Clear bio and photo" and "Unlist" cost
  no points by themselves; only Remove and Warn do (severity required there). A moderator can
  give a severity on Clear or Unlist to add a Warn alongside (a warning sanction, a notice and
  the penalty) when the content deserved one (migration `*_penalty_rules.sql`, pgTAP `36`).
  Tiers stay cumulative (a top-10% student with no L3 skill stays Flare). `/me/credentials`
  stays reached from Settings and the own profile until the phase 6 Me area. Students never see
  who reviewed a credential; the reviewer is stored with every decision (`credentials.reviewer_id`,
  `code_checks.grader_id`, `review_flags.reviewer_id`, `anti_gaming_flags.reviewed_by`,
  `report_cases.resolved_by`, and `ops_audit_log.staff_id` on every step) for audits and phase
  11 appeals: confirmed, nothing to add. The nightly run stays a 03:07 PKT start plus a
  one-step-per-minute job.
- 2026-09-30 (Ahmed, phase 4 wrap-up): Two-factor is on for ahmedmursileenf23@nutech.edu.pk and
  the Phase 4 grant SQL was run, so that account has trust_reviewer and accounts. NUTECH exam
  dates will be entered by hand at /ops/exam-periods; none are seeded or imported. The Phase 4
  production check (`docs/phase-4-production-check.md`) is **deferred** to just before the
  closed beta; it has not been done and Phase 4 is not marked passed on it.
- 2026-09-30 (Ahmed): Adopted token-discipline working rules to keep sessions within budget.
- 2026-10-01 (Ahmed, phase 5 plan): Phase 5 ships in three slices, one PR each: the signing
  core (tables, SQL snapshot builder, `cv-sign` Edge Function, key file, monthly refresh);
  screens and control (`/me/cv`, share links, `/verify/[code]`, revocation, view counts); PDF
  export and the five ATS templates. Technical choices approved:
  - Signing happens in the `cv-sign` Edge Function, not a Vercel server action (PRD build note):
    reading Vault from Vercel would need the service-role key or the database password in a
    user-facing action. The function reads the private key from Vault over its direct
    connection, like `code-check`. The snapshot is built in SQL (`private.cv_snapshot`), one
    builder for the first CV and the monthly refresh; `lib/cv/types.ts` holds its type.
  - Ed25519 from Web Crypto (Deno and Node 22), no `@noble/ed25519`; our own RFC 8785
    canonical JSON (`supabase/functions/_shared/cv/canonical.ts`), tested against the RFC's
    examples.
  - The signature covers the SHA-256 digest of the canonical JSON of
    `{v, code, key_id, issued_at, expires_at, snapshot}`, so it can't be reused under another
    code or date. The snapshot holds integers and strings only.
  - The recruiter API's signed JSON waits for phase 8; `/.well-known/skilient-cv-keys.json`
    explains how to check a signature.
- 2026-10-01 (Ahmed): CV signing key. Nobody creates it by hand: `cv-sign` generates the pair
  and puts the private half straight into Vault (`cv_signing_key:<key_id>`); it never reaches
  Vercel, the repo or a person. `select private.cv_rotate_key();` (SQL editor) creates the first
  key and any later one. **No automatic yearly rotation**; rotation is manual, for emergencies and
  the rotation test. A rotated-out key's private half is deleted from Vault; its public half
  stays in `signing_keys` and the key file forever, and each record names its key, so old CVs
  keep verifying. Because the Free plan has no database backups, a copy of the key file is
  committed to `docs/signing-keys/` after every rotation (setup checklist). A leaked key: rotate,
  then revoke what it signed (procedure, not a feature).
- 2026-10-01 (Ahmed): CV content. Deliverables are a count, never links (PRD 5.28 over 5.18);
  public repositories are named, private ones read "Private repository". The tier always shows;
  the percentile shows as "Top N%" only within the top 50%, and is off by default for students
  who opted out of the leaderboard (they can switch it on in CV settings). The summary is one
  template: "{Department} student at {University}, class of {year}, with verified work in {top
  3 skills} across {n} ventures ({m} completed). {Tier} tier on Skilient, top N%." with a
  merged-pull-request sentence, each part dropped when empty. **Department, not programme**:
  programme is free text and a signed CV shouldn't present unchecked text as verified.
  Endorsements: up to 5, tied to evidence, not hidden, one per endorser, higher endorser tier
  first then newest, with the endorser's full name, venture, skill and note ("note by …").
  Contact: "Contact through Skilient" linking to `/verify/[code]` (phase 8 adds the recruiter
  contact button there); showing an email is opt-in and only the verified university email.
- 2026-10-01 (Ahmed): CV visibility is Private (owner only; links paused), Link (default: anyone
  with a valid share link) or Recruiters (Link plus recruiters on Skilient, from phase 8). No
  public option ("no public profile pages") and no CV view for other students.
- 2026-10-01 (Ahmed): Share links need Spark or above when created; 7, 30 or 90 days or no expiry;
  up to 10 active, each with an optional label; only a hash of the token is stored, so the link
  is shown once. A link always opens the **newest** version; if that version is revoked the link
  shows "no longer available" until a new version is issued, and never falls back to an older
  one. Views are counted with no IP stored. Dropping below Spark keeps existing links working
  until they expire or are revoked.
- 2026-10-01 (Ahmed): Monthly refresh: every student with a CV, whatever their tier (5.18's
  text over its build note's "Spark+"), at 00:30 PKT on the 1st, only if the snapshot changed;
  a new version gets a new code, the previous shows Superseded, no PDF is made, in-app notice
  only. The first CV is issued when the student first opens `/me/cv`. Free students' section
  and order changes apply at the next refresh; Pro "Refresh now" (10 a day) stays off until
  phase 10.
- 2026-10-01 (Ahmed): Verify statuses, checked in this order: Not found, Revoked, Altered,
  Superseded, Outdated, Valid. Valid shows the CV, issue date, valid-until and key id;
  Superseded and Outdated the same with a notice (no link to a newer version); **Revoked shows
  only the code, issue date and revocation date — no name, no reason, no content**; Altered
  shows the genuine CV beside the message; Not found is generic. Codes print as XXXXX-XXXXX
  (Crockford base32) and are read case- and hyphen-insensitively; 30 lookups a minute per IP;
  noindex.
- 2026-10-01 (Ahmed): Revocation. The student revokes any version or link anytime, and after
  revoking the newest can re-issue the same content under a new code. A trust reviewer
  (two-factor) revokes from an /ops/evidence CVs tab with a reason, audited, student notified.
  A sign-in ban revokes every version and link (trigger on `auth.users.banned_until`; lifting
  the ban restores nothing). Account deletion revokes all and wipes the content, keeping code,
  dates and key so the verify page says Revoked. Later evidence changes, tier drops, Pro lapsing
  and graduation never revoke; they show in the next version. When a trust reviewer upholds an
  anti-gaming or ring flag, /ops prompts them to check that student's CVs and revoke if needed.
- 2026-10-01 (Ahmed): PDFs: headless Chromium in our own Vercel function (no outside service),
  one template set for web and PDF, fonts embedded, ligatures off, A4 default with Letter
  optional. **Before building templates, a feasibility spike renders one PDF in a Vercel function
  on the current plan and reports size, memory, duration and cold start; if it doesn't fit, stop
  and propose the alternative.** Each export gets its own hash row (`cv_pdf_exports`); files are
  deleted after 30 days, hashes kept. All five templates are built in slice 3, the four Pro ones
  as locked previews until phase 10. `private.has_entitlement()` stays false except for user ids
  in `platform_config` `entitlements.test_grants` (empty in production, SQL-only), removed in
  phase 10. View counts per link and total (30 days, all time); company names wait for phase 8.
- 2026-10-01 (Ahmed): The domain is **skilient.com**. Verify links and QR codes print
  `https://skilient.com/verify/CODE`, from `NEXT_PUBLIC_SITE_URL` at render or export time; CVs
  store only the code. Until skilient.com serves the app (planned before the closed beta),
  `NEXT_PUBLIC_SITE_URL` is `https://skilient.vercel.app` and any PDF exported is test-only.
- 2026-10-01 (phase 5, slice 1): Signing core as built. `signing_keys` (public, one active),
  `cv_settings` (owner-read; written by slice 2's function), `cv_records` (owner-read; written only
  by `private.cv_issue_commit` from `cv-sign`; `user_id` set null on account deletion so a
  tombstone can remain). Unlisted ventures stay off the CV (teammates didn't choose to show
  them); up to 10 projects, 20 pull requests, 15 skills. The monthly job is `cv-refresh`
  (19:30 UTC on days 28–31; the function acts only when it is the 1st in PKT), queueing pgmq
  `cv_jobs`, drained by `cv-sign` woken each minute (`cv-worker`); each run is in `job_runs`.
  A "first" issue does nothing once any record exists; a monthly one does nothing when the
  snapshot's hash matches the newest unrevoked version.
- 2026-10-01 (Ahmed): Slices 2 and 3 ship together in one PR (overrides "one PR per slice" for
  this phase).
- 2026-10-01 (phase 5, feasibility spike): Chromium on Vercel. The Vercel preview with
  `@sparticuz/chromium` 153 + `puppeteer-core` 25 built and deployed, so the function fits the
  plan's size limit (the package is 67 MB compressed). The preview itself couldn't be called:
  Vercel Authentication protects preview URLs, and this environment's network blocks
  `*.vercel.app`. The same Chromium build measured locally: 4.0 s cold (3.7 s unpacking
  Chromium), 0.4 s warm, 39 KB PDF, 285 MB Node memory. That fits Hobby's 2 GB and 60 s, so the
  build went ahead. The Vercel numbers come from the staff-only `/api/ops/pdf-check` after merge
  (setup checklist); if they don't fit, the fallback is a pure-JS PDF library (no Chromium).
- 2026-10-01 (phase 5): One CV document, two renderers. The PDF prints an HTML string
  (`lib/cv/document.ts`, every value escaped) and the web pages render a React component
  (`components/cv/cv-document.tsx`). Both draw one shared view, and a unit test keeps their
  markup identical for every template. Why: ESLint forbids `dangerouslySetInnerHTML`, and
  `react-dom/server` can't run inside a Next route handler. The QR code is an `<img>` with a
  data: URI (CSP allows `img-src data:`). The paper stays light in dark mode, like a printed page.
- 2026-10-01 (phase 5): PDF export records its SHA-256 only with a MAC from the PDF route:
  HMAC-SHA256 over export, version, template, paper, hash and size. The key is the Vault secret
  `cv_export_secret`, copied to Vercel as `CV_EXPORT_SECRET` (a human step). Without it, a
  student could register the hash of a doctored file through the API, which would defeat the
  Altered check. The route uploads to `cv-exports/{user}/{export}.pdf` as the student (no
  service-role key); the upload is allowed only while they hold `cv.pdf_export`, up to 100 files.
  `record_cv_export` checks the MAC, that the file exists with that size, that the version is
  the student's and not revoked, and 20 exports a day. Files go after 30 days, and unrecorded
  uploads after a day (`cv-exports-daily`, through storage-cleanup). Hashes stay for good.
- 2026-10-01 (phase 5): Five templates: Standard (free), Classic, Compact, Modern and Academic
  (Pro). All are single-column with the same headings and text; only the CSS differs. Fonts are
  Spectral 500/600 and Barlow 400/500/600, vendored as woff2 under the SIL OFL in
  `lib/cv/fonts/` and embedded in each PDF, with ligatures off. The web CV uses Standard for
  everyone until phase 10. The ATS test (`pnpm test:ats`, run in CI's E2E job) prints every
  template and checks with `pdf-parse` that the headings are in order and every skill, project
  title, name and code is there.
- 2026-10-01 (phase 5): `private.has_entitlement()` is still false for everyone except user ids in
  `platform_config` `entitlements.test_grants` (`{key: [ids]}`; empty in production). The E2E
  export test and Ahmed's optional try use it; phase 10 replaces it.
- 2026-10-01 (phase 5): Share-link views are counted once per viewer per link per day, keyed by
  an HMAC of the connection (IP and user agent, `IP_HASH_SECRET`), so no IP is stored. Verify
  lookups count 30 a minute per IP in `rate_limit_events` (scope `cv_verify`); page loads and PDF
  checks both count.
- 2026-10-01 (phase 5): The first CV is issued when `/me/cv` first loads, through `cv-sign` with the
  student's session; if signing fails the page says so. Re-issue (the revoked newest version's
  content under a new code, 5 a day) and Pro refresh (10 a day, stubbed off) also go through
  `cv-sign`. Account deletion keeps a revoked, content-wiped record (a trigger before the delete),
  and a sign-in ban revokes every version and link (a trigger on `banned_until`;
  `docs/emergency-ban.md` updated). Trust reviewers find CVs by code or username at
  `/ops/evidence?tab=cvs` and revoke one or all with a reason (audited; the student gets a
  `cv_revoked` notice, emailed). An upheld ranking flag's page links to each member's CVs.
  Monthly refreshes send an in-app `cv_refreshed` notice only.
- 2026-10-01 (phase 5, spike result on Vercel): `/api/ops/pdf-check` on production (`bom1`,
  Node 22.23) printed the full sample CV in 2.7 s cold (2.2 s launching Chromium) and 0.42 s warm.
  The PDF is 67 KB; memory is 175 MB for Node plus 142 MB for Chromium, about 320 MB against the
  function's 2 GB. That is inside the PRD 10 target (p95 under 10 s) and the plan's limits, so
  headless Chromium on Vercel stays; no fallback renderer is needed.
- 2026-10-01 (ops): The same production build logged Sentry's "Failed to create release: Network
  error / 502 Bad Gateway" after compiling. That is the source-map upload failing on Sentry's side;
  the deploy still went out, and only errors from that build show minified stack traces in Sentry
  (no source maps). No change: it is left alone unless it recurs on every build, in which case the
  Vercel env `SENTRY_AUTH_TOKEN`/`SENTRY_ORG`/`SENTRY_PROJECT` get checked first.
- 2026-10-02 (phase 6, Opportunities): All seven tabs exist at `/opportunities/[tab]` and read one SQL
  function, `opportunities(tab)`, which returns no rows until jobs, contact requests and applications
  (phase 8), competitions and job fairs (phase 9) and project ideas (phase 7) fill it. Each empty tab
  says what belongs there and offers one action. "For you" is ordered by match alone and the UI only
  labels "Sponsored" on the Jobs tab; pgTAP 39 keeps the function text free of any sponsorship input.
  The application tracker route (`/opportunities/applications/[id]`) comes with phase 8.
- 2026-10-02 (phase 6, notification defaults): Kept per-category preferences (phase 3) rather than
  per type. The PRD's "instant email for contact requests and application updates" is not added now:
  only four categories may email instantly (Ahmed, 2026-09-28) and those two have no notification
  types until phase 8, which adds them as categories then. Feedback replies are a new category,
  default daily digest; deletion notices use the existing `account` category (instant).
- 2026-10-02 (phase 6, graduates): `profiles.status` (active, graduate, deleting), `graduated_at`,
  `delete_after`. One platform rule, not 200 university settings: the nightly `graduate-rollover`
  (00:10 PKT) graduates every student whose `graduation_year` is that year or earlier on and after
  1 September (Pakistan time; versioned in `platform_config` `graduates.rule`). `universities.final_year_batch`
  is only an optional exception that replaces the rule for one university, empty by default; accounts
  staff add or clear one at `/ops/graduation` (audited, with a reason). Nothing needs setting up for launch.
  A student who finishes early (December) is still treated as graduating that September.
  Triggers (not edits to the post and venture functions) refuse a graduate's University Feed post,
  application to, or membership of a university-only venture; the automatic "shipped" post is exempt.
  Graduates leave the university boards 12 months after `graduated_at`; the global board keeps them.
  Sponsored Pro is not built until phase 10, so the "graduates lose sponsored Pro" rule is left for
  that phase to honour.
- 2026-10-02 (phase 6, account deletion): Asking needs the typed username and starts 14 days; the
  account then reaches only `/settings/account/delete` (gate in `proxy.ts`), and cancelling restores
  it (graduates stay graduates). The hourly `account-deletion` job passes owned ventures to the
  longest-standing other member (a venture nobody else is on is deleted), queues the person's
  stored images for the storage worker, and deletes the auth user; cascades remove their posts,
  messages, endorsements given and credentials, notifications and reports keep only an empty actor,
  and the CV trigger leaves a revoked, content-wiped record. During the cascade `private.notify`
  ignores the person being deleted, so no notification points at a user that is going. Staff
  accounts can't start a deletion (a super admin removes them). No data export, per PRD 5.25.
- 2026-10-02 (phase 6, learning layer): Tours live in `lib/tours/*` (student now; faculty, recruiter
  and university-admin are empty until their portals), progress in `tour_progress`, tips in
  `tips_seen`, day-dismissals in `ui_state` (only two known keys). The tour uses `@floating-ui/react`
  with a focus trap, Esc to leave, an aria-live step announcement and no motion. Steps whose anchor is
  not on screen (Leaderboard on a phone) are skipped, so a phone sees 8 steps and desktop 9. It starts
  once on Home, resumes at its saved step, and `?tour=1` (Settings, "Take the tour") restarts it.
- 2026-10-02 (phase 6, checklist points): "Each shows its point reward" reads the formula in force:
  L2 skill 15, endorsement 15, completed venture 150 ("when it completes"); profile, GitHub and CV
  show no points because the formula pays none for them.
- 2026-10-02 (phase 6, privacy centre): Profile visibility, recruiter visibility and CV settings keep
  their existing homes and the centre shows their current value with a link; the leaderboard switch
  and blocked people are live there. Blocked companies wait for recruiters (phase 8), viewer names for
  Pro (phase 10) and "who at my university viewed my record" for phase 9, each said plainly on the page.
- 2026-10-02 (phase 6, feedback): Private `feedback` bucket (5 MB, WebP re-encoded by sharp, 10 a
  day per student). Staff triage at `/ops/feedback` for any staff role with claim and audit; a status
  change or reply notifies the student. The "Requests" link moved from the old header to the Ventures
  page (the Ventures nav badge counts applications and invites).
- 2026-10-02 (phase 6, design gates): The two screen-spec design gates (critique and audit passes)
  were not run as separate passes, per the token-discipline rule; axe (WCAG 2.2 AA) runs on every new
  screen in `student-portal.spec.ts`.
- 2026-10-02 (phase 6, deferred): The Phase 4 production check and moving skilient.com stay deferred,
  as asked; neither was run or ticked.
- 2026-10-03 (Ahmed, phase 7 answers): Teacher portal defaults. Until university admins exist (phase 9)
  Skilient `accounts` staff (two-factor) approve teacher requests and import faculty CSVs in `/ops/teachers`;
  `approve_teacher`, `revoke_teacher` and `import_faculty_csv` already accept a university admin of that
  university, so phase 9 only adds its screen. Staff check the university's public faculty page for
  requests that aren't on a CSV. Removing a teacher ends their supervisions and open requests, releases
  their code checks and closes their ideas; past reviews and endorsements stay, marked "former faculty".
- 2026-10-03 (phase 7, signup): Faculty sign up at `/signup?role=faculty` with a university email
  (domain kind `faculty` or `both`; not Google). They get a `faculty` profile with onboarding already
  complete, land on `/teach`, and ask for the teacher role at `/teach/apply` (department, title). A
  pending or removed teacher gets student permissions only: every `teacher_*` function refuses with
  42501 and the portal layout sends them to the apply page. A CSV email is approved the moment it asks.
  Faculty never appear on the leaderboard (only students are scored).
- 2026-10-03 (phase 7, limits): `platform_config` `teacher.limits` holds the launch values: 15
  supervisions at once, 40 endorsements a month, 5 skills per student per venture, weight 1.5, concentration
  flag at more than 30% of 90 days (minimum 10 endorsements so one of one isn't a flag), review due in
  14 days with reminders at 7 and 12, at most 3 open review requests per venture. The 15-supervision cap
  and the weekly grading cap hold under parallel requests (advisory lock per teacher), tested in
  `tests/worker/teacher-concurrency.test.ts`.
- 2026-10-03 (phase 7, ideas): Audience is "my university" (default) or global; a global idea needs no
  extra approval. An idea is open until the teacher closes it, its deadline (end of that day, Pakistan
  time) passes, or `max_teams` non-abandoned ventures started from it. After a team starts, only the
  limit, deadline, label and audience can change. "Start a venture from this idea" is `/ventures/new?idea=`
  (prefilled, project type, linked by `ventures.idea_id`) and invites the idea's teacher to supervise.
  Explore gets a "Project ideas" tab (newest first, never ordered by anything paid). There is no public
  teacher profile page (public profiles are banned); supervised outcomes stay in `/teach` and, from
  phase 9, in the faculty engagement panel.
- 2026-10-03 (phase 7, supervision): One supervisor per venture at a time (partial unique index; history
  kept). A venture owner invites any approved teacher at their university, or a venture started from an
  idea invites that idea's teacher. Supervisors and teachers with an open review request read the
  venture's full data through `private.is_venture_teacher()` (added to `can_view_venture` and two
  policies); they are not members, so they can't log work or use team chat. The supervisor thread is
  plain text (no images, no Realtime; it refreshes with the page), readable by the team and the active
  supervisor only. A supervisor's confirmation is a `contribution_confirmations` row with
  `confirmer_role = 'supervisor'`: faculty-confirmed, and peer-verified everywhere the existing rules look.
- 2026-10-03 (phase 7, reviews): Rubric v1 is stored as `{scope, technical, collaboration, documentation,
  outcome}`, each a 1 to 5 score with a required comment, plus an optional overall comment. The scores
  and comments are visible to the venture's members and the reviewing teacher only; everyone else who
  can see the venture sees "Reviewed by faculty", the teacher and the date. The CV snapshot gets
  `faculty_reviewed` (any review exists) and `faculty_confirmed` (count of the student's entries the
  supervisor confirmed) per project and never a score (`cv_snapshot` wraps the phase 5 function as
  `cv_snapshot_base`). Reviews don't change ranking. A teacher can decline a request; the owner can
  withdraw one; unanswered requests expire at 14 days. A second review of the same venture is allowed.
- 2026-10-03 (phase 7, endorsements): Teacher endorsements go into `endorsements` with
  `endorser_kind = 'teacher'`; only for members of ventures the teacher reviewed or supervised (an ended
  supervision counts), only for skills tagged in that venture, optionally tied to an entry. Ranking weights
  them 1.5 (config), an evidence-tied one reaches L4 alone and makes the skill peer-verified alone, and a
  counting one is Luminary's external signal (`facts.teacher_endorsement`). The concentration check runs
  inside the anti-gaming stage of the nightly run (`detect_rings` now also calls
  `detect_teacher_concentration`) and writes `teacher_concentration_flags` for a trust reviewer in
  `/ops/teachers` (clear or uphold, audited); nothing is removed automatically. Profiles label them
  "Faculty" or "Former faculty".
- 2026-10-03 (phase 7, code checks): A submitted check gets `due_at` (72 hours) and waits with the
  university's teachers who opted in for its skill (`routed_to_staff_at` null); with no eligible teacher it
  goes to Skilient reviewers at once. `teacher-reminders` (hourly; it also sends the review reminders and
  expiry and closes ideas past their deadline) moves a check unclaimed for 48 hours, or held by a teacher
  past 72 hours, to Skilient reviewers. `/ops` shows only routed checks and a trigger stops staff claiming
  an unrouted one. A teacher can't grade a friend, a teammate or a student in a venture they supervised
  (or supervised before); claims use `FOR UPDATE SKIP LOCKED`; the weekly cap counts claims held plus
  checks graded since Monday (Pakistan time). Grading reuses the four-part rubric and sends the student the
  same notification; the code-check Edge Function shows the code to the teacher who holds the check.
- 2026-10-03 (phase 7, digest): Teachers get no per-event emails: their notification types are in-app
  only (category `faculty`). `teacher-digest` (Mondays 09:00 Pakistan time) queues one email per approved
  teacher with something waiting (supervision invites, open and soon-due reviews, checks to grade, ideas
  closing within a week); the notify worker builds it from counts only, never student work, and skips an
  empty one. Teachers switch it off in `/teach/settings`.
- 2026-10-03 (phase 7, deferred): The faculty guided tour stays empty (tours are still student-only), and
  the faculty engagement panel, the `/uni/people` approval screen and supervised outcomes on a university
  dashboard wait for phase 9. The Phase 4 production check and moving skilient.com stay deferred, as asked;
  neither was run or ticked.

## Phase 8: recruiter portal (decisions)

- 2026-10-03 (phase 8, Ahmed's answers): All plan checks are a fail-closed stub until phase 10. `private.org_entitled(org, key)`
  is true only for a verified organisation named under a known key in `platform_config` `entitlements.test_grants`
  (`{key: [org ids]}`; unknown key = denied even if granted; SQL-only, empty in production); `private.consume_quota` and
  `org.trial_limits` (config: 3 seats, 5 contact credits a month, 1 live job slot) cover the limits; every check is in SQL, never
  in the browser. Phase 10 replaces the two function bodies and removes the test grants. Known keys: `talent.full_profile`,
  `saved_searches`, `analytics`, `competitions.create`, `api.access`.
- 2026-10-03 (phase 8, hires): A hire row stores the organisation, `kind` (`intern` for an internship, `full_time` otherwise), the job
  type and `hired_at`, with `fee_status = 'unbilled'`, so phase 10 can invoice exactly. Nothing is charged now. The 90-day question
  (`hire_outcomes`) goes to whoever hired, or an admin, through a notification and the recruiter home.
- 2026-10-03 (phase 8, Explore vs full): Strictly gated. Contact credits only pay for sending requests; they never reveal an
  anonymised candidate. Explore rows carry tier, skills with levels, university, department, batch and an activity band: no id,
  name, photo, username or link, and `talent_index` has no such column at all. Full results, and contact requests (which need an
  id), need `talent.full_profile`; a student reveals themselves by accepting. The trial allowance may include a few requests so the
  flow can be tested.
- 2026-10-03 (phase 8, competitions): Teams submit a GitHub repository URL (no GitHub App provisioning, no fake-GitHub worker).
  The `competition-freeze` Edge Function records each repository's latest commit at the deadline where GitHub lets it be read
  (public repositories; an optional `GITHUB_READ_TOKEN` secret raises the rate limit); private or missing ones are recorded as not
  readable. Repo provisioning by the Skilient GitHub App stays **deferred** (logged here, not ticked). Participants earn L3 evidence
  in the competition's skills; a winner badge counts as one L4 signal toward the endorsement threshold (a win plus one teammate
  endorsement), never L4 on its own.
- 2026-10-03 (phase 8, SSO): Skipped. `/org/plan` says to write to the Skilient team for SSO or an annual invoice.
- 2026-10-03 (phase 8, notices): Contact requests and application updates are in-app plus the daily digest by default (categories
  `contact_requests`, `job_updates`, `recruiting`, all `allow_instant`), and a student can switch either to instant email in
  Settings → Notifications. This changes the 2026-09-28 rule of four instant categories on purpose (Ahmed, 2026-10-03). Notices to
  students name the company, never the recruiter; a decline tells the recruiter that a student declined, not who. Saved-search
  matches leave one `saved_search_matches` notice per due search, which the recipient's digest emails.
- 2026-10-03 (phase 8, two-factor): Recruiters need two-factor at the route (`proxy.ts` for `/recruit` and `/org`) and in SQL
  (`private.require_org` and `create_organization` read the session's `aal`), so a session without it can read nothing. A
  recruiter who verifies their email with no authenticator goes straight to Settings → Security. Staff 2FA reset arrives in
  phase 11; until then `docs/recruiter-2fa-recovery.md` is the manual procedure.
- 2026-10-03 (phase 8, invites): Invites go to the organisation's own domain only (the cached `personal_email_domains` list and every
  other domain are refused), expire after 7 days and work once; only the SHA-256 of the 32-byte token is stored. The admin also gets
  the link on screen in case the email is slow or unconfigured. A recruiter accepts a waiting invite by id from `/org/join` once their
  email matches. One organisation per account; removing a member keeps their rows (inactive) so notes and shortlists keep an author.
- 2026-10-03 (phase 8, API): API routes call `anon`-executable SQL functions that take the bearer token and hash it themselves, so a
  leaked hash can't be replayed and no service-role key is involved. A token shows once, 60 requests a minute per token, and only
  students with a link (an application, or an accepted request or shortlist entry while visible) are reachable. Webhook URLs must be
  https and a public host; the worker repeats the link-preview SSRF checks (DNS, no redirects) at every delivery. The signature is
  `X-Skilient-Signature: t=<unix>,v1=<HMAC-SHA256 of "t.body">`; deliveries retry after 1 minute, 5 minutes, 30 minutes, 2 hours
  and 12 hours, and a webhook pauses after 30 failures in a row. The secret is a column only the worker can read (shown once).
- 2026-10-03 (phase 8, visibility): Turning recruiter visibility off removes the student from `talent_index` at once (a trigger, not
  the 15-minute refresh), hides their shortlist entries ("no longer visible", no name or link) and makes their notes unreachable
  until visibility returns; the notes themselves are kept. Account deletion anonymises the notes (text removed) and deletes the rest.
  A student who applied stays visible to that organisation through the application, and one who accepted through the open chat.
- 2026-10-03 (phase 8, deviations): `talent_index` is a table kept by functions, not a materialised view (a visibility change removes
  one row instead of refreshing a whole view; the 15-minute job still rebuilds it). The candidate "drawer" is only the page, and
  shortlist reordering uses move buttons (keyboard-operable) instead of drag; both are cheap to add in the phase 14 design pass. A
  recruiter conversation is an ordinary DM (`chat_threads.org_id`, `closed_at`) labelled with the company; the student closes it and
  nobody can write to it then. The candidate page shows a student's skills, ventures and endorsements to a verified organisation
  that may open them, and links the signed CV only when the student chose CV visibility "Recruiters". Availability, city and remote
  are new profile fields (Settings → Privacy). Recruiter filters are an allow-list; unknown keys (gender, age, religion, ethnicity,
  photo) are refused by the database, and every search writes `search_audit`.
- 2026-10-03 (phase 8, deferred): Company logo upload (a monogram for now), `/org/billing` and invoices (phase 10), the recruiter guided
  tour, reporting a recruiter (a new report target), account deletion for recruiters, and the hire fee itself (phase 10). The visual
  design-gate pass and in-browser screenshots are phase 14; this phase ran axe in both themes on every new screen instead.

## Phase 9: university portal (decisions)

- 2026-10-04 (phase 9, Ahmed's answers): All 29 planning defaults approved, with the changes noted inline below.
- 2026-10-04 (phase 9, plan stub): Billing is still phase 10, so a university's level is a fail-closed stub. `platform_config`
  `uni.test_plans` = `{university_id: "basic"|"growth"|"campus"}` (SQL only, empty in production). `private.uni_plan(u)` is
  `free` unless the university is claimed (has an owner) and listed there. `private.uni_entitled(u, key)` maps the plan through a
  fixed matrix for known keys only (`uni.dashboard`, `uni.exports`, `uni.student_records`, `uni.skills_gap`, `uni.outcomes`,
  `uni.faculty_panel`, `uni.benchmark`, `uni.accreditation`); an unknown key is denied. `private.uni_limit(u, key)`:
  `uni.admin_seats` 1/2/5/10, `uni.hackathons` 0/0/2/4, `uni.job_fairs` 0/0/1/2 (free/Basic/Growth/Campus). The student key
  `privacy.record_viewers` uses the existing `has_entitlement` test grants. Phase 10 replaces the body of `uni_plan()`.
- 2026-10-04 (phase 9, "per year"): Fair and hackathon quotas count a rolling 365 days from each one's creation (cancelled drafts
  don't count) until phase 10 switches to the licence year.
- 2026-10-04 (phase 9, admin accounts): University admins have the `university_admin` account role: never scored, never on
  leaderboards, no chat, created only through a claim or an invite. An existing faculty account may accept an admin invite and keep
  teaching (the portal comes from its `university_admins` row). Students can never be admins. Two-factor is required at the route
  (`proxy.ts` for `/uni`) and in SQL (`private.require_uni` reads the session's `aal`).
- 2026-10-04 (phase 9, claims): `/uni/claim`: sign up with an email on one of that university's `faculty` or `both` domains, verify,
  set up two-factor, then upload the authorisation letter or MoU (PDF, WebP after re-encode; **5 MB max**, Free plan storage) with a
  title. Accounts staff (two-factor) approve or reject with a reason at `/ops/universities`. One open claim per university; a
  claimed university refuses new claims ("ask your owner for an invite"). Letters are deleted 90 days after the decision.
  Disputes (two claims for one university, an owner who left) are fixed by staff in SQL: `docs/university-claim-disputes.md`.
- 2026-10-04 (phase 9, invites): Owner and admins invite by email on one of the university's domains; 7-day single-use tokens,
  only the SHA-256 stored, the link also shown on screen. Pending invites count toward `uni.admin_seats`, so a free university has
  only its owner. The owner can hand ownership to an existing admin (two-factor, audited).
- 2026-10-04 (phase 9, domains): The owner or an admin requests an extra domain with a reason; accounts staff approve it at
  `/ops/universities` and signup accepts it the moment it is inserted (source `ops`, never touched by the HEC sync). **Public email
  domains** (the phase 1 `personal_email_domains` list) can never become a university domain: refused in the app and by a trigger on
  `university_domains`.
- 2026-10-04 (phase 9, ecosphere visibility): `/u/[slug]` is for signed-in users only. Anyone signed in sees the branding, welcome,
  published pages and global events; announcements, university-only events, the teachers directory and the University Feed stay
  with that university's members.
- 2026-10-04 (phase 9, modules): Feed off: that university's students lose the University Feed and can't post to "my university"
  (Global stays). Events off: no university events listed or created. Project ideas off: university-audience ideas are hidden from
  its students (global ideas still show). Leaderboard off: the University scope disappears for them (ranking unchanged). Teachers
  directory and job board only toggle their ecosphere sections. Turning a module off never deletes data.
- 2026-10-04 (phase 9, branding): Primary and accent colours are used only inside `/u/[slug]`, never in the app shell. Each must
  reach 4.5:1 against `bg/page` in light (#F0EFED) and dark (#0A0A09) themes, checked by Zod in the action and by
  `private.contrast_ratio` in SQL on save, so a direct RPC can't bypass it. Logo and cover go through the sharp re-encode into a
  public `university-media` bucket.
- 2026-10-04 (phase 9, slug): Owner or admin may change the slug at most once every 30 days; reserved words are refused and **old
  slugs stay reserved for 90 days** (`university_slug_history`) so nobody else can take them; they don't redirect.
- 2026-10-04 (phase 9, departments): `departments(university_id, name)` and `programmes(department_id, name)`;
  `profiles.department_id` added, `profiles.department` text kept in sync by trigger so leaderboards, Explore and recruiter filters
  keep working (tested). When a university adds a department, existing profiles whose text matches (case-insensitive) are linked,
  and the migration backfills the same way. Students whose department isn't on their university's list are "Unassigned"
  (coordinators don't see them) and get a Home prompt. Batch labels are display only.
- 2026-10-04 (phase 9, onboarding questions): Up to 3 per university, **multiple choice only (2 to 6 options), no free text**,
  optional to answer. New students see them after step 1 of onboarding, existing students as a dismissible Home card. Admins see
  counts only (groups of 5 or more); never shown to recruiters or other users, never used for targeting. **Sensitive topics
  (religion, ethnicity, health, politics, income) are not allowed**: the editor states the rule, a SQL keyword check refuses the
  obvious cases, and staff can remove any question at `/ops/universities` (audited).
- 2026-10-04 (phase 9, awards): Owner and admins award any of their students, coordinators their own department; name, description
  and an icon from a fixed Phosphor set (no uploads). Shown on the profile and as the optional `awards` field of the CV snapshot
  ("awarded by {University}") from the next version; revoking drops it from the next version. **Awards never affect ranking**
  (no score function reads `badge_awards`; said in code comments and here).
- 2026-10-04 (phase 9, calendar): Owner and admins add semesters (display) and exam periods with the existing rules (≤ 45 days, no
  overlap, reason, audited) plus at most 90 exam days per calendar year per university. `/ops/exam-periods` stays for staff.
- 2026-10-04 (phase 9, records): Growth and Campus only. Owners and admins see all their students, coordinators their own department,
  career office and communications none. "Their students" = student accounts at that university, active or graduate. The list
  `/uni/students` is Growth+ and not logged; every call of `university_student_record()` writes one log row (no dedupe). **No bulk
  export of individual records** (no CSV of the list, no multi-student function) and **record opens are rate-limited to 100 an hour
  per admin**. Logs are kept 2 years (`uni-records-purge`). Never visible: chat, L0 skills, recruiter notes, which recruiters
  contacted a student, individual CV views.
- 2026-10-04 (phase 9, record viewers): Pro students (`privacy.record_viewers`) see the viewer's name, role and time for the last 12
  months in Settings → Privacy; others see what Pro adds and no count.
- 2026-10-04 (phase 9, dashboards): One nightly job (`uni-stats`, 03:37 PKT, after ranking) fills `uni_stats` rows (tables, not
  materialised views, so every read goes through one function that checks the plan). Any group under 5 shows as "fewer than 5",
  **and a count that could be derived by subtracting the visible ones from a visible total is suppressed too** (when exactly one
  group in a breakdown is hidden, the next-smallest is hidden with it). Free universities get Home numbers only and a locked
  dashboard; Basic/Growth/Campus follow the 5.23 table.
- 2026-10-04 (phase 9, faculty panel): Growth+ shows counts per teacher (reviews, supervisions, code checks, endorsements, ideas) plus
  department totals; never student content.
- 2026-10-04 (phase 9, exports): CSV per dashboard area (Growth+) and a PDF of the dashboard through the CV Chromium renderer. **CSV
  cells starting with `=`, `+`, `-` or `@` are prefixed with `'`** (formula injection). Accreditation templates are deferred until
  partners confirm the content.
- 2026-10-04 (phase 9, sponsorship): `final_year_batch` stays staff-only (it also drives graduation, phase 6). `/uni/sponsorship` shows
  the eligible count and active grants (0 until phase 10); the owner can request a final-year batch change, applied by accounts staff at
  `/ops/graduation`. `/uni/billing` shows the level and "write to Skilient". Invoices, activation and reminders are phase 10.
- 2026-10-04 (phase 9, announcements): Posts of type `announcement` with audience university, plus `announcement_meta` (category,
  expiry ≤ 90 days) and `announcement_targets` (departments and/or batches; none = whole university, students and faculty). Owner,
  admins and communications post; coordinators for their own department only. Never ranked or surveyed; one pinned per university at
  a time (≤ 7 days), shown above the platform pin. In-app plus the daily digest, never instant email (60-a-day cap). **At most 3
  announcements a day per university.**
- 2026-10-04 (phase 9, events): New `events` and `event_registrations` (the post-event `event_rsvps` stays). Types talk, workshop,
  hackathon, competition, other; scope university or global; owner, admins and communications create them. Capacity is enforced in
  `rsvp_event()` with a row lock, no waitlist; reminder in-app 24 hours before. Check-in: `/events/[id]/check-in` shows a QR of an
  HMAC token that rotates every 30 s (the previous window also accepted); the phone camera opens `/events/[id]/attend?t=…`; walk-ins
  are registered while seats remain. Attendance feeds records and dashboards.
- 2026-10-04 (phase 9, moderation hide): Owners and admins hide a University Feed post at their university, a comment on one, or a
  student's event post; it is hidden from everyone but the author at once and opens a Skilient report case with the reason. **The
  author is told (in-app) that the university hid it and why; Skilient staff can restore it** (restoring clears the hide; removing
  removes it as usual); every hide and reversal is in `ops_audit_log`-style history (`university_hides`) visible to staff.
  `/uni/moderation` lists cases on their content with category, status and outcome, never the reporter.
- 2026-10-04 (phase 9, hackathons): Competitions gain `host_type` (org|university), `university_id`, nullable `org_id`. Owner, admins
  and career office create them against `uni.hackathons`; no Skilient review (live on publish); 1 to 22 days; own students unless
  opened to other universities; 1 to 5 approved teachers of that university judge, final score = average; L3 evidence and winner
  badge as phase 8; teams submit a repository URL (GitHub App repos stay deferred).
- 2026-10-04 (phase 9, fair companies): Invited by email; the company signs up as a normal recruiter and its booth opens only once
  Skilient verifies the organisation; no plan needed. During the fair and 14 days after, the company sees the name, department, batch,
  tier and verified skills of students in its queue or with a booked slot, and chats with students it called; students are told this
  when they join. **A student who leaves a company's queue disappears from that company's view at once, except for interviews already
  held.**
- 2026-10-04 (phase 9, queues): The university's students plus graduates from the last 12 months; at most 3 queues at once; "Call
  next" opens a DM labelled with the company and fair; no answer in 5 minutes = skipped; one interview slot per booth per student; a
  per-booth row lock keeps positions 1..n with no gaps or duplicates under 200 concurrent joins (tested with 200 parallel PostgREST
  calls); Realtime updates.
- 2026-10-04 (phase 9, fair report): Attendance, conversations, interviews and hires within 90 days (phase 8 `hires`); student
  breakdowns groups of 5+; owner, admins and career office.
- 2026-10-04 (phase 9, roles): As the 5.23 table: owner everything; admin everything but billing and ownership; career office fairs,
  recruiter invitations, placement analytics (outcomes) and hackathons; coordinator teacher approvals, announcements, dashboard and
  records for their own department; communications announcements and events. Hiding content is owner and admin only.
- 2026-10-04 (phase 9, deferred): University-admin guided tour, accreditation templates, GitHub App hackathon repositories, billing,
  invoices and sponsorship grants (phase 10), and the full `/ops/universities` tabs (phase 11; this phase builds claims, domain
  requests and question removal only).
- 2026-10-04 (phase 9, deviations as built):
  - **Brand colours per theme.** No single colour reaches 4.5:1 on both page backgrounds (#F0EFED and #0A0A09), so primary and
    accent each have a light-mode and a dark-mode value, each checked against its own page (Zod and `private.brand_colour_error`).
  - **Claim letters are PDF only** (5 MB; the browser uploads into the caller's folder and the action checks the `%PDF-` bytes, like
    credentials). Paper letters are scanned to PDF.
  - **Onboarding questions show as a Home card** for every student with an unanswered question (dismissible), not as a separate
    onboarding screen, so the onboarding step numbers and gate stay unchanged.
  - **Hiding content happens in `/uni/moderation`** (recent University Feed posts and comments with a Hide form): university-official
    accounts can't open the student feed. Faculty who are also admins use the same page.
  - **Department membership is enforced by a trigger**: once a university has its own list, a student's department must be on it
    (`profiles_tcheck_department`); the Zod schema accepts any 2 to 80 characters and the pickers show the university's list.
  - **Organisers see counts only** for events (going, checked in), never a list of names, so a Basic university gets no
    individual data through events.
  - **Fair invites need an existing recruiter account on the invited domain** to accept (`/fairs/invite`); the booth opens to
    students once Skilient verifies the organisation.
  - Admin actions go to `university_audit_log` (readable by the owner and admins in Settings → Admins); staff actions stay in
    `ops_audit_log` (append-only, `on delete restrict`), which would otherwise block deleting a former admin's account.

## Phase 10: billing (decisions)

- 2026-10-05 (phase 10, Ahmed's answers): All 28 planning defaults approved ("proceed with default"): Safepay first for PKR,
  Paddle Billing as the USD merchant of record (confirm it accepts a Pakistani seller before signing); students and universities pay
  in PKR, organisations in PKR or USD; USD placeholders are PKR ÷ 280 (Starter $55, Growth $160, sponsored post $18, credit $1.10);
  prices from the PRD, seeded by migration, recruiter yearly = 10× monthly; Enterprise and university licences are staff-applied;
  no recruiter trial (Explore = 1 seat, 0 credits, 1 live post); the phase 8/9 keys are aliases of the PRD keys and shortlists and
  notes need Starter; test grants migrated and retired; faculty at Growth/Campus get the post survey; upgrade credit = unused fraction
  of the period's price, downgrades and yearly → monthly at renewal; billing emails always instant; invoices rendered on demand;
  tax only on organisation and university PKR invoices, rates entered by accounts staff; company details in `billing.company`;
  hiring fees with a 14-day dispute and a contact-request block after 30 days unpaid; credits 5–100 for 90 days, sponsored posts
  14 days; final year by the phase 6 rule; sponsorship ends at the end of the first month at least 30 days away; two-factor for
  organisation admin and billing members, the university owner and accounts staff; one accounts staff member may act, audited;
  revenue as numbers and tables; B6 deferred.
- 2026-10-05 (phase 10, simulated gateway rule): `BILLING_GATEWAY_LOCAL` / `BILLING_GATEWAY_MOR` choose `simulated`, `safepay` or
  `paddle`. Outside Vercel production the simulated gateway always runs (with `SIMULATED_GATEWAY_SECRET`). In production it runs only
  while no real adapter's keys are set, unless `BILLING_ALLOW_SIMULATED=1`, and then only for staff and the user ids in
  `platform_config` `billing.simulated_testers` (`may_use_simulated()`). The webhook route refuses `simulated` whenever the rule says
  no. Everything it creates has `live = false`: payments, subscriptions, add-on orders, and invoices in the `TEST-YYYY-NNNNNN` series
  watermarked TEST; revenue counts live payments only. Staff test tools (`ops_simulate`: end the period, fail the next charge, retry
  now, end the grace period) refuse any live subscription.
- 2026-10-05 (phase 10, deviation): **The simulated result is a real HTTP webhook.** The checkout page's server action signs the event
  and POSTs it to `/api/billing/webhook/simulated` (with Vercel's automation-bypass header on protected previews) instead of calling
  the handler in-process as planned: storing an event needs the service role, which CLAUDE.md keeps out of server actions. Same
  verify → store → queue path as Safepay and Paddle.
- 2026-10-05 (phase 10, deviation): **No `pending` subscription state.** A checkout is a `checkout_sessions` row (amount, tax and
  currency fixed by SQL from `plans` and config, idempotency key per click); the subscription is created or changed only when the
  verified payment event is applied. Webhooks are stored in `billing_webhook_events` (gateway + event id unique), not
  `webhook_events`, to keep them apart from the recruiter API's webhooks.
- 2026-10-05 (phase 10, deviation): **Where the jobs run.** Queued events are applied by SQL (`billing-events`, pg_cron every 10 s)
  because applying needs no outside call; the `billing-worker` Edge Function only calls gateways (renewal charges on saved cards,
  refunds) and records each outcome as an event of gateway `worker`. `billing-tick` (every 5 min) ends trials and periods, queues
  renewals and retries (days 1, 3, 6), expires after 7 days' grace, lapses unpaid licences 14 days after their due date, sends
  prepaid reminders (7, 3, 1 days), expires abandoned checkouts, flags overdue hiring fees and opens 45-day offer follow-ups.
  `sponsorship-sync` runs nightly at 01:15 PKT after graduate-rollover. There is no `quota-reset` job: a new period is a new
  `usage_counters` row (PRD 4b.4).
- 2026-10-05 (phase 10, deviation): **Quotas are spent inside the paid SQL write.** `consume_quota` runs in the same transaction as
  the contact request, so a failed write never spends a credit; the TS layer has `getEntitlements` and `requireEntitlement` only
  (`release_quota` exists in SQL). Every paid action first calls `require_entitlement(key)`, which refuses with SQLSTATE `PT402`
  (HTTP 402 through PostgREST) and the action returns `payment_required`; the upgrade sheet opens on that code. Purchased credits
  are spent after the period's allowance, oldest-expiring first.
- 2026-10-05 (phase 10, deviation): **Invoices.** Numbers come from a gapless counter per series and year (`SKL`, `TEST`, `SKL-CN`,
  `TEST-CN`), never reused; an issued invoice can't change or be deleted (trigger; content hash printed); voids issue a credit note.
  PDFs are rendered on demand by the CV Chromium from the immutable row; nothing is stored in Storage (Free-plan space). An invoice
  is DRAFT while `billing.company` lacks legal name, NTN or address (or STRN when it carries tax) or the province has no tax rate.
  Hiring-fee and licence invoices are TEST until `billing.live_mode` is turned on (the setup checklist's last step). USD payments
  get no Skilient invoice; the merchant of record's invoice number is stored on the payment.
- 2026-10-05 (phase 10, gateways as built): Safepay and Paddle adapters are implemented from public docs and SDKs and tested with
  fixtures built from them (`tests/fixtures/billing/README.md`): Paddle `Paddle-Signature ts:body` HMAC-SHA256 with rotation,
  Safepay `X-SFPY-SIGNATURE` HMAC-SHA512 of the `data` object. Not confirmable without a sandbox, so marked `CONFIRM` in code:
  Safepay event names and fields, wallets on hosted checkout, its refund API and saved cards. Until confirmed, **Safepay payments
  save no card** (every Safepay plan is a prepaid period with reminders, never auto-debited) and Safepay refunds are done in its
  dashboard. **Paddle renews its own subscriptions**: the worker's charge for a Paddle subscription is `deferred` and the renewal
  arrives as `transaction.completed` (origin `subscription_recurring`), matched by Paddle's subscription id, never by the first
  checkout's session. A verified event's live flag decides whether money really moved (sandbox = test), except that a simulated
  session can never be completed by a live event.
- 2026-10-05 (phase 10, entitlements as built): Keys and free values in `entitlement_keys`; `privacy.viewer_names`, `seats`,
  `saved_searches`, `analytics`, `competitions.create` are aliases of `cv.viewer_names`, `org.seats`, `recruit.saved_searches`,
  `recruit.analytics`, `competitions.run`. `uni.dashboard` is an enum (none, summary, full, accreditation) and `uni.dashboard_full`
  means "full or above"; `uni.benchmark` moved from Campus to Growth and up (answer 12). `uni.plan`, `org.plan`, `student.plan`
  enums name the level. `has_entitlement` for a number means "more than the free value". Shortlist and note *writes* need
  `recruit.shortlists`; reads stay open so nothing is lost after a downgrade. Fairs and hackathons now count per licence year
  (from the licence's start), replacing the rolling 365 days. The phase 8 `org_quota_usage` counters moved to `usage_counters`.
  No production test grants existed; the migration still copies any into 30-day admin grants and adds an empty final version of
  `entitlements.test_grants`, `uni.test_plans` and `org.trial_limits` (platform_config is append-only).
- 2026-10-05 (phase 10, organisations): Billing-only members take no seat and see Plan and Billing only. At a seat downgrade the kept
  list must include an admin; without a choice, admins then the most recently signed-in members keep seats; the rest become
  `inactive` (they can't open the portal until reactivated; their notes and shortlists stay). A PKR checkout needs the province
  first (it sets the tax). Live posts over the limit pause (new job status `paused`, newest first) and reopen from Billing when a
  slot is free. Dropping below Growth revokes API tokens and pauses webhooks. Hires recorded before phase 10 are waived ("recorded
  before billing launched"). The 45-day offer follow-up is built; the "student says hired at X" trigger waits for that field.
- 2026-10-05 (phase 10, sponsored posts): `job_posts.sponsored_until` drives the "Sponsored" label on the Jobs tab
  (`opportunities()` returns it). pgTAP 39's check that "For you" has no sponsorship input now asserts no ORDER BY in the function
  mentions sponsorship (the label itself has to read the column).
- 2026-10-05 (phase 10, licences): Staff issue a licence with a PO number at `/ops/billing`; it is active on issue, invoiced on 30-day
  terms (bank transfer with the reference, or a pay link) and lapses 14 days after an unpaid due date. A renewal can be issued in a
  licence's last 60 days and starts when the current year ends. Owners ask for a licence at `/uni/billing` (a staff task).
- 2026-10-05 (phase 10, deferred): **B6** (real PKR and USD test transactions) waits for the merchant accounts; the checklist is in
  `docs/setup-checklist.md` "B6". Also deferred: a PayFast adapter, recording a dashboard-made Safepay refund from `/ops/billing`
  (until Safepay's refund API is confirmed staff refund there and void or credit by hand), accreditation report templates, and the
  visual design-gate pass (phase 14; this phase ran axe in both themes on every new screen).
- 2026-10-02 (phase 10, fix): Invoice PDFs answered `render_failed` on Vercel: the route's function didn't include the headless
  Chromium files (`outputFileTracingIncludes` in `next.config.ts` lists them per route). Added `/api/billing/invoice/**`, and
  `/api/uni/export` (the phase 9 dashboard PDF had the same gap); invoices now embed Spectral and Barlow like CVs, since
  Vercel's Chromium has no system fonts.
- 2026-10-02 — Vercel Web Analytics and Speed Insights (PRs #49, #50, opened by Vercel's agent at the owner's request) are
  added to the root layout but render only when `process.env.VERCEL` is set: their scripts live under `/_vercel/*`, which
  exists only on Vercel; elsewhere the URL fell through to the auth gate and returned HTML, a "Refused to execute script"
  error that the E2E CSP checks (rightly) fail on. Both are cookieless and same-origin (`'self'` already covers them);
  PostHog (EU) stays the product analytics.
- 2026-10-02 — Axiom waits for Vercel Pro: its Vercel integration needs Log Drains (Pro only). Shipping logs from `lib/log.ts`
  straight to Axiom's API was the alternative; not worth a token and per-request work when Pro is needed anyway before launch
  (Hobby is non-commercial only). Until then, Vercel's own runtime logs.

## Phase 11: ops portal (decisions)

- 2026-10-02 (phase 11, Ahmed's answers): Five slices, one PR each: (1) ops shell, unified inbox, staff roles, audit log viewer;
  (2) sanctions and appeals; (3) users, view-as, staff 2FA reset; (4) versioned config editor and metrics; (5) org verification
  documents, full university onboarding, the audit before/after sweep over phases 3-10, wrap-up. Every planning default approved
  except charts: **a chart library** (not hand-built SVG) for `/ops/metrics`. Defaults, as approved: a suspension keeps sign-in but
  allows only reading, appealing and account deletion (sessions revoked so it bites now); a ban blocks sign-in and revokes CVs;
  appealable: moderation removals, warnings, suspensions, bans, CV revocations, credential rejections, code-check grades and org
  suspension/throttling (not dismissals or config), within 30 days; an appeal is decided by any staff holding the deciding role
  (super admins cover all) except the original decider, and a super admin's ban goes to a different super admin (with only one,
  the appeal waits and Ahmed is told); reset 2FA is super admin only; view-as covers profile, Me (score, skills, work), CV,
  opportunities/applications, privacy and notifications, never chat, card details or settings forms, open to any staff role with
  a reason, and notifies the user in-app and by instant email with the PRD wording; plan prices get a versioned editor in
  `/ops/config` (new subscriptions and renewals only); the skill dictionary is edited at `/ops/config/skills` (add, rename, retire,
  never delete); org verification gains an optional document (PDF/WebP, 5 MB, private, accounts staff only); a staff role needs
  the account's two-factor already on, no domain rule, no self-removal of super admin, never the last super admin; ops below
  1024px shows a notice but stays usable; each slice is merged by Claude once CI is green; any production `emergency_ban` rows are
  turned into sanctions by checklist SQL in slice 2.
- 2026-10-02 (phase 11, slice 1): `/ops` is now the inbox: one `ops_inbox()` call returns counts, oldest age, unclaimed/yours and
  overdue counts per queue plus the 200 oldest items across reports, credentials, GitHub flags, routed code checks, ranking flags,
  teacher requests, pending organisations, university claims and domain requests, open billing tasks and feedback, each limited to
  the caller's roles. Overdue marks: reports 24 h, code checks 48 h, organisations 48 h, feedback 7 days, the rest 72 h (fixed in
  SQL for now; config in slice 4). Claiming from the inbox calls each queue's own claim function, so "someone else has it" and the
  audit row are unchanged. Teacher, organisation, university and billing items have no claim (their pages never had one); appeals
  join the inbox in slice 2. The reports list moved to `/ops/reports`; staff no longer get redirected from `/ops` to their area.
- 2026-10-02 (phase 11, slice 1): The ops shell is its own layout: a role-filtered sidebar from `lib/ops/nav.ts` (one config),
  the Staff marker with the caller's roles and the storage line; the student shell steps aside on `/ops`. A staff member's
  areas are unchanged (moderators: reports and universities; trust: evidence and teachers; accounts: organisations, universities,
  teachers, exam periods, graduation, billing; everyone: inbox, feedback, audit log; super admins: all plus Staff).
- 2026-10-02 (phase 11, slice 1): Staff roles: `grant_staff_role(email, role, reason)` and `revoke_staff_role(user, role,
  reason)` for super admins on two-factor, audited with the roles before and after. The account must have a verified
  authenticator; a super admin can't remove their own super admin role, and the last super admin can't be removed (super admin
  rows are locked while counting). The audit log is readable by every staff role at `/ops/audit` (filters: staff, action, target
  type and id, Karachi dates; 50 a page); CSV export (10,000 rows max, formula-escaped) is super admin only, needs a reason and
  writes an `audit.export` row before returning.
- 2026-10-02 (phase 11, slice 1): Two-factor for staff was already enforced in SQL (`private.is_staff()` counts a role only on
  aal2) and in `proxy.ts` (aal2 for `/ops`); slice 1 adds pgTAP proving the new functions refuse aal1 staff.
- 2026-10-02 (phase 11, slice 2): Sanctions. `sanction_user(user, warn|suspend|ban, until, reason, case)`: moderators warn and
  suspend for at most 7 days (the form offers 1, 2, 3, 5 or 7 days; just under 7 × 24 h so the 7-day limit holds); super admins
  also ban (empty end = permanent) and suspend longer. A trigger on `sanctions` enforces both limits again whatever function
  writes the row, and only the lift fields can ever change. One suspension or ban at a time (lift first); warnings stack. A
  suspension or ban deletes every `auth.sessions` row (signed out everywhere); a ban sets `auth.users.banned_until` (2999-12-31
  when permanent), which the phase 5 trigger already turns into revoked CVs. While suspended, a `before insert` trigger refuses
  the account's writes on 29 tables (posts, comments, messages, reactions, pins, votes, RSVPs, endorsements, ventures, invites,
  applications, updates, follows, contributions and confirmations, friend requests, credentials, code checks, share links, job
  applications, event registrations, contact requests, job posts, competition teams, ideas, supervisor comments, review
  requests and reviews); reports, feedback, appeals and account deletion still work. Only the acting user counts (`auth.uid()`),
  so jobs and other people's actions are never blocked. Every signed-in page shows a banner with a link to `/appeals`.
- 2026-10-02 (phase 11, slice 2): Organisations: `sanction_org(org, warn|throttle|suspend, …)` for accounts staff. A throttle caps
  contact requests at 1-50 in any 24 hours for up to 90 days (trigger on `contact_requests`, SQLSTATE 54000); a suspension sets
  the organisation's status to suspended until lifted (lifting restores verified). Admins of the organisation are notified and
  can appeal. The suspend/reinstate buttons in the verification form (phase 8) stay for verification problems and, like a
  rejection, aren't appealable; conduct problems use the sanction form on `/ops/orgs/[id]`.
- 2026-10-02 (phase 11, slice 2): Appeals (`appeals`, one per decision by a unique key): sanctions (not a warning from a report
  case, which is appealed through the case), removals and warnings from report cases, staff CV revocations, credential
  rejections and failed code checks, within 30 days, from `/appeals` (also open to recruiter accounts for their organisation).
  The decider role is fixed at filing (moderator; super admin for a ban; accounts for an organisation; trust reviewer for
  CVs, credentials and code checks) and the original staff member can never claim or decide it (check constraints plus a
  trigger, which also makes a decision final). Overturning lifts the sanction, restores a removed post or an unlisted venture
  (removed comments and messages were blanked and cleared photos deleted, so those stay gone), removes the case's penalty and
  warning, approves the credential, or passes the code check (skills recomputed); a revoked CV stays revoked (signed) and the
  student reissues. A banned account emails its appeal and any staff member files it (`ops_file_appeal`, audited). An appeal
  only the original decider could decide (one super admin) is marked "needs another super admin" in `/ops/appeals`.
- 2026-10-02 (phase 11, slice 2): New notification types (category account, emailed): `account_restricted`,
  `restriction_lifted`, `org_sanctioned`, `appeal_decided`; none names a staff member. `docs/emergency-ban.md` now describes
  `/ops/sanctions`; the dashboard ban is only for when `/ops` itself is down.
- 2026-10-02 (phase 11, slice 3): Users. Any staff role searches `/ops/users` (name or part of it, username, exact or partial
  email, GitHub login or id; 2 characters minimum, 50 results, wildcards escaped) and reads a record: account, two-factor state
  and unused backup codes, GitHub and last sync, score and skills, credentials and code checks, CVs, sanctions, appeals, deletion
  state, and ban-evasion hints (a GitHub clash with another account, or the same email name at another domain on an account that
  is restricted, banned or being deleted). Billing stays at `/ops/billing/user/[id]`. Trust reviewers force a GitHub re-sync
  (skips the student's hourly limit) or recompute skills; "score reset" in PRD 5.26 is read as this recompute, with the score
  following at the next nightly run like every other ranking change. Each is audited with before/after.
- 2026-10-02 (phase 11, slice 3): View as user is a read-only staff rendering of the user's own pages (profile, Me, CV,
  opportunities, privacy, notifications), not a session as the user, so staff can't act as them. Starting needs a reason the user
  reads, opens a one-hour `ops_view_sessions` row (new table, RLS on, no client access), writes `view_as.start` to the audit log
  and notifies the user ("Skilient support viewed your account on <date> for <reason>", in-app and instant email). Each page opened
  is appended to the session. No page reads a chat table, and chat notifications are left out of the notifications page.
- 2026-10-02 (phase 11, slice 3): Staff 2FA reset (`ops_reset_mfa`): super admins only, never their own, with an identity-check
  note of at least 20 characters; removes every factor and backup code and every session, audits the counts before/after, adds
  an in-app notice, and the app sends a security email through Resend directly (outside the 60-a-day notification cap, like the
  other security emails). `docs/recruiter-2fa-recovery.md` now covers every account type and the `/ops` steps.
- 2026-10-02 (phase 11, slice 3): "A moderator can't open a chat outside a report" is proven in pgTAP 47: staff (even a super admin
  on aal2) read no `chat_messages` or `chat_threads` rows and `thread_messages` returns nothing for a non-member; the only chat
  content staff see is `report_messages`, copied at report time.
- 2026-10-02 (phase 11, slice 4): Config. Every `platform_config` key has a row in the new `config_keys` (area, description,
  when it applies, JSON schema). The schemas were generated from each key's current value: same keys (no extras, none missing),
  same types, numbers never negative, arrays keep their element type; `pg_jsonschema` (enabled in `extensions`) checks a new value
  in SQL. Super admins save versions at `/ops/config/[key]` with a reason, against the version they started from (a newer save in
  between is refused); the editor shows a path-level diff before saving and every version's diff in the history; versions are
  never edited. `ranking.*` applies at the next nightly run (proven in pgTAP 48: published scores keep formula v1 until the run);
  everything else applies on save. A new config key needs a `config_keys` row (pgTAP 48 fails otherwise).
- 2026-10-02 (phase 11, slice 4): Plan prices are edited at `/ops/config/plans` (super admins, reason, audited before/after; the
  history is the audit log for that plan). They stay in `plans`, so new subscriptions and renewals use them (`renewal_quote` reads
  the plan at renewal) and paid periods keep their price. A plan keeps the currencies it has; staff-applied plans have no price.
- 2026-10-02 (phase 11, slice 4): The skill dictionary is at `/ops/config/skills` for trust reviewers: add (id, name, category,
  optional parent; no GitHub detectors until a developer adds them), rename, retire, restore, never delete; each audited.
- 2026-10-02 (phase 11, slice 4): Metrics. One materialised view (`private.ops_metrics_mv`: signups by account type for 90 days,
  L2+ evidence rate for the 15 largest universities, contact requests per week, hires per month, MRR per stream from live
  subscriptions) refreshed hourly by `ops-metrics` (:23), plus `private.ops_metric_snapshots` for weekly actives per university
  (daily) and queue backlogs (hourly), kept 400 days. `/ops/metrics` is open to every staff role and links to PostHog for funnels
  and retention. Charts use **Recharts** (Ahmed asked for a chart library): series colours are new `--series-1..4` tokens from
  the brand ramps (blue, vermillion, teal, amber), checked with the dataviz validator in both themes (light amber is below 3:1
  against the surface, so every chart also has a table view); one axis per chart, legends for two or more series, hover
  tooltips, 2px lines, 4px rounded bar ends; the chart itself is hidden from screen readers and not focusable, and the table view
  carries the numbers.
- 2026-10-02 (phase 11, slice 5): Audit sweep. pgTAP 49 reads the whole catalogue: every `private` function that requires a
  staff role and writes a table must insert into `ops_audit_log` with both `before` and `after` (or go through
  `private.billing_audit`, which does). Four older functions recorded one side only (`add_exam_period`, `remove_exam_period`,
  `ops_remove_uni_question`, `ops_resolve_spam_review`); they are redefined with both, behaviour unchanged. Two are excluded on
  purpose: `create_post` (a staff announcement is its own record, with its author) and `ops_view_as_page` (it appends to the view
  session, which is the log of that view). A new staff write function without both sides fails CI.
- 2026-10-02 (phase 11, slice 5): Organisation verification documents are optional: an organisation admin uploads a PDF (5 MB,
  `%PDF-` checked like the claim letter; the bucket also allows WebP for a later image path) at `/org/settings` into the private
  bucket `org-documents/{org_id}/`; a new upload replaces the old file (queued for deletion). Only that organisation's admins and
  accounts staff on two-factor can read it; `/ops/orgs/[id]` opens it through a 60-second link. Verification itself is unchanged
  (decide_org; unverified organisations still can't send contact requests or post jobs).
- 2026-10-02 (phase 11, slice 5): University onboarding at `/ops/universities` (search the HEC list by name or domain) and
  `/ops/universities/[id]` (admins and domains, ecosphere, exam calendar, invoices; plans and licences stay at `/ops/billing`).
  Accounts staff can assign an owner without a claim letter for a partner that signed with Skilient: the person must already
  have a university staff account at that university with two-factor on, and a university keeps one owner (the claim path's
  lock and rules). Staff can also add email domains (source `ops`, never touched by the HEC sync; public email domains and
  domains of another university are refused). Both audited. The phase 9 `ops_universities()` (the teacher form's list) is
  unchanged; the new reads are `ops_uni_list`/`ops_uni_record`.
- 2026-10-02 (phase 11): Phase 11 is done: five slices, PRs #55-#59. Every build-plan check is proven in pgTAP: a moderator
  can't suspend past 7 days (46) or read a chat outside a report (47); every ops write has its audit row (49, plus each slice's
  own tests); an appeal can't be decided by the original staff member (46); an unverified organisation can't send a contact
  request (41); a weight change shows up only after the next recompute (48).
- 2026-10-02 (Ahmed, phase 12 answers): Every default in `docs/marketing-design-plan.md` "Settled answers" was taken. In short:
  marketing pages render per request with the nonce CSP (data cached for an hour), not statically, so the signed-in check stays
  server-side and scripts never need `'unsafe-inline'`. Universities gain `live_at`: students and faculty sign up only at live
  universities (NUTECH for the closed beta); staff open them in `/ops/universities`, which emails confirmed requesters. Officials
  may sign up anywhere so portals can be claimed first. "Live at" lists live universities with 10+ verified students. Captures use
  fictional sample content at NUTECH. Higgsfield art is two-colour risograph (10 free credits until a top-up). About, Privacy,
  contact and socials wait for Ahmed's text. University leads go to `sales_leads` in `/ops/leads`. Code-led impeccable build.
  Lighthouse CI stays report-only. Claude merges each slice once CI is green.
- 2026-10-02 (phase 12, design deviations): (1) The hero headline uses a new `--text-hero` token (about 42 px at 1280) instead of
  `text/display`, which can't set the 12-word headline in two lines at 1280. (2) "For organisations" uses three index rows instead
  of three cards (the taste skill bans equal three-card rows). (3) The landing reuses `/api/universities/domains` (now with a live
  flag) instead of a new `/api/public/university-domains`. (4) The impeccable concept roll was skipped because PRD 5.1 and screen
  spec 3.1 pin both the world and the structure. (5) PostHog stays in phase 13; phase 12 only names its five marketing events.
- 2026-10-02 (phase 12, slice 1): The browser Sentry SDK is now its own chunk. The app loads it immediately; the public marketing
  pages load it once the page is idle (`instrumentation-client.ts`). It was most of a 121 KB (gzip) chunk on every page and held
  the landing below Lighthouse 90 (88, now 91 to 95). Errors in the first moment on a marketing page aren't reported. First-load JS
  on the landing is still above the PRD 10 soft budget of 90 KB: React and the Next.js runtime alone are close to it.
- 2026-10-02 (phase 12, slice 1): Nav and footer links appear only for marketing pages that exist (`BUILT_PAGES` in
  `content/marketing.ts`). Main deploys to production between slices, and links to unbuilt pages would 404.
- 2026-10-02 (phase 12, slice 1): The hero's focal sequence is built from real captures (`pnpm marketing:captures`): post A before
  the tick, post A answered (12), its public line at 11 and at 12 (the whole line rolls, because "11" and "12" differ in width),
  and post B. The reader had already answered post B, so only one post shows a question. Captures hide the app's fixed bars. The
  first card is preloaded for the device's colour scheme only.
- 2026-10-02 (phase 12, slice 1): University requests: one row per email address (asking again sends nothing), the token is
  hashed in SQL, and unsubscribing needs a button press (a POST), so link scanners in mailboxes can't unsubscribe anyone.
  A filled honeypot gets a fake success. The limit is 5 an hour per IP plus 300 an hour across the network.
- 2026-10-02 (phase 12, slice 2): Trust-gap figures rechecked. ResumeLab (70%, 1,900 US workers, August 2023, via SHRM) and
  Gallup Pakistan (about 5,000 of 25,000 IT graduates hired by leading firms, via ProPakistani 15 July 2020) match. The PBS Labour
  Force Survey 2024-25 puts 23.9% on women with a master's degree or higher (bachelor's 23.8%), so the copy now says "master's
  degree or higher". It drops the "degree holders overall 10.9%" figure, which wasn't confirmed, and keeps the national 7.1%.
  The P@SHA line is left out. Ahmed signs off before launch.
- 2026-10-02 (phase 12, slice 2): Lighthouse mobile on `/`, five local runs: 95, 93, 96, 90, 93. To get there:
  - On marketing pages, Sentry now loads only when an error happens (then reports it), instead of after idle. Its 148 KB chunk
    (Replay included) was competing with the page.
  - JetBrains Mono is no longer preloaded anywhere.
  - The landing's sample verify code is set in Barlow tabular figures.
  - The phone headline is 36 px, so it, not a capture, is the largest element.
  Tried and reverted: `experimental.inlineCss` (made first paint slower).
- 2026-10-02 (phase 12, slice 2): Plan changes after the design gates:
  - The how-it-works panels carry an icon and text, without capture crops. They are not boxed cards either (craft floor:
    same-size icon cards).
  - The "Our rules" heading is screen-reader only (no eyebrow above the band).
  - The sample CV is one labelled image for assistive tech, so its own h1 isn't the page's.
  - Feed captures carry a shadow only, because the captured card already has its border.
  The finish review ran in-thread: impeccable's reviewer agent isn't installed in this harness.

### 2026-10-03: Phase 12 slice 3 (organisation pages, pricing, about)

- Art: six two-colour risograph prints from Higgsfield `z_image`, the only model on the free plan. The first faculty print had made-up "code" text, so it was redone with plain bars. Each file carries its prompt in EXIF and in `content/art.json`. The prints look the same in both themes, with a hairline frame on the dark ground.
- The organisation pages use the existing captures (venture team, contact request, jobs) and plan columns read from `plans`. The planned talent-search, dashboard and ecosphere captures are deferred, because they need a seeded recruiter on two-factor and a licensed university. Slice 4 adds them if time allows; the pages stand without them.
- Plan lines are worded from each plan's `grants` (`lib/marketing/plan-lines.ts`), so the pages can't promise more than billing enforces. Free columns (Every student, Explore, Every university) are copy, matching PRD 4a and the registry's free values.
- "Talk to us": one open lead per email. A repeat reads as sent; there is no email alert (settled answer 11). There are 5 messages an hour per network and 200 an hour overall.
- `/pricing` shows PKR only. Enterprise reads "Custom". The USD gateway isn't mentioned until it is confirmed.
- About: story and values only. Founders, incubation and the award wait for Ahmed. The story says Skilient "opens first at NUTECH" rather than inventing an origin.
- Fixed in passing: `/ops/metrics` crashed once any university had evidence, because a format function was passed into a client chart. `RankedBars` now takes a format name (`unit="percent"`).
- Lighthouse mobile locally: /recruiters 92–93, /universities 92–93, /faculty 94–97, /pricing 97, /about 95. On phones the portrait prints are served at 480 px, because the print is the largest paint.
- The Gate B review ran in-thread (desktop and phone, both themes) and `impeccable detect` found nothing.

### 2026-10-03: Phase 12 slice 4 (SEO, verify, legal, launch email) and the About content

- About: Ahmed supplied the team (Huzaifa Khan, CEO and Founder; Ahmed Mursileen, CTO and Co-Founder; Laiba Owais, CHRO and Social Media Manager) and the incubation (NEIC, the NUTECH Entrepreneurial and Incubation Center).
- Portraits: on Ahmed's instruction the photos were converted to SVG. Each is a two-colour vector trace (ink and vermillion on paper, vtracer) with the background faded to paper, so all three match the risograph art and the 85 px source doesn't matter. Only the traces are committed.
- Copy: no wording about launching first anywhere, pre-beta or beta (Ahmed). The About story no longer says "opens first at NUTECH", and the "Prices may change" note is gone from /pricing. Ahmed will set prices himself.
- `/verify` moved into the marketing frame (same URLs). The entry page is indexable; code pages stay noindex.
- `/terms` renders the agreement from `agreement_versions`; `/privacy` lists the headings only. Both are built (in the footer) but noindex and outside the sitemap until the final text exists (`NOINDEX_PAGES`).
- SEO:
  - `metadataBase` comes from `NEXT_PUBLIC_SITE_URL`, with a canonical URL per page.
  - `robots.ts` disallows every signed-in area; the signed-in layout already says noindex.
  - `sitemap.ts` comes from `BUILT_PAGES`, and Organization JSON-LD is in the marketing layout.
  - Open Graph cards use `next/og` per page over the shifted OG plate.
  - Satori can't read woff2, so `lib/og/fonts/` holds TTF copies of Spectral 500 and Barlow 500 (OFL, converted with fonttools).
- `/demo` is a public path so it answers 404 instead of redirecting to sign-in (PRD 5.1: "/demo returns 404").
- Launch email:
  - A trigger on `universities.live_at` (null to set) queues one `university_launch` message per confirmed, consenting, subscribed request, and sets `notified_at` at queue time. Closing and reopening never emails anyone twice.
  - The worker checks again that the request is still subscribed and the university still live, and skips otherwise.
  - Launch emails count toward the 60-a-day notification cap.
- `getViewer` now rethrows Next's own signals (`unstable_rethrow`) instead of logging them as errors at build.
- DESIGN.md and `.impeccable/design.json` were written from the shipped tokens. The documenter's qualitative questions were answered with the plan's thesis ("The Record You Can Check"), not asked, per the one-question-list rule. The documenter ran inline (no subagent in this harness).
- The talent-search, dashboard and ecosphere captures stay deferred; the organisation pages ship with the existing captures and the art.

## AI-assisted commits (2026-10-03)

- **Rule (Ahmed, 2026-10-03):** commits an AI coding agent wrote count as the student's work and are labelled "AI-assisted". Before this, a venture linked to a repository built mostly by an agent showed almost no contributions, because the worker kept only commits GitHub attributes to the student's account. PRD 5.5 already says AI-assisted work is legitimate; this is disclosure from the commit itself, not detection.
- **Trust boundary:** an agent commit is credited to a student only when all of these hold:
  - its git author is a known agent identity (`platform_config` `github.ai_agents`; editable in `/ops/config`). If GitHub links the commit to an account, that account's login must be on the list; if it doesn't, the git author email must be. A person's account using an agent's email never counts.
  - it came through a pull request the student's own GitHub account opened and that was merged with a merge commit, in a repository the student shared with the app.
  - Squash and rebase merges are skipped: they write new commits on the default branch (a squash is already the student's own commit), so counting the pull request's commits too would count the work twice.
  - A `Co-Authored-By` trailer alone never counts; anyone can write one.
- **Default agents:** Claude (`noreply@anthropic.com`, `claude[bot]`, the `claude` account), GitHub Copilot's coding agent, Devin, Cursor's agent, OpenAI Codex.
- **Levels:** agent commits count toward L1 and L2 like the student's own. A skill is labelled AI-assisted when more than half of its counted lines (or uses, for frameworks and tools) came from agents. A passed code check removes the label, because it tests understanding.
- **Ranking is unchanged:** AI-assisted L2 scores like any L2 (PRD 5.5: AI-assisted work is legitimate).
- **Where the label shows:** skill chips on profiles, `/me/skills`, the skill drawer (the share of AI lines, the agent pull requests, a badge per commit), the venture Contributions tab ("AI-assisted (Claude)"), recruiter search and the candidate page, and the verified CV ("Level 2, AI-assisted"). `ai_assisted` is optional in `CvSnapshotV1`, so CVs signed before stay valid. CVs pick it up at their next refresh.
- **Not labelled:** Explore people cards list skill names only, without levels, so they stay as they are.
- **Backfill:** `github_user_repos.agent_prs_checked_at` records how far a repository's merged pull requests were checked. The first sync after this change checks the newest 100 merged pull requests, and later syncs check only newer ones. Merged-pull-request webhooks are handled as they arrive.

## Phase 13: hardening (decisions)

- 2026-10-03 (phase 13, plan): Eight slices, one PR each: analytics, alerts, security verification, restore drill, load test,
  then three design-gate slices by screen-spec area (`docs/hardening-plan.md`). One question list with defaults in
  `docs/phase-13-questions.md`; slice 1 is built on its defaults (Q1–Q6) until Ahmed answers.
- 2026-10-03 (phase 13, slice 1, Q1 default): Server-side analytics events come from database triggers through a pgmq outbox
  and the `analytics-worker`, not `posthog-node` in server actions (PRD 10 build note). Same events, but jobs and webhooks
  are covered (subscriptions, first L2, venture completion), nothing waits on PostHog in a request, and only ids and enums
  leave the database. "First time" events fire once per user (`private.analytics_once`, backfilled for people who were
  already past them).
- 2026-10-03 (phase 13, slice 1, Q2 default): Replays mask **all** text, inputs and text-bearing attributes and block every
  user-uploaded image, stricter than PRD 10's list, because names appear on nearly every screen and PRD 10 also says no
  names leave our systems. Layout, clicks and navigation stay visible.
- 2026-10-03 (phase 13, slice 1, Q3–Q5 defaults): PostHog is proxied through `/ingest` on our domain
  (`skipTrailingSlashRedirect` for its API paths; `proxy.ts` now strips trailing slashes itself and skips `/ingest`);
  `localStorage` persistence, no analytics cookie; the never-recorded list is the PRD's plus every page with a secret,
  token or code. Only page views, identify, replays, heatmaps and the five landing events may leave the browser, whatever
  PostHog project settings turn on.
- 2026-10-03 (phase 13, slice 1): The PostHog key is read at run time on the server (not inlined at build), so CI runs a
  second E2E server from the same build with a test key; `tests/e2e/analytics.spec.ts` fakes PostHog at `/ingest`, serves
  the installed recorder, seeds a sampled session and decodes every payload. posthog-js ignores automated browsers
  (`navigator.webdriver`), so that spec presents as a normal browser.
- 2026-10-03 (phase 13, slice 1): `signup_start` fires on the landing email field only; a visit straight to `/signup`
  counts through its page view in the funnel. Organisation-page CTAs carry `data-track` attributes, read by one click
  listener, so they stay server components.
- 2026-10-03 (phase 13, slice 1): posthog-js is a lazily loaded chunk of about 100 KB gzip (after the page is idle), never in
  first-load JS. The size-limit total of all chunks was already over its report-only 450 KB line.
- 2026-10-04 (fix, reported by Ahmed): Password-reset links answered "already used". Mail scanners (Microsoft 365 Safe Links,
  university gateways, Gmail) open every link in a message before the person does, and `/auth/confirm` verified the token on
  GET, so the scanner spent it. Every email link (reset, confirm, magic link, email change) now opens `/auth/link`, whose
  button POSTs the token back to `/auth/confirm` (same-origin only); scanners don't submit forms. Same rule as the
  university-request unsubscribe (2026-10-02). The E2E reset test opens the link with a plain GET first to prove it.
- 2026-10-04 (Ahmed): The app's address is **https://www.skilient.com** (www, not the bare domain; `skilient.com` redirects
  to it). Replaces the 2026-10-01 "https://skilient.com" line. The code reads the origin from settings
  (`NEXT_PUBLIC_SITE_URL`, `APP_URL`, `SITE_URL`); only the billing worker's fallback and the docs named a domain. The
  coming-soon page stays on www.skilient.com for now, so production keeps running at skilient.vercel.app until one
  switch-over (`docs/setup-checklist.md` "Switch to www.skilient.com"); changing settings earlier would send sign-in and
  reset emails to the coming-soon page.
- **2026-10-04 — Alerts (phase 13 slice 2) built on the question defaults 8–12, still unanswered.** One recipient list in
  `/ops/config` (`alerts.recipients`, empty until set); our own sampled web-vitals beacon (10% of page loads, 14 days) for
  the performance alert; Grafana Cloud for database CPU (connections are checked from SQL); the Resend webhook for bounces;
  an interim Sentry error-volume alert for 5xx until Vercel Pro. Change any of them by answering the question.
- **2026-10-04 — `job-watchdog` is in the database.** Every 10 minutes `private.alert_conditions()` lists what is wrong;
  `private.alert_state` emails each alert once, again after a 6-hour cooldown, and once when it clears. Emails go through
  the notify worker (kind `ops_alert`), skip the 60-a-day cap and are not stored in `email_sends`. Why: the jobs, queues and
  signals all live in Postgres, and a failure of the app server must not silence job alerts. If the notify worker itself is
  down, the stuck `notification_emails` queue can't email; UptimeRobot on `/api/health` and Supabase's own emails cover that.
- **2026-10-04 — Resend webhook at `/api/webhooks/resend`, not `/api/resend/webhook`** (question 11's wording), so it sits
  under the one folder lint already allows the service-role client in. Svix signature checked by hand (no new dependency).
- **2026-10-04 — Sentry in Edge Functions deferred.** Workers log JSON lines and their failures reach the watchdog through
  `job_runs` and stuck queues; adding the Deno Sentry SDK to nine functions is a separate change if the alerts prove blind.
- **2026-10-04 — `cron.job_run_details` kept 7 days** (`purge-monitoring` nightly); it grows by about 3,000 rows a day.
- **2026-10-04 — Figma file key allowlisted in `.gitleaksignore`.** gitleaks matched the `file.key` in
  `docs/figma/state.json` on the Figma branch (commit 71abe40) as a generic API key. A file key only names a file and
  grants no access. CI scans every branch, so the match failed unrelated pull requests. Only that one fingerprint is
  ignored; any other value in the file is still scanned.
- **2026-10-04 — Security verification (phase 13 slice 3) on the question 13–15 defaults, still unanswered.** ZAP
  baseline against the production build on the CI runner's local stack (weekly, manual, and on pull requests touching
  headers or the proxy), plus one manual run against production before launch; ASVS checklist in
  `docs/security/asvs-l1.md`, postmortems in `docs/incidents/`; CSP reports to `/api/csp-report` (logged, 10% to
  Sentry, 30 a minute per browser address per server instance, always 204).
- **2026-10-04 — ASVS 5.0.0, not 4.0.3.** 5.0 is the current version (May 2025); its Level 1 has 70 requirements.
- **2026-10-04 — Every form has `method="post"`, enforced by lint.** A form handled only by `onSubmit` submits as GET if
  used before hydration, putting passwords and messages in the URL, history and logs (ZAP 10024). A POST to a page just
  re-renders it.
- **2026-10-04 — Cookies get the `__Secure-` prefix in production builds** (ASVS V3.3.1). The Supabase session cookie
  was neither Secure nor prefixed; it is now `__Secure-skl-auth`, and the app's `sk_*` cookies are `__Secure-sk_*`.
  Everyone is signed out once when this deploys, and each device sends one "new device" email at its next sign-in
  (the device cookie is renamed too). The session cookie stays readable by JavaScript: the browser client needs it for
  Realtime (@supabase/ssr's design), so it isn't HttpOnly as PRD 10 lists; XSS is covered by the nonce CSP instead.
- **2026-10-04 — "Change password" added to Settings → Security** (ASVS V6.2.2/V6.2.3). Before, the only way was the
  emailed reset. The current password is checked on a separate cookie-less client, 5 tries per 15 minutes; the change
  ends every other session, as a reset does.
- **2026-10-04 — Dependency remediation time frames** (ASVS V15.1.1): critical within 7 days (CI already blocks
  them), high within 30 days, the rest through the weekly Dependabot pull requests within 90 days.
- **2026-10-04 — The CSP sweep visits every page, dynamic ones with a made-up id when real data is costly.** Those
  render their not-found state inside the real layout; their full content is covered by the feature specs, which also
  fail on CSP errors. `tests/unit/csp-sweep.test.ts` fails when a new page isn't in the sweep.
- **2026-10-04 — `security.txt` contact is `security@skilient.com`** (the mailbox on the setup checklist), expiring
  2027-09-30; a unit test fails 60 days before, so it's renewed in an ordinary pull request.
- **2026-10-04 — Restore drill (phase 13 slice 4) on question 16's default, still unanswered:** a logical dump
  (Supabase CLI, roles + schema + data) restored into a freshly created scratch project by a manual workflow, because
  the Free plan has no backups; repeated from a daily backup once on Pro. The workflow refuses a scratch database that
  already has tables rather than wiping it, so it can never empty the wrong project. Vault secrets don't decrypt in
  another project, so the drill recreates the operational ones and rotates in a new CV key (old CVs still verify);
  GitHub tokens are lost in a cross-project restore and students reconnect. The dump never leaves the runner.
- **2026-10-08 — CI #177 (main, docs-stage-2 merge) E2E failures are a flake, not a regression:** 3 of 244 E2E tests
  failed (`endorsements.spec.ts:110` hide/show toggle, `teacher.spec.ts:138` accept-supervision, `ventures.spec.ts:162`
  confirm-contribution) on both attempts. The merged PR (#72) touched only `docs/`; `git diff` between the prior green
  run's head (`0581dfd`) and this one (`24d49e2`) has zero changes under `app/`, `components/`, `lib/`, `supabase/`,
  `tests/`. All three failures share a shape: a client action (`router.refresh()` after a server action) whose
  result never lands within the assertion's 5s window, on the single 52-minute, mostly-serial `pgTAP, types, E2E`
  job — consistent with runner contention this late in a long run, not app logic. No code change made; if this
  recurs on an unrelated commit, worth splitting that job or raising the affected assertions' timeout.
- **2026-10-08 — It recurred (CI #181, main, docs-stage-3+4 merge): this is a real, worsening pattern, not a one-off.**
  4 of 244 E2E tests failed (`endorsements.spec.ts:110`, `posts.spec.ts:52`, `posts.spec.ts:128`,
  `ventures.spec.ts:162`). The `endorsements.spec.ts:110` and `ventures.spec.ts:162` failures are byte-for-byte
  identical to #177's (same locator, same stale "Self-reported"/"Hidden from others" text). Again zero app code
  changed in the merge (#74 was `docs/code/PLAN.md` + the stage 4 architecture docs only). Total E2E runtime is
  climbing across consecutive runs — 43.6min → 52min → 56.7min — consistent with the single serial `pgTAP, types,
  E2E` job degrading under sustained load as it runs longer, not a logic bug (the server actions and components
  behind all four failing assertions were re-checked and are correct). Recommendation, not yet acted on: split
  the E2E job (e.g. by Playwright project/shard) or raise the 5s default assertion timeout for mutation-then-read
  checks; worth doing before stage 5 adds more E2E-adjacent work, since the job's growing length is itself part of
  the problem.
- 2026-10-14 (legal text, draft 1): The complete User Agreement (headings 1–14 from PRD 5.27) and Privacy Notice (P1–P13) are written in `docs/legal/user-agreement-and-privacy-notice.md`, not yet published. Not loaded into `agreement_versions` and `/terms` and `/privacy` stay noindex. Publishing needs a new version (it forces re-accept) and review by Pakistani counsel. The app renders only `## ` headings and paragraphs (no lists, bold or links), so the text is plain paragraphs and the body starts at the first `## `. Defaults chosen where the PRD and decisions are silent, for Ahmed to confirm: minimum age 18 (age of majority); refunds only for duplicate or erroneous charges, unused part where Skilient fails to deliver, or where the law requires, and Paddle's policy for USD; price changes on 30 days' notice; a data-access request answered in 30 days (no self-service export at launch); invoices and payment records kept six years; backups kept seven days; governing law Pakistan. Facts the repo does not establish stay bracketed: legal name, registered address, courts' city, contact emails, liability cap amount, staff log retention. Open for counsel: whether university access to student records needs express consent under a data protection law (the PRD says it is covered by the agreement and not optional); scope of university access to graduate records; whether analytics needs an opt-out switch at launch. The text describes Safepay and Paddle, which are not live until merchant accounts exist (B6), and backups as seven days, which needs the Supabase Pro plan (see the setup checklist).
- 2026-10-14 (agreement migration): `supabase/migrations/20261106000000_agreement_v2.sql` inserts the full agreement as version 2 with `published_at` null, so the current version stays 1 and no one is asked to re-accept. Its body is copied from `docs/legal/user-agreement-and-privacy-notice.md` by generation, not retyped. Not published, because the text still has bracketed placeholders (legal name, address, courts' city, contact emails, liability cap, six-year and staff-log periods) and has not had counsel review; publishing would bind every account to text with placeholders in it. Publishing is `update public.agreement_versions set published_at = now() where version = 2;`, done in a later migration once placeholders are filled (a migration may replace `body_md` while still unpublished). Test changes: `06_agreements_onboarding` no longer inserts its own version 2 draft (the real one exists, and the publish and re-accept assertions now exercise it); `54_analytics` uses `private.current_agreement_version()` instead of `max(version)`, so an unpublished draft can't be taken as the accepted version. `pnpm db:reset` and `pnpm db:test` (56 files) pass.
- 2026-10-14 (Google OAuth privacy requirements): The privacy notice checked against Google's "privacy policy requirements" for OAuth apps (support.google.com/cloud/answer/13806988). Added P3 "Google user data": what is accessed (Google account id, email, name; basic sign-in scopes only; no profile photo), use limited to user-facing features, a list of prohibited uses (no targeted or interest-based advertising, no sale or brokers, no creditworthiness or lending, no databases beyond the account, no AI/ML training on it), an explicit affirmation that Google Workspace APIs are not used to train non-personalised AI/ML models, sharing, protection, retention and deletion, revoking access at myaccount.google.com/permissions, and the Limited Use statement. Sections P3 to P13 renumbered to P4 to P14 and cross-references updated. Still open before Google verification: (1) the notice still has bracketed placeholders, and Google rejects template text; (2) `/privacy` renders headings only, so it must show this text, with noindex removed once it is live; (3) the policy must be linked from the app homepage and shown in the app interface (Settings), not only in the marketing footer; (4) the policy URL must sit on the same domain as the app homepage or a verified domain, so the Vercel address `skilient.vercel.app` won't do once the consent screen points at `www.skilient.com`; (5) confirm the OAuth consent screen requests only openid, email and profile, which the notice assumes.
- 2026-10-14 (legal pages and app links): `/terms` shows the user agreement (the text before "## Privacy notice") and `/privacy` shows the privacy notice (after it), both from the current published agreement via `lib/legal/parts.ts`. Both pages are indexable and in the sitemap, and `NOINDEX_PAGES` is empty. The app links to both from Settings (every role) and from the desktop sidebar. `/privacy` shows an unavailable message until agreement version 2 is published: publishing waits for the company legal name, registered address and liability cap, which the text still needs. The Google OAuth consent screen requests only openid, email and profile (confirmed by Ahmed). Lint currently fails on vendored files in `.agents/skills/impeccable/scripts/`, which this change does not touch.
- 2026-10-14 (agreement v2 published): Ahmed supplied the company name (Skilient), the registered address (NEIC, IJP Road, I-12, Islamabad) and the liability cap (fees paid in the 12 months before the event; the PKR floor is removed). The notice and agreement have no placeholders left. `20261107000000_publish_agreement_v2.sql` publishes version 2 (guarded so re-runs keep the first publication date), so every account re-accepts at its next sign-in and `/terms` and `/privacy` show the text. Consequences: accounts that accepted version 1 are asked again; the fixed-amount floor is gone, so a user who has paid nothing has a cap of zero (counsel to confirm that is acceptable). Test updates: 04 (signup records the current version), 06 (version 2 is current; drafts are version 3), and e2e fixtures use `currentAgreementVersion()` instead of a hard-coded 1. Company name is recorded as "Skilient"; confirm whether the registered name needs a suffix such as "(Private) Limited".
- 2026-10-14 (legal entity): Counsel accepted the liability cap (fees paid in the 12 months before the problem, no floor). The legal entity is "Skilient (Pvt.) Limited" in the agreement and notice, with the product name "Skilient" elsewhere. Version 2 is regenerated from the source and republished by the existing publish migration on its next run.

- 2026-10-14 (email migration, Ahmed): replace application/worker Resend HTTP sending and Svix monitoring with Brevo.
  Required categories select Skilient/security@ or Skilient/notify@ even inside shared runtimes; mixed digests split by
  category. Keep queues, preferences, cron schedules and 60/day cap. Brevo's 30-minute UUID idempotency is backed by
  private durable acceptance/lease bookkeeping; expired or changed ambiguous sends require reconciliation. Delivery
  and final hard-bounce webhooks use an independent bearer secret and atomic opaque receipt deduplication.
  Supabase Auth SMTP is separately owned, unchanged here. Inventory/cutover: docs/email-brevo-migration.md.
  Initial implementation LOCAL ONLY: no tests/build/typecheck/lint/Docker/browser/server, push, CI or deployment; authentication tests deferred.
- 2026-10-14 (email migration follow-up, Ahmed): applied brevo_email_delivery through Supabase MCP to Skilient v1;
  aligned its history version to local 20261105000001. Read-only catalog inspection confirmed columns, private tables,
  RLS and denied anon/authenticated execution/access. No code deployed and no tests/live email checks run.
- 2026-10-14 (legal text not showing in production): Version 2 was not published on the first deploy because CI's `migrate-production` job only runs after every gate passes, and the gates failed on `main` (commit 31b6b44): lint failed on vendored `.agents/` files, the worker test expected the pre-Brevo idempotency key, and the E2E robots check waited for a tag that is absent on these pages. Fixed: `.agents/**` joins the vendored ignores in `eslint.config.mjs` (as `.claude/**` already is), the worker test asserts the stable UUID Brevo's sender uses, and the E2E test reads the robots tag without waiting. Lint, typecheck, unit (486), worker (90) and the legal and sitemap E2E tests pass locally. The legal pages and signup render on request (dynamic), so the new text shows once `20261107000000_publish_agreement_v2.sql` runs in production.
- 2026-10-14 (pricing read in CI, root cause): The public plan and pricing reads (`getPublicPlans`, `getPricingExtras`, `getLandingStats`) returned an empty answer when the read failed and cached it for an hour. CI's Lighthouse job builds without a database and saves `.next/cache`, which the E2E job restores by a shared key prefix, so E2E served the empty plan list. The teaser then rendered without its price. Fixed: the cached loaders throw on error, so nothing is stored; exported wrappers fall back to empty values and log the error code; cache keys are versioned (`-v2`) so older entries are never read. The pricing E2E test now reads expected prices through the same anon RPCs the page calls (`public_plans`, `public_pricing_extras`). Price changes by staff still reach the public pages within an hour (the price action does not invalidate the cache); that is a known follow-up.
- 2026-10-14 (Google privacy policy): The Google user data section is rewritten to Google's wording (exact AI/ML affirmation, human-access cases, transfers, downstream compliance, notice on change) and published as agreement version 3 (re-accept at next sign-in, the consent step Google requires for changed use). The version number is not shown on /terms or /privacy: the "Version N" line is removed from both pages. Compliance map and open console items: `docs/legal/google-oauth-compliance.md`.

## Recruiter-readable verified CV (2026-10-19)

- **Rule (Ahmed, 2026-10-19):** the CV reads like any professional CV and carries no evidence; every piece of evidence is on the verify page the CV's code and QR open (`components/cv/cv-evidence.tsx`, under the CV on `/verify/[code]` and share links, only for sections the student shows). Supersedes PRD 5.18's "skills … with level and evidence counts" and the CV's proof lines, repository line and "Checked by Skilient". Why: a recruiter had to be a tech lead to read "TypeScript: Level 3, AI-assisted (2 repositories, 13 active days)".
- **Skills** print in four lines by type (Languages; Frameworks and libraries; Tools and platforms; Practices), strongest first, with no level, count or label. `CvSnapshotV1.skills[].category` is new and optional; older CVs print one plain line.
- **AI-assisted moves from skills to projects on the CV** (supersedes the CV part of 2026-10-03). A project is AI-assisted when more than half of the meaningful lines in the student's counted GitHub entries for that venture came from an agent (the skill rule, per venture). Skills keep the label on the verify page, profiles, `/me/skills` and recruiter views.
- **Projects** read like job entries: title with dates ("Sep 2026 – Present"), role, type, team size and AI-assisted on one line, the team's description as a plain paragraph (no "Description by the team" label, supersedes 5.18's "labelled"; it stays frozen in the signed snapshot), then up to 3 bullets: the student's own notes on contributions a teammate confirmed (latest corrected text, newest first, 160 characters). `projects[].highlights` and `projects[].ai_assisted` are new and optional.
- **Wording:** none of our own text on the CV is in brackets; the contact line is "Contact through Skilient"; the standing line is "Flare tier on Skilient · Top N% of students"; the summary says "across N team projects, M of them completed"; endorsements read "X endorsed React on Y, Sep 2026: “note”"; the footer says "Evidence for every item: <verify link>". University and issuer names print as stored.
- **Default section order:** Summary, Projects, Open-source work, Skills, Endorsements, Credentials, Education. Saved settings still on the old default order move to the new one; chosen orders stay.
- **Issue date** prints as the day in Pakistan, matching the verify page (it was the UTC day).
- Migration `20261109000000_cv_recruiter_layout.sql`; signed CVs are untouched and render in the new layout; the new fields arrive at each student's next refresh.

## Student-first scope (2026-11-02)

- **Rule (Ahmed, 2026-11-02):** Skilient focuses on students only for now, aiming to be the portal a student can't do university without ("if a university student isn't on Skilient, they aren't in university"). Plan: `docs/student-first-plan.md`; features PRD 5.30–5.34; screens `screen-spec.md` §3.14; phases 14–18 in `build-plan.md`; open questions `docs/student-first-questions.md` (phases build on their defaults until answered). Supersedes PRD 4's "launch everything at once" until Ahmed says otherwise.
- **The Record is the headline feature (PRD 5.30):** a signed co-curricular transcript. Issuers are verified societies and Skilient itself (not faculty, not outside organisations). Issuers issue only through Skilient, so the entry is the certificate and receiving it needs an account; walk-ins are added by university email and claim after signup. Why: co-curricular certificates are fakeable Canva PDFs today, every student collects them, and each event pulls its attendees onto the platform.
- **"What do I even learn?" is answered by Paths plus proof tasks (PRD 5.32):** paths from the order seniors proved skills (aggregate, 10 or more seniors, else a config starter path), and a staff-written task per next skill verified by GitHub, then a peer, then a code check. No AI.
- **Social additions:** a digital yearbook for the final year (owner-approved notes, kind superlatives with secret votes, frozen at graduation; PRD 5.33), a skill swap ledger (learner-confirmed sessions become a Taught entry on the teacher's Record; PRD 5.32), share-to-chat, and people you may know (PRD 5.34).
- **Share-to-chat is allowed** into DMs and venture chats (supersedes 5.28 and the CLAUDE.md "Never" line). Shares are never counted or shown. Likes, reactions and saves on posts stay out.
- **No group chats** beyond venture chats; societies have no chat.
- **Events are society-only** (supersedes 5.28's "Event: anyone verified"). Past student event posts stay readable with their RSVPs. Society events get full tooling: stepper creation, form builder, ticket types, waitlist, teams, signed offline tickets, scanner check-in, close-out that issues Record entries (PRD 5.31). Paid tickets are out at launch.
- **Opportunities is renamed Openings** (supersedes the 5.25 hub): one page of category cards across the page (no carousels), each featuring its latest opening; a card opens its category in detail. The campus pulse ("This week") lives there, with no new email.
- **Web push and an installable app are allowed** (supersedes 5.25's "no installable app, no push"), offered after a first meaningful action.
- **Portals:** recruiter and university signup, routes and nav go off behind `platform_config` `portals.enabled`; code and data stay. Faculty stays live as it is and gets the redesign; new faculty work waits for Ahmed's direction.
- **Marketing routes:** `/recruiters` and `/universities` keep their URLs (indexed) with "Talk to us" CTAs into `submit_sales_lead`; `/pricing` redirects (308) to a new `/features` page that lists features and a contact CTA, with no prices; organisation signup and claim routes redirect to `#talk`.
- **The app adopts the neumorphism brief** from the marketing branch (`claude/wonderful-feynman-rmrfgy`), superseding the 2026-10-31 line "the app, portals and /ops keep PRD 9". One system, two densities: the `.neu` tokens become the root tokens with PRD 9 names re-pointed, the app uses smaller radii and shadows, Space Grotesk replaces Barlow (the CV keeps Barlow), and 3D renders appear only at earned moments. `/ops` keeps PRD 9 through a `.classic` scope.
- **Phases:** five build phases (14 New look, 15 Societies and events, 16 The Record, 17 Growth, 18 Community), then the rest of phase 13. Phase 13's design gates run on the new design.
- **Rejected (Ahmed, 2026-11-02); don't propose again:**
  - spaces (university, department, batch, study group), course spaces, My Day, timetable, course resources, campus Q&A
  - group chats, the "now" status line, fresher buddy
  - campus board (buy, sell, lost and found), attendance tracker
  - official course spaces, office hours, the FYP hub, research and lab openings, recommendation letters, society advisor, class pulse
  - internship logbook, freelance proof, group-work receipts

## Student-first answers (2026-11-02)

- **Ahmed answered questions 1–16** of `docs/student-first-questions.md`. Defaults accepted: 2 (claim emails, 180-day hold), 3 (auto-issue Attended and Completed at 72 hours), 4 (CV "Leadership and activities"), 6 (staff verify societies), 7 (8 paths, 10 seniors, Shine or higher), 8 (peer reviewers), 9 (yearbook calendar), 10 (faculty: redesign only), 11 (web push and PWA), 12 (merge the marketing branch in phase 14 slice 2), 13 (Student Pro in-app only), 14 (Space Grotesk; the CV keeps Barlow), 15 (ops keeps PRD 9).
- **1. The Record moves rank slightly** (Ahmed). Formula v2 adds a Record component of at most 100 points, and every v1 component and threshold stays, so no score drops (PRD 5.30, pointer in 5.13). **Only merit entries count**: office-bearer terms, competition results (at least 5 entrants) and volunteer hours, with at most 50 points from any one society. Why attendance is excluded: it is cheap to pile up, and with paid tickets it would let money buy rank (CLAUDE.md "never sell rank"). Skilient-issued entries are excluded because their sources already score (Work, Skills) or, for teaching, are too easy to game early. The weight is open question 17.
- **5. Paid and free tickets** (Ahmed), PRD 5.31:
  - PKR through the local gateway, priced in SQL; a 15-minute seat hold.
  - Receipts in the invoice series "on behalf of" the society; credit notes for refunds.
  - The host picks the refund policy; cancellations refund everyone.
  - Money is held until 7 days after the event, then paid by staff to a staff-verified payout account (CNIC name match). Chargebacks come out of the next payout.
  - A paid ticket buys a seat, never proof or rank.
  - The fee, payout, refund and limit details are open questions 18–21.
  - The merchant agreement must allow collecting on behalf of societies before paid tickets go live (`docs/setup-checklist.md`).
- **16. Existing recruiter and university accounts are deleted** (Ahmed). Default for how (question 22): one migration in phase 14 slice 1 runs `private.delete_account` for every `recruiter` and `university_admin` account and deletes their organisations and seats. Faculty with a seat keep their account. The pull request lists the counts before merge, so the deletion is visible before it runs on production.
- **2026-11-02 (Ahmed): paid tickets are paid directly to the society.** The student pays by bank transfer, JazzCash or Easypaisa using the society's payment details and a reference code, then uploads the receipt (screenshot or PDF). An officer approves or rejects it. **Skilient never handles ticket money**, which supersedes the gateway, payouts, fee and automatic-refund design above; questions 18–20 are dropped. Safeguards (PRD 5.31):
  - a payment-details change takes effect only after a second officer confirms it, because a hijacked officer account redirecting money is the main scam risk
  - 24-hour seat holds
  - duplicate receipt and transaction-ID flags
  - refunds marked sent and received between society and student, with disputes into reports after 72 hours
  - receipts private, deleted 90 days after the event, and on the never-recorded analytics list
  - The agreement must say Skilient isn't a party to ticket payments (setup checklist).
- **2026-11-02 (Ahmed): defaults for questions 17, 21 and 22.**
  - 17: the Record component is at most 100 points, merit entries only.
  - 21: PKR 100 to 10,000 per ticket. The "3 paid events until the first payout" limit is dropped with the payouts.
  - 22: delete recruiter and official accounts through `private.delete_account` in phase 14 slice 1, with counts listed in the pull request.
  - No questions are open on the track.
- **2026-11-02 (Ahmed): no slices on the Student-first track.** Each of phases 14–18 is built whole in one session and one pull request, in order; the build-plan boxes are its parts, not separate sessions. Supersedes the "one slice per session" split in the plan and the "phase N slice M" references above (CLAUDE.md updated).

## Marketing redesign: neumorphism (2026-10-31)

- **Rule (Ahmed, 2026-10-31):** the marketing pages are redesigned to the UI brief now in `app/(marketing)/CLAUDE.md` (design insights, neumorphism system, UX laws). The root `CLAUDE.md` is unchanged; `components/marketing/CLAUDE.md` points to the brief. Scope is the public site only: the app, portals and `/ops` keep PRD 9.
- **How:** `.neu` on the marketing layout re-points PRD 9's semantic tokens to the one surface (#E6E1D8 light, #2A2723 dark), so shared utilities follow. Component classes (`neu-btn`, `neu-card`, `neu-tile`, `neu-well`, `neu-ink`, tier finishes) sit in `@layer components` in `app/(marketing)/marketing.css`. Seal and tier badge are in `components/marketing/neu.tsx`.
- **Fonts:** Space Grotesk (interface) and Spectral italic (the headline's turn) load in `app/(marketing)/fonts.ts`, on marketing routes only. This differs from the root CLAUDE.md stack (Barlow) because the brief asks for it. The CV specimen keeps Barlow so it shows the real document.
- **Contrast (the brief asks for a build-time check):** muted text #6F695F is 4.18:1 on the surface, so it is darkened to #5C564D (5.57:1). Orange used as text or an icon is #A93E17 (4.76:1). Text on signal buttons is ink (4.65:1), because white on #E1592B is 3.71:1. The focus ring is #2C6CB8 (4.09:1), because #4A8BD6 is 2.71:1. Dark mode is our own derivation; the brief only defines light.
- **Sections:** the full-bleed vermillion "Our rules" field becomes the page's one ink card. Orange stays with the hero and the primary action. The organisation rows stay full-width rows (decisions 2026-10-02) but become domain modules: colour band plus pictogram. The hero keeps the tested feed phone and adds a verified record overlapping it, built from the sample CV's own data. On /pricing the pinned plans are Student Pro, Recruiter Growth and University Growth.
- **Background (Ahmed, 2026-10-31: "the background is so empty"):** the brief's texture motifs are added at low contrast and never under body text. A charpai weave (`--weave`, plain over-under strands) shows only outside the content column: in the gutters at 1280 px and in the margins on wider screens. The hero has one orange glow with weave fading out around the phone. Decorative contribution-grid streaks (`components/marketing/streak.tsx`, aria-hidden, busier toward the present) sit beside the How it works, Tiers and Opportunities headings on desktop. A weave fades in on the empty right side of the rules card and around the final CTA card.
- **Richer cards (Ahmed, 2026-10-31: "the cards feel bland"):**
  - Cards and tiles get a convex finish, lit from the top left (`--surface-hi`/`--surface-lo` plus a rim highlight).
  - Panels carry one debossed numeral (`.neu-ghost`) in the How it works steps and the tiers.
  - Steps end with a mono proof line naming what each step checks.
  - Trust-gap figures get a 10-cell ledger bar with the figure's own share filled, never inflated.
  - Tiers show a six-step mini ladder.
  - The venture capture gets an overlapping team byline from the capture's real team.
  - The jobs cell shows the captured post's facts as chips; competitions get a podium and fairs a booth queue (both decorative, aria-hidden).
  - The feed pair gets an "Informative 11 → 12" chip, FAQ items are numbered, and the CV block lists what the signature carries.

## Landing as a story (2026-10-31)

- **Ahmed's answers (2026-10-31):**
  - Story: one student's climb.
  - Hero: proof objects in orbit.
  - 3D: Blender stills with code motion, warm clay with foil.
  - Motion: cinematic chapters, landing only this slice.
  - Copy: rewritten as a story, Ayesha's in the chapters and "you" in the finale.
  - The email field stays in the first screen.
  - Phones get the same story with lighter staging.
  - No scrollbars, and nothing in their place.
  - Organisations, pricing and FAQ move to a calm epilogue.
- **Structure:**
  - Hero (orbit) → prologue (the trust gap on an ink scene that opens to full screen) → chapters 1–4 → chapter 5, the climb → chapters 6–7 → the rules → the finale → the epilogue.
  - In chapters 1–4 the record pins on the right and each chapter's object docks into its row.
  - The climb is a pinned diagonal pan up six terraces.
  - In chapters 6–7 the seal stamps the last row and a recruiter's request arrives and is accepted.
  - Copy is in `story` in `content/marketing.ts`. Every number on Ayesha's record is the sample CV's, and she is labelled a sample.
  - The CV's signing date moves to 1 Oct 2026, the monthly refresh after her 20 Sep endorsement.
- **Motion engine:** CSS scroll-driven animations in `app/(marketing)/story.css`, so there's no animation JavaScript. The only script is the hero's pointer parallax (`orbit-parallax.tsx`). Research: GSAP ScrollTrigger is now free but adds JS. Lenis smooth scrolling is criticised as scroll-jacking. Scroll-driven CSS runs in Chromium and Safari 26; Firefox has it behind a flag. Motion applies only with `[data-js]`, `@supports (animation-timeline: view())` and `prefers-reduced-motion: no-preference`. Otherwise every scene is static at its end state, with inline chapter visuals. Pins apply only at ≥1024×600.
- **Renders:**
  - `scripts/renders/objects.py` builds every object in code and renders it headless in Blender 4.5 (Cycles CPU, transparent, top-left key light).
  - Objects: the seal (ink, foil edge), six medallions (Raw woven jute, Spark tint, Flare signal, Shine gold, Radiant rose-gold foil, Luminary iridescent), the commit keycap, the endorsement rosette, the university-email envelope, the woven charpai team tray (light/dark) and the terraces (light/dark, with step positions projected for the climb).
  - `scripts/renders/export.mjs` trims and exports AVIF/WebP to `public/marketing/objects/` and writes `content/objects.json`.
  - Video stays out (PRD 10): these are stills, and motion is code.
- **Removed:** the hero phone and its focal sequence, the profile card, the "Verified by…" tag, How it works (the chapters tell it), the big step numerals, the streak grids, the tier ladder, the feed/ventures/opportunities blocks and the CV specimen. The captures stay for /recruiters.

## Organisation pages, pricing and about as stories (2026-11-01)

- **Ahmed's answers (2026-11-01):** the pages speak to their reader, from that reader's seat in Ayesha's sample world. Pricing stays calm, with plans rising as steps. About is a manifesto and roll call opened by chai on a charpai. Each page gets its own set of renders.
- **Recruiters:** you are a recruiter at Indus Softworks, the sample company in the product captures. Five pinned chapters: search (names hidden), evidence, contact, hire, trust. Then the rules of contact light up one by one, then the recruiter plans.
- **Universities:** you run careers at National University of Technology, Ayesha's sample university. Five chapters: ecosphere, dashboards, records, fairs, Student Pro. Then the licences and Talk to us.
- **Faculty:** you post the idea behind Library Seat Finder, a sample venture on her CV. Five chapters: ideas, supervise, confirm, review (the five rubric parts as the teacher portal names them), endorse and grade.
- **Pricing:** no pins. Plan columns rise in as stepping stones, the pinned plan gets one moment of light, and the hero holds the seal and a commit only (never a tier, since rank is never sold).
- **About:** the story's four sentences light up on the ink card, the team rises in as a roll call, and each value's seal stamps down.
- **Numbers and data on the stages are samples, labelled "Sample":**
  - Dashboard counts: 41, 36, 22, 9.
  - The record-view log time, the fair queue, the supervisor thread and the rubric scores.
  - Ayesha's skills, levels and evidence are the sample CV's.
- **Captures:** the venture-team capture (a different sample person) leaves /recruiters, because the story must keep one cast. The contact-request and jobs captures (Indus Softworks, Frontend intern (React)) stay as real product windows.
- **Shared parts:** `Orbit`, `PinnedStory` (scenes cross over on one `--pin` timeline) and `LitLines` (the rules effect, now for any number of lines). The story stylesheet moved to the marketing layout.
- **New renders** (same script and look): loupe over a record card, company letter, campus, fair booth with a queue, event ticket, fountain pen, idea bulb, marked-up page, and chai on a charpai.
- **Text never fades in (2026-11-01):** reveals on every marketing page are a mask wipe (`clip-path`) plus a rise, always at full opacity. On phones, chapter kickers sit near the first fold and were half-faded at load, which axe flagged. The clip ends outside the box, so shadows and focus rings are never cut. Only pictures, and stage scenes that start fully hidden, use opacity.
- **Grounded renders** (campus, booth, chai, the landing's tray) get a radial fade at export, so the floor shadow dissolves before the frame's edge instead of showing a square.

## Phase 14: New look (2026-11-02)

- **Merged the docs branch first.** The phase 14 prompt reads `docs/student-first-plan.md` and the phase 14 build-plan section, which were only on `claude/gracious-goldberg-lm63bk`; this PR merges that branch with `claude/wonderful-feynman-rmrfgy` (decisions.md conflict: both appended sections, both kept).
- **Portals flag defaults closed.** A missing `portals.enabled` key reads as recruiter and university off, faculty on (the student-first default), so a broken config can't reopen a portal.
- **404 by rewrite.** Closed portal routes are rewritten in `proxy.ts` to `/_closed` (an underscore folder is never a route), so the URL stays and the app's own not-found page answers with 404. Signed-out visitors get the same 404: the proxy reads the anon `portals_state()` only for portal paths. `/fairs` needs both portals; the student-side jobs, applications, contact requests and job-fair tabs 404 with the recruiter portal. A signed-in recruiter or official whose portal is closed is signed out to `/signin?error=portal_closed`.
- **Signup refusal lives in the hook only.** `validate_signup` (the before-user-created hook) refuses recruiter and official signups; `handle_new_user` is unchanged, because accounts made with the Auth admin API (tests, staff) don't pass through the hook and the portals' code must keep working when the flag is switched on. Organisation signup and claim pages (`/signup/recruiter`, `/org/join`, `/uni/claim`, `/uni/join`, `/signup?role=university_admin`) redirect to `#talk` on the marketing pages.
- **What the deletion keeps.** `private.delete_closed_portal_accounts()` deletes every recruiter and official account through `private.delete_account`, their seats (by cascade), pending official invites, and organisations. Two safest-default choices: faculty keep their account **and** any seat they hold (the portal is off, so a seat does nothing until it reopens); organisations whose competitions awarded a student stay, memberless, because deleting them would cascade the awards off students' L3/L4 skills. Counts come from `scripts/portals/delete-counts.sql` (read-only), listed in the PR; this session can't reach the hosted project, so Ahmed runs it before merge.
- **Talk to us for recruiters.** `sales_leads.kind` now allows `recruiter`; `/ops/leads` shows the kind. `/recruiters` and `/universities` no longer show plan tables (no prices on the public site, decision 13 "Student Pro in-app only"); the landing teaser keeps Student Pro without a price and links to `/features`.
- **Tokens.** The marketing `.neu` palette is now the root (`app/styles/tokens.css`), with derived tokens declared on `:root, .light, .dark` so forced subtrees (the gallery) recompute. Contrast fixes found by `tests/unit/tokens-contrast.test.ts` on the sunk and lit surfaces: error #B8233A → #A81F34 (dark #F2667A → #F47A8C), signal ink #A93E17 → #9C3713 (dark #F58A60), new status inks success #2A6236 and warning #764C00. Tier text colours are darkened ramp steps (ink on every finish for the badge itself). The accent is ink, not blue: blue stays for focus and teams (the brief).
- **App density.** Inputs are 48 px wells (the brief says 56; 48 matches the 48 px buttons in dense forms), buttons 40/44/48. Headings use Space Grotesk 600 (Spectral is `font-serif` for belief moments); the type scale follows the brief's 36/28/20/16 steps at app density, body stays 15 px.
- **Skins for /ops.** Primitives draw with skin tokens (`--control-border`, `--card-shadow`, `--button-shadow…`) that `.classic` swaps for PRD 9 hairlines and shadows, so /ops keeps its dense look with the same components.
- **Shell.** The rail lists every place (primary and secondary); the second tier lists the levels of the current place (Me: Overview, Skills, Work, CV, Score, Credentials, Settings). Societies, Yearbook, Record, Paths and Tickets join `lib/nav.ts` with the phases that build them. The nav key `opportunities` became `openings` (test ids `nav-openings`, `tab-openings`); the page stays at `/opportunities/*` until phase 18 and is titled Openings. Settings, Feedback and sign-out are in the account menu (top right).
- **Lists show the lead only.** A venture row's team tray draws the owner and counts the rest ("+3"), with open roles as pressed holes; the Team tab draws every member. Fetching every member's avatar for a list would be one query per venture.
- **Share is a stub.** The post card shows Share flat and disabled (`aria-disabled`, reason for screen readers) until phase 18; Not for me, Mute and Report moved into `⋯`.
- **Portal E2E runs in its own pass.** Specs that need the recruiter or university portal carry `@portals` and run after the main pass with `pnpm test:e2e:portals` (CI runs both per shard), which switches the flag on in the global setup and off in the teardown, so parallel tests never see it flip.
- **Next.js advisory.** `next build` stopped twice with a "known security vulnerability" notice for 16.4.0 and continued on retry. The stack is pinned (CLAUDE.md), so the upgrade is left to Ahmed (`next upgrade --agent=security`).
- **Lighthouse mobile on `/feed` is below 90, as before.** Measured signed in, mobile, simulated throttling, three runs each on the same container: phase 14 scores 66–68 and `main` scores 62–65 (accessibility 100 on both). The gap is pre-existing: the LCP text paints ~4.7 s late behind the shared client JS (Sentry, Supabase and framer-motion chunks), not the redesign. Closing it is its own piece of work (with the phase 13 performance gate). `content-visibility: auto` on the feed list was tried and reverted: skipped posts confuse axe target-size checks and text locators.

## Phase 15: Societies and events (2026-11-03)

- **Next upgraded in this phase (Ahmed, 2026-11-03).** `next upgrade --agent=security` → Next 16.4.4 (the build's security notice is gone). The upgrade tool's optional telemetry command and its `experimental.agentUpgrade` flag were not run or set: neither was asked for, and the stack line in CLAUDE.md stays as it was.
- **No merging to main until the whole build is done (Ahmed, 2026-11-03).** Phases 15–18 land on `claude/focused-cannon-riu6fm`; PR #110 stays a draft and grows a section per phase.
- **One table for both kinds of events.** Society events extend `events`, `event_registrations` and `private.event_secrets` with `society_id`. The university portal's functions (`events_list`, `uni_events`, `save_event`, `cancel_event`, `uni_events_hourly`) are redefined with `society_id is null`, and `can_attend_event`/`can_see_event` exclude society events, so neither side can read, edit, cancel or remind the other's. `/events/[id]` and `/events/[id]/check-in` try the society event first and fall back to the phase 9 card.
- **Students don't create events.** `create_post` refuses `type = event` unless it carries a `society_id` of a verified society the caller officers ("only society officers post events", 42501). The composer drops the Event type; officers get "Post as" (general or poll) and a link to the event stepper, which posts the event under the society's byline when it's published. Past student event posts stay readable and keep RSVPs (pgTAP 19 seeds one directly).
- **Seats.** Every registration takes `select … for update` on its ticket type row; seats taken = confirmed + held. A full ticket type waitlists (positions from the max + 1, under the same lock); cancelling, a declined registration or an expired hold promotes the next in order (`promote_waitlist`). Proven by `tests/worker/event-seats.test.ts` (120 parallel registrations for 50 seats; 10 parallel cancels move the waitlist up in order).
- **Signed offline tickets.** The QR carries `SKT1.<registration>.<24 hex of HMAC-SHA256('ticket:'||event||':'||registration||':'||user, event secret)>`. The scanner sends it to `check_in_scan`, which recomputes the MAC, so a copied or edited code shows red. One check-in per session per person; a second scan is amber with the first time.
- **Add by email.** A university email at the door checks in an existing student account, or records `event_email_attendees` (+ the check-in row) for a Record claim in phase 16. The domain must be the host university's unless the event is open to all.
- **Live headcount.** A trigger on `event_checkins` calls `realtime.send` on the private topic `event:{id}`; the `realtime.messages` policy lets only that event's staff (officers and added staff) receive it. A failed broadcast never blocks a check-in.
- **Camera on one page only.** The global `Permissions-Policy` keeps `camera=()`; `/events/:id/check-in` gets `camera=(self)` (a later header entry in `next.config.ts`). Browsers without `BarcodeDetector` use the typed or handheld-scanner code field.
- **Close-out issues later.** `issue_event_entries` (or the hourly `event-closeout` job when the 72-hour window ends) stores the preview (attended, completed, results, volunteer hours, emails) in `event_issuances`. Phase 16 turns it into Record entries; nothing is shown as issued on the Record yet.
- **Term confirmations stored, not issued.** `confirm_term` records who confirmed; the hourly `society-tick` ends terms and notifies the President (`term_ended`). Record issuing is phase 16.
- **Paid tickets: what's built and what's deferred.** Payment details need a second officer (proposer can't confirm, enforced by a check and in SQL), audited in `society_audit_log`; reference codes `SKL-XXXX`; 24-hour holds expired by `event-tick`; receipts re-encoded with sharp or accepted on `%PDF-`, stored at `event-receipts/{event}/{registration}/{uuid}`, deleted 90 days after the event by `event-closeout` through storage-cleanup; officers approve or reject with a reason. **Refund proof upload is not built** (the PRD says optional): an officer marks Refund sent with an optional note.
- **Duplicate receipts.** Flagged when another payment in the same society has the same sha256 of the uploaded bytes, a 64-bit difference hash within 4 bits (`bit_count` over the xor; `lib/images/proof-file.ts` computes it with sharp), or the same transaction ID (case-insensitive). Officers decide; nothing is rejected automatically.
- **Disputes go to the society first.** "I paid but nobody has confirmed it" (any time while the receipt is under review) and "Refund not received" notify the officers; if the payment is still undecided, or the refund still disputed, 72 hours later, the hourly `event-closeout` job opens a report case on the registration (`report_target` event_registration), and moderators can then read that receipt (the storage policy checks for the case). A cancelled paid event with refunds still unmarked after 14 days opens a case too.
- **Report targets.** `society`, `event` and `event_registration` join `report_target`; moderators can dismiss or warn on them. Suspending a society or pausing its paid tickets is a trust reviewer's action in `/ops/societies` (audited before and after).
- **Society requests in the ops inbox.** `ops_inbox` gains the `societies` queue (trust reviewers, 72-hour SLA, claimable); `claim_society(p_society, p_claim)` claims and releases like the other queues.
- **Society media.** Logo, cover and event covers go to the public `society-media/{society}/` bucket (sharp re-encode, uploaded as the officer); at most 60 live files per society, replaced and deleted ones go to storage-cleanup (trigger on `societies` and on `events.cover_path`). `save_society_event` only accepts a cover in the society's own folder that exists.
- **Never recorded.** `/events/[id]/ticket` (receipt upload), `/events/[id]/manage` (receipts on the Payments tab) and `/societies/[slug]/manage/payments` join `NEVER_RECORDED`, alongside check-in.
- **Analytics.** `society_requested`, `society_verified`, `event_published`, `event_registered`, `event_checked_in` are tracked by triggers in the feature migrations; `tests/unit/analytics.test.ts` now scans every migration, not only `*_analytics.sql`.

## Phase 16: The Record (2026-11-03)

- **Built on the phase 15 branch.** Phase 15 (PR #110) isn't merged, and Ahmed asked for no merges to main until the student-first build is done, so this branch starts from `claude/focused-cannon-riu6fm` and its PR targets that branch.
- **Entry lifecycle.** `record_entries.status`: `held` (a walk-in's entry waiting for a claim, no owner), `awaiting` (names an officer who took part in issuing it: waits for a second officer), `pending` (queued on pgmq `record_jobs`), `sealed`, `revoked`, `superseded`. "Names the issuing officer" is: the officer who pressed Issue, who set the result, who logged the hours, or who added their own check-in by hand. Term confirmations are already by a second officer (phase 15), so they go straight to pending.
- **Signing.** `RecordEntryV1` (`lib/record/types.ts`) is signed by cv-sign's new `record_drain` action with the CV key and RFC 8785: the envelope is `{v: 1, type: "record_entry", code, key_id, issued_at, entry}` (`_shared/cv/record.ts`). The holder's name and university are in the signed entry, so held entries are signed only after a claim. Cron `record-worker` wakes the function each minute while the queue has work. Codes share `/verify/[code]` with CVs; a trigger on both tables refuses a code the other already has.
- **Issuing.** Phase 15's close-out writes `event_issuances` (the officer's Issue, or `event-closeout` at 72 hours for Attended and Completed); a trigger on that insert makes the entries in the same transaction, then marks the issuance `signed`. Results count entrants as teams with a checked-in member or a result (team events), otherwise people checked in or placed. Each member of a placed team gets the result. Office bearer issues when a term is confirmed; Venture completed issues to each member with verified work when `venture_completion_members` is written. Existing queued issuances and confirmed terms are issued by the migration.
- **Only verified societies issue.** Entries are issued only while the society is `verified`; a suspended society's existing entries stay unless revoked.
- **Revocation.** Officers of the issuing society or staff (trust reviewers, moderators), with a category (`issued_in_error`, `not_earned`, `misconduct`, `other`) shown at /verify and a reason only the student sees. Officers are audited in `society_audit_log`, staff in `ops_audit_log` (before and after). Appeals: `appeal_decision_type` `record_revocation`, decided by a trust reviewer; overturning issues the same entry again under a new code (a signed revocation stands, as for CVs).
- **Corrections.** Report a mistake (`record_corrections`, one open per entry) → an officer corrects the title, evidence line, place or hours. The correction is a new entry with `supersedes`; when it seals, the old one becomes `superseded` and the CV's pick follows it. Officers can also keep the entry with a note.
- **Claims.** `record_claims` holds the email's SHA-256 (the address itself stays in phase 15's `event_email_attendees`). A trigger on `auth.users` (insert and email verification) matches the verified address; Claim moves the entries only while the account's current verified email still hashes the same. One email per person per event (`unique (email_hash, event_id)` and `sent_at`), kind `record_claim` in the notify worker, linking to `/signup?email=` (a plain page a scanner can't consume). If the address already has an account at close-out, the entry goes straight to it. Nightly `record-claims-expire` deletes unclaimed entries after 180 days (`record.limits.claim_days`).
- **PDFs are downloaded, never stored.** The PRD mentions the `cv-exports` bucket pattern; certificates and transcripts are printed per request and returned directly, and only their hash and codes are recorded (`record_pdf_exports`, MAC with the existing `cv_export_secret`), so there is no bucket to clean. The transcript's QR opens `/verify/transcript/[id]`, which checks every entry on it today. Fonts: Spectral, Space Grotesk and JetBrains Mono woff2 files in `lib/cv/fonts/` (OFL texts beside them).
- **Free, not Student Pro.** Certificates, the transcript and share links are free: the Record is the proof (CLAUDE.md "proof is free"). 30 PDFs a day.
- **Share links** always expire (7, 30 or 90 days), at most 10 active, no tier gate. They show sealed entries the student didn't hide.
- **CV.** Section `activities` ("Leadership and activities") joins the default order after Skills; settings on the old default move to the new one. The student picks up to 8 sealed entries (`cv_settings.record_entries`); the snapshot gains `activities` (label, issuer, when; evidence line and code for the verify page only).
- **Formula v2.** `ranking.formula` version 2 = v1 plus `caps.record` 100 and a `record` block (president 35, officer 25, places 30/20/15, finalist 10 for any lower placing, 5 entrants, 2 per volunteer hour with 20 a year, 50 per society, 30-day hold from `societies.verified_at`). One term per society per academic year keeps the higher. The yearly volunteer cap fills in date order across societies. Entries count from their signing time, so the as-of reruns stay reproducible. R11–R13 in `docs/ranking-reference.md`; pgTAP 34 and 48 now expect the versions after 2. Announced with a `ranking_formula` notification to every scored student (in-app only) and a note on /me/score.
- **Ledger render.** The empty state uses the existing `page` render; the ledger-book render from `scripts/renders/objects.py` needs Blender, which this session doesn't have.
- **/ops/record.** Trust reviewers and moderators look an entry up by code and revoke it (new `OPS_AREAS` row).
- **Report target.** `record_entry`: a pinned entry on a profile (or one an officer of its society can see); moderators can dismiss or warn.
- **Landing chapter 7 claims only what's live (Ahmed, 2026-11-03).** "Recruiters find her. They ask first." described the recruiter portal, which is off by flag. Chapter 7 is now "Shared": Ayesha sends a link to her signed CV with each application (it expires, she can revoke it, she sees its view count), and whoever opens it can check the code at /verify. The card and its scroll animation are unchanged; only its content is (a share link with Copy link → "Copied · 14:32" and Revoke). Copy key `story.shared` replaces `story.found`. The organisation pages still describe the recruiter and university offer behind "Talk to us".
- **Landing FAQ claims only what's live (Ahmed, 2026-11-03).** "How do recruiters contact me?" becomes "Can recruiters find me on Skilient?" (not yet; share a link to your signed CV or Record instead). The same pass removes the other recruiter and university claims from the landing FAQ: recruiters joining ("Who can join?"), "being found by recruiters" ("Is it free?"), university staff opening student records (now: nobody at your university sees your activity; society officers see what they issued, supervising faculty see the venture), and "visible to recruiters" after graduating.
- **Unused pricing copy removed (Ahmed, 2026-11-03).** `pricingPage` in `content/marketing.ts` (it still promised "being found by recruiters") and `components/marketing/plan-table.tsx`, its only reader, were dead since `/pricing` became a 308 to `/features` in phase 14. Their CSS (period toggle, plan columns, `step-rise`/`plan-light`) went with them. `lib/marketing/plan-lines.ts`, `getPublicPlans`/`getPricingExtras` and the anon `public_plans`/`public_pricing_extras` functions stay: they're unit-tested and the in-app Student Pro screens may use them.

## Phase 17: Growth (2026-11-04)

- **Built on the phase 16 branch.** Phases 15 and 16 (PRs #110, #111) aren't merged and Ahmed asked for no merges to main until the student-first build is done, so this branch starts from `claude/elegant-ramanujan-1gpgie` and its PR targets that branch.
- **Roles live in `lib/github/taxonomy/paths.yaml`,** beside `skills.yaml` (whose sync hash would have forced a needless taxonomy re-sync migration). The migration loads the same JSON into `platform_config` `paths.seed` (schema-checked, editable in /ops/config); `tests/unit/paths-seed.test.ts` fails if the two drift or a skill id isn't in the taxonomy.
- **Order = median days from each senior's first L2 in the role.** Absolute first-L2 dates would order by cohort, not by learning order, so each senior's offsets are measured from their own first L2 in the role's set. Seniors: ranked, Shine or higher, students not deleting, holding at least 60% of the set (rounded up) at L2. Skills no senior holds go last in starter order. "Median N later" is the difference between consecutive medians.
- **`user_skills.l2_at`** (new, kept by a trigger) records the first L2. Rows from before this phase use their last update as the best available date.
- **Paths are platform-wide only.** PRD 5.32 forbids per-university paths under 10 seniors; with launch numbers no university reaches that, so per-university orders are not computed at all. Revisit when a university has 10+ seniors in a role.
- **A done proof task proves a square but never changes a skill level or rank.** The square ticks (L2, or a done task), the evidence row is kind `proof_task` (shown as L2 evidence) and the Record entry is Skilient's; `user_skills` and the ranking formula are untouched, so tasks can't be farmed for points.
- **GitHub verification:** the linked repository holds a counted commit made since the task started that shows the skill (it reached L1 or L2 there). `submit_task` queues that repository's `harvest` (no sync job) and the worker calls `private.task_github_check` after every recompute, so push webhooks complete tasks too. GitHub gets 30 minutes (`tasks.limits.github_wait_minutes`) before peers are asked by the 5-minute `proof-tasks-tick`.
- **Peers:** L2+ in the skill, a student, any university, never friends, never blocked, never in an open or upheld `ring`/`swap_ring`/`swap_repeat` flag together, not suspended, under 5 accepted reviews in 7 days. Friendship is checked again at accept and at the decision. A peer is asked at most once per attempt (declined or not), so a resubmission goes to new peers. If everyone in a round declines, the next round goes out at once. Confirm needs every checklist item ticked; Needs changes needs a note.
- **Code check route** reuses `request_code_check` (so its rules apply: L2 from own commits, 30-day retry); a pass completes the task, a fail/expiry sends it back as Needs changes.
- **Skill swap:** one open swap per pair per skill either way round; up to 5 open requests per learner and 3 upcoming sessions per swap (`swaps.limits`). Sessions can be confirmed once they have started; the 10-hour pair cap counts confirmed sessions starting within 7 days either side. A mutual swap is two swap rows (one Taught entry each, only if that direction had a confirmed session); ending one ends both. The Taught entry's date is the last confirmed session; reminders go out once, up to 24 hours ahead.
- **Ring flags are flags only.** `swap_repeat` (3 confirmations within 24 hours between a pair) and `swap_ring` (a three-person teaching cycle with confirmed sessions in 30 days) go to the existing ranking-flag review in /ops/evidence; upholding records the decision, and a reviewer revokes Taught entries in /ops/record. Swaps don't touch rank, so nothing is held while a flag is open.
- **Limit refusals use SQLSTATE 23514** (`limit`) so their own message reaches the student; 54000 is reserved for rate limits, which the app words generically.
- **Report target `swap`:** either side reports; the other side owns the case; moderators dismiss or warn.
- **No /ops area added:** the proof-task bank is a Config tab (`/ops/config/tasks`, trust reviewers edit, audited) and the swap flags join the existing ranking-flag queue.
- **The Openings "Paths" and "Skill swaps" cards** wait for phase 18, which builds Openings; the drawer's openings list ventures with an open role that needs the skill.

## Phase 18: Community (2026-11-04)

- **Built on the phase 17 branch.** Phases 14–17 (PRs #110, #111, #112) aren't merged and Ahmed asked for no merges to main until the student-first build is done, so this branch starts from `claude/admiring-galileo-j0hyfw` and its PR targets that branch.
- **Openings in one call.** `openings_overview()` loops the visible categories over one internal `private.openings_items(user, category)` and returns every card (latest item, count, updated time, new dot) as one jsonb. `openings(category, sort, matched_only, q, after)` pages a category: matches first, then deadline soonest or newest, 30 a page. Nothing reads a sponsorship or plan. `opportunities(tab)` stays as it was; portal cards reuse it.
- **Portal cards.** Jobs, contact requests and applications need the recruiter portal; competitions either portal (hackathons are university-hosted); job fairs both (the phase 14 rule). Asking for a closed category is `22023` and the page 404s.
- **"Matched"** is a role, induction role or idea that needs a skill the student holds at L2 or higher. Path squares and swap teachers are always the student's own, so they're always "matched"; events don't match on skills.
- **URLs use hyphens** (`/openings/venture-roles`, `/openings/this-week`); SQL keys underscores. `/opportunities` and `/opportunities/for_you` → `/openings`; `contact_requests` and `job_fairs` → their hyphenated slugs; everything else `/opportunities/:path*` → `/openings/:path*` (all 308).
- **New dot and badge.** `openings_seen` records when a student opened each category ("overview" for /openings). The dot shows when a card's newest item is newer than that; the nav badge `openings` counts inductions and society events published at the student's university since they last opened /openings (capped at 99; a week back for someone who never has), so the badge stays cheap on every navigation.
- **This week** is rebuilt nightly (`openings-this-week`, 02:17 PKT) per university with students: up to 5 posts from the last 7 days that 3 or more people found informative (`openings.limits`), society events in the next 7 days, inductions published that week, ventures started that week. Only ids are stored; titles and visibility (`can_view_post`, `can_view_venture`, blocks) are read live. No email.
- **Yearbook batch.** The book opening on 1 February of year Y is for students graduating in Y (graduation rule, 1 September). If a university's `final_year_batch` names a later year, that batch gets it instead. Members are students with that graduation year at that university, active or graduated (alumni keep access).
- **Yearbook dates** come from `yearbook.calendar` (question 9 default: open 1 Feb, vote 1 Jun for 21 days, winners told at the close, reveal 48 hours later, freeze 1 Sep), all in Pakistan time. Crons: `yearbook-open` (daily 00:11 PKT), `yearbook-reveal` (hourly: vote-open notice, tally at the close, reveal), `yearbook-freeze` (daily 00:17 PKT).
- **Ties share a title.** Two nominees with the same top count, both at 5 or more, are both told and both shown; each may decline on their own. A declined title is never passed to the runner-up.
- **Opting out of superlatives** means never being an option and not voting (the vote page shows "opted out"); opting out after being told declines the title and deletes the student's own votes.
- **Votes have no policy and no grant**, so even the voter can't select their row; their own choices come back only through `yearbook_ballot()`. Votes are deleted at the freeze.
- **Frozen means frozen.** A trigger refuses any insert or update on a frozen book's pages, notes and votes, whoever writes; moderation (`removed_at`) and account deletion (cascades) still apply.
- **Yearbook photos** go to a private `yearbook-photos/{user}/{uuid}.webp` bucket (sharp re-encode at 512 px, up to 10 files per student), readable by the owner and their batch, signed per request; replaced ones go to storage-cleanup.
- **Page PDF** (`/api/yearbook/pdf`) prints the caller's page with approved notes through the Record PDF Chromium; never stored; 5 a minute.
- **Yearbook reports.** Targets `yearbook_page` and `yearbook_note`. Moderators can Remove (hides it, severity applies, audited before and after, the owner is told it was removed, never by whom), Warn or Dismiss. An overturned appeal shows it again. `/yearbook` is never recorded by analytics (unapproved notes, the ballot).
- **Share-to-chat.** `chat_messages.shared_post_id` (set null when the post is deleted) plus `shared` (so a deleted post still says "This post isn't available"). A share is an ordinary message (blocks, the 30-a-minute limit, mutes); the card is built for each reader by `post_cards`. Undo deletes the shares within 15 seconds (the sheet's toast lasts 10), so recipients see them disappear over Realtime. Only DMs and venture chats. Analytics `post_shared` records the thread type only.
- **People you may know** scores same department and batch (3), same department (1), each mutual friend at the same university (2), a shared venture (4) or society (3). Other universities appear only through a venture or society; a shared venture or society also lets a person through whose profile visibility would otherwise hide them, since they already see each other in member lists. Friends, pending requests, dismissed, blocked and muted people never appear.
- **Push is in Vault only.** `vapid_public_key`, `vapid_private_key`, `vapid_subject`; the browser gets the public key from `push_public_key()`. This replaces the setup-checklist line that put the public key in `NEXT_PUBLIC_VAPID_PUBLIC_KEY` and named the private one `web_push_vapid_private`: one place, and the restore drill makes its own pair (`scripts/restore/vapid-keys.mjs`, `reseed-vault.sql`, `REQUIRED_SECRETS`).
- **What's pushed.** `notification_types.pushed`: chat_message, event_reminder, event_changed, event_cancelled, record_entry, induction_decided, swap_request, swap_session_reminder, yearbook_note. Per-category switches (messages, societies, record, growth, yearbook; default on once a device subscribes) in `notification_push_prefs`. `private.notify` queues pgmq `notification_push`; a collapsed chat notification still queues a push (the device replaces it by thread with `Topic`).
- **The notify-worker sends push without a library** (`_shared/notify/webpush.ts`: VAPID ES256, RFC 8291 aes128gcm, Web Crypto only). It runs before the email pass, so push works without Brevo. Endpoints are limited to the browsers' push services (FCM, Mozilla, Apple, WNS) in both SQL and the worker, so a subscription can't aim the worker anywhere else. 404/410 deletes a subscription; other failures retry (up to 3 times when no device took it) and five strikes delete it. Pushes older than 6 hours, read, blocked or turned off since queueing are dropped.
- **CSP.** `manifest-src 'self'` joins; `worker-src 'self'` was already there. `connect-src` is unchanged: the page never talks to a push service. `/sw.js` and `/offline.html` skip the proxy and `/sw.js` is never cached.
- **Service worker.** Handles ticket pages only: network first, the last good copy of the last 10 tickets the student opened without signal, the offline page if there is none. Every other navigation bypasses it entirely (an earlier version passed all navigations through `fetch()` for an offline fallback; dropped to keep streamed pages exactly as they render without a worker). No feed or other page is cached. Sign-out deletes the ticket cache in every tab and unsubscribes the device's push before the session ends. Registered in production builds only.
- **When push is offered.** On the ticket page (registering is the meaningful action) and after the first message sent in a chat; never on load, never again after "Not now" on that device; also in Settings → Notifications.
- **No new /ops area.** Yearbook moderation goes through reports; the new config keys are editable in /ops/config; nothing else here needs staff.
- **Renders.** Empty cards reuse the existing renders (tray, campus, ticket, bulb, terraces, chai, page); the yearbook render from `scripts/renders/objects.py` needs Blender, which this session doesn't have.
- **Two E2E fixes outside this phase's specs.** `societies.spec.ts` typed the second ticket scan while the form was still busy from the first (its headcount refresh), so Enter was ignored; it failed 2 of 3 runs on the phase 17 build too. The test now waits for the button to be enabled. Next 16 keeps an earlier route's tree hidden in the DOM after client navigations, so test-id locators that can match both use `.filter({ visible: true })`.
- **No app-wide `<Toaster>`.** Mounting one around the app shell made pages render twice after client navigations (CI on PR #113: duplicated messages, posts and plan names), so the share sheet shows its own "Sent to … · 14:02 · Undo" beside the button for 10 seconds instead of a toast.

## Phase 13 finish: load test, design gates, launch-gate recheck (2026-11-04)

- **Answers (Ahmed, 2026-11-04), recorded before the work.**
  - Start from main after phases 14–18 are merged. PR 110 (phases 14 and 15, carrying 16–18) merged first, then this branch was cut from main.
  - Load test: this PR writes the k6 journeys (feed, Openings, event registration and check-in, `/me/record`, plus the PRD 10 busy-hour mix), thresholds mapped to every PRD 10 target, the synthetic load-data seeder for the scratch project and a manual GitHub workflow that runs both. They are checked with a short low-concurrency smoke run on the local stack. Ahmed triggers the 300-user, 30-minute run against the scratch project and a deployed app. **The build-plan box stays unticked until that run passes; failures are fixed in a follow-up.**
  - Everything else as asked: both design gates on every screen in `docs/screen-spec.md` (light and dark, phone and desktop) on the neumorphism design, and the PRD 4 launch-gate recheck with portals off.
- **One PR, not slices 5–8.** The plan's last four slices (load test, design gates A, B, C plus the wrap-up) ship together, the same rule as the Student-first track (no slices).
- **Launch gate (PRD 4), technical items rechecked with portals off** (`platform_config` `portals.enabled` = false; recruiter and university signup, routes and nav off).
  - *Every screen built, both design gates, light and dark:* **applies.** Every screen students, faculty, visitors and staff can reach is gated at 390 and 1280 px in both themes (`tests/e2e/design-gates.spec.ts`, `docs/design-gates.md`). The recruiter and university-official screens (screen-spec 3.7 recruiter and university rows, 3.9 recruiter Explore and job fairs) **no longer apply to launch**, because nobody can reach them. They still run in the `@portals` pass, so switching the flag on later isn't blocked on a gate.
  - *E2E for every cross-account flow:* **applies, with a different set of roles.** Student, faculty, society officer (societies, events, check-in, close-out, Record issuing and confirming, payments review) and staff journeys are in the main pass. Recruiter and university-admin journeys **no longer apply to launch**; they stay green in CI's `@portals` pass.
  - *Security audit clean, RLS tests for every role:* **applies unchanged.** The recruiter and official roles still exist in the database, so their refusal tests stay. The ASVS L1 file and the ZAP baseline cover the student-first build; ZAP against production stays a pre-launch step (`docs/security/zap.md`).
  - *Billing, a real test transaction in PKR and USD:* **USD no longer applies.** USD was for the merchant of record (international recruiters and universities), and Student Pro is sold in-app in PKR only (student-first answer 13). Ticket money never passes through Skilient (paid tickets go straight to the society). **PKR still applies** to Student Pro through the local gateway and stays open as B6 until the merchant account exists.
  - *Phase 13 boxes:* PostHog, alerts, ASVS, ZAP, CSP and the restore drill are unchanged by the scope. The alert list still applies: "Payments" covers the Student Pro gateway. The **load test** drops the job-fair queue (a university-portal feature) and uses event-day registration and check-in as the busy moment with a race for seats.
  - *Not technical, noted only:* "at least one paying recruiter" no longer applies with portals off; the partner university (NUTECH, the beta site) and the closed beta still do.
- **Design gates in the E2E suite, with one fixture post per worker.** `tests/e2e/design-gates.spec.ts` runs on every PR with the rest of the suite (about 10 minutes on three workers). Its sweep accounts are shared with the CSP sweep (`tests/e2e/sweep-fixtures.ts`), and the student with a venture and a post is made once per worker: one post per chunk pushed `survey.spec.ts`'s own post off the first page of the ranked NUTECH feed after its reload.
- **Fixes the gates found** (detail in `docs/design-gates.md`): phone-dock badge order (WCAG 2.5.3 on every phone screen), the icon rail on short laptop screens, buttons that shrank and clipped their label (Button primitive `shrink-0`), the not-me danger button, the progress-card eyebrow, the empty society cover well, the check-in side stripe, Openings sidebar rows for Paths and Skill swaps, the teacher-portal eyebrow and judging empty state, a focusable sideways-scrolling DataTable, and em-dash placeholders in /ops (now "Not set"). The default page title is "Skilient: Prove it. Don't claim it." (no em dash).
- **2026-11-05 (restore drill, first run):** restoring production's role dump into the scratch project failed on `GRANT SET ON PARAMETER "log_min_messages" TO "supabase_realtime_admin"` (permission denied: the hosted `postgres` user isn't a superuser). That grant belongs to Supabase's own role and a fresh project already has it, so the drill now skips `GRANT`/`REVOKE … ON PARAMETER` lines from `roles.sql`, restores the rest (role timeouts, any custom roles) and lists what it skipped in the run summary. Nothing was written by the failed run: the restore is one transaction.
- **2026-11-05 (restore drill, second run):** the schema restored, then the data failed on `pgmq.a_analytics` missing. pgmq queues are tables `pgmq.create()` makes at run time; the schema dump leaves them out as extension members while the data dump keeps their rows. The drill now records production's queues (`pgmq.meta`) when dumping, creates them on scratch after the schema, and loads the data without the pgmq rows (in-flight jobs; workers rebuild missing work on their next tick). The job limit is now 180 minutes: the schema alone took 33 minutes, every statement waiting about 0.23 s for the round trip from GitHub's US runner to Mumbai.
- **2026-11-05 (restore drill, third run):** queues and most data restored, then `permission denied for table buckets_vectors`: Supabase-managed Storage tables the hosted `postgres` user may not write. Rather than one fix per table, the drill asks scratch which tables outside `public`, `private` and `pgmq` aren't writable (or don't exist) and skips their rows, listing each with the rows production had; the compare step still reports any `auth` or `storage` count that differs. Scheduled jobs are in neither dump either, so production's `cron.job` (name, schedule, command, on/off) is recorded and re-scheduled on scratch inside the restore, which the compare step's cron check needs.
- **2026-11-05 (restore drill, fourth run):** the restore passed (dump 8.6 min, restore 34 min, Vault re-seeded, functions deployed, new CV key, Storage 8 of 8 files), then the compare step found no `supabase_migrations.schema_migrations` on scratch: both dumps leave the CLI's migration history out as Supabase-managed. A restored project without it would replay every migration on the next `db push`, so the drill now dumps that schema and its rows by name and restores them in the same transaction.
- **2026-11-05 (Ahmed): no spending on GitHub.** The organisation's included Actions minutes are used up until 30 November and the budget stays at $0, so jobs on GitHub's runners are refused. The two long manual workflows, Restore drill and Load test, now run on a self-hosted runner on Ahmed's Linux machine (`runs-on: [self-hosted, linux, skilient]`, setup in `docs/self-hosted-runner.md`); their installs no longer need root. From Pakistan the restore should also be far faster than the 34 minutes it took from GitHub's US runners. CI on pull requests stays on GitHub's runners and is blocked until the reset.
- **2026-11-05 (restore drill, first run on the self-hosted runner):** dump 5.3 min and restore 11.6 min from Pakistan (34 min from GitHub's US runners); migrations, tables, functions and cron jobs matched; 23 policies were missing. `supabase db dump` leaves out everything on Supabase-managed schemas, including ours: the access policies on `storage` and `realtime` tables and our 12 triggers on `auth.users` (profile on signup, analytics, CV ban and delete, Record claim matching). `scripts/restore/managed-objects.sql` prints SQL for exactly those (policies on storage and realtime; triggers on auth, storage and realtime tables whose function is in `public` or `private`), and the restore applies it after the data. The compare step now counts realtime policies and those triggers too, so a gap like this fails the drill instead of passing quietly.
- **2026-11-05 (production behind `main`):** the migration job on `main` never ran for phases 14–18: the CI runs after PRs #110 and #114 failed (the second when Actions minutes ran out mid-run), so the job was skipped while Vercel deployed the new code. Re-running CI #287 applied six of the fourteen, then stopped in `20261112000001_the_record.sql`: its announcement of ranking formula v2 called `private.notify` with a null entity id, and `notifications.entity_id` is required. CI never saw it because test databases have no scored students. The file is fixed in place (it was rolled back on production and never recorded anywhere) to use the student's own id as the entity. Checked by rebuilding locally to `20261112000000`, adding scored students and a confirmed officer term, and applying the remaining eight; then by a full reset with pgTAP (2,973 passed). The scratch project (a copy of production) gets them first through the load test's migrate option, then production through CI on `main`.
- **2026-11-05 (Ahmed): the repository is public again and the restore drill and load test stay on the self-hosted runner.** Public repositories get GitHub's runners free, so CI and the migration job on `main` run again; the two manual workflows keep running from Ahmed's machine (faster to Mumbai, and nothing else is changed). Because anyone can open a pull request on a public repository, Settings → Actions → General → "Fork pull request workflows from outside collaborators" must be "Require approval for all outside collaborators", so no workflow from a stranger's pull request reaches the runner without Ahmed's approval (`docs/self-hosted-runner.md`).
- **2026-11-05 (Ahmed): the full load test runs k6 from the self-hosted runner in Pakistan.** Grafana Cloud's free plan caps a test at 100 virtual users; the full run needs about 300 (plus two browser users), and Ahmed won't pay for a plan. The smoke run still goes from Grafana's Mumbai zone. Running from Pakistan matches PRD 10's "TTFB from Pakistan" (`docs/load-test.md`, "Where the runs go from").
- 2026-11-05 — **The proxy no longer signs a student out when the gate check fails.** The runner smoke run (Load test #6) showed students redirected to sign-in after one page: under load `my_gate_state` (or `getUser`) returned an error, the proxy read the missing state as "no profile" and signed the session out, so every later page failed. A failed check now answers 503 "Skilient is busy" with `Retry-After` and the session kept (`isTransientError`, `busyWithCookies` in `lib/supabase/proxy.ts`, log line `proxy.gate_unavailable`); a real refusal (401, no session) still goes to sign-in. k6 now prints the status and redirect path of every failed page.
- 2026-11-05 — **Scheduled jobs made cheaper (`20261115000000_cron_load.sql`).** On the Nano scratch server, scheduled jobs used about 560 s of database time an hour with no users: `feed-stage` recomputed every post of the last 14 days every 5 minutes (6 s a run, 43 s at worst), and nine cron jobs each opened a connection every minute just to see whether a queue had messages. `feed-stage` now recomputes only posts that are new, still `seed`, or whose `post_stats` changed in the last 15 minutes, with a full sweep in the first run of each hour (friendships and config edits). The nine wake jobs are one job, `wake-workers` (`private.wake_workers()`), which raises at the end with the names of any that failed so job-watchdog still alerts. `billing-events` keeps its 10-second schedule (checkout latency). pgTAP `61`.
- 2026-11-05 — **Load test pages go straight to Supabase; only the browsers go through Vercel (Ahmed, option A).** The project is on Vercel Hobby, whose built-in DDoS mitigation challenges every non-browser request from the runner's single address (Load tests #7 and #8: all page requests `403 x-vercel-mitigated`), and custom Bypass rules don't override system mitigations; System Bypass is Pro only. The 298 API users now replay each page's database work (measured per page on the local stack) against Supabase, so the database, Auth and PostgREST carry 300 students; Vercel's rendering, LCP, INP and the transcript PDF are measured by the two browser users. `page_ttfb` becomes `page_data`; the `pdf` scenario moved into the browsers and its 5 users into browse. A run through Vercel follows when the project moves to Pro (Hobby also doesn't allow commercial use).
- 2026-11-05 — **Two-step feed ranking (Ahmed, option 1; `20261115000001_feed_two_step.sql`).** The load test showed the first feed page cost about 2.5–3.5 s in the database for one student: `build_feed` scored every post of the last week (about 5,000) and ran the exploration query once per exploration slot (about 75 times). Step 1 now keeps, cheaply, the viewer's, friends' and followed ventures' posts (newest `score_pool`) plus the newest and the most-discussed (`score_pool / 2` each), or every post when there are no more than `score_pool`; step 2 checks visibility and scores only those, as before. `feed.window.score_pool` defaults to 1,000 and is editable in /ops/config. Exploration posts are drawn at random once per list (same rule). Measured locally: about 0.9 s on friend-heavy test data, about 0.4–0.5 s expected with real friend counts. pgTAP `61`.
- 2026-11-05 — **Nano can't carry the load test (Load test #9).** At 9 virtual users the scratch database (Nano, about 0.5 GB) swapped about 550 MB, memory commitment peaked at 1.87 GB and IOwait reached 85%, so every call ran 50–100 times slower than locally. Disk IO balance stayed at 97%, so it is memory, not the disk budget. Production is also Nano. The full run waits on Ahmed's choice of compute size for the scratch project (and so for launch).
- 2026-11-05 — **Full load test on hold (Ahmed).** The 300-user, 30-minute run waits until the compute size is decided (Nano runs out of memory at about 9 users, Load test #9); the k6 box stays open. Phase 13 continues with PostHog and alerts, ZAP against production and the post-test clean-up. Manual ZAP runs now use the self-hosted runner (GitHub-hosted minutes are used up).
- **2026-11-22 (Ahmed): the backend moves from Supabase to Azure, built as one phase.** Full spec: `docs/azure/prd.md`. Twelve domain services plus `realtime` and `media`, each owning one schema in one Postgres server; TypeScript on Express 5 with ConnectRPC. Floor: $51.34 a month at beta size, above the $50 ceiling and accepted (`web` plus two service containers). Supabase Pro with Vercel Hobby was modelled at $75 a month at beta size and $303 at launch size. Cutover is one maintenance window; Supabase and Vercel stay read-only for 14 days as the way back.
- **2026-11-22 (Ahmed): the eleven decisions behind the PRD.** (1) Identity is our own TypeScript service. (2) Floor is `web` plus two service containers, $51. (3) Default-deny row-level security, one policy per owning service. (4) One socket per visible tab. (5) Existing Azure account with the $5k startup credits; the new-account saving is given up. (6) Database on a private network, which cannot change after creation. (7) `web` on Container Apps. (8) Port `market` and `billing` in this phase; billing ships dormant with no checkout surfaced. (9) Every beta student gets a paid plan free until payment gateways exist. (10) Beta sign-ups get free student pro as a marketing offer. (11) University and recruiter marketing pages stay live and their portals port behind their flags; the faculty portal waits.
- **2026-11-22 (Ahmed): HTTP server is Express 5, not Fastify.** Chosen after a pros-and-cons review. The PRD stack row and the W0 done-when line follow it.
- **2026-11-22 (Ahmed): budget alerts at $40 and $55.** The PRD's $40 alert is kept and a second at $55 is added.
- **2026-11-22 (Ahmed): the teacher portal's SQL moves out of this phase.** About 2,980 lines of the teacher-portal migration come out of the work workstream. Its tables still copy at cutover; that part is my default and Ahmed has not confirmed it.
- **2026-11-22 (default, not yet confirmed): free student pro is a billing grant.** The design assumes the beta offer is an entitlement grant in `billing`, not a price. Checkout stays dormant. Ahmed to confirm.
- **2026-11-22 (open): `realtime` at the floor.** The PRD puts `realtime` in `core-b`, so `core-b` needs external ingress. Alternative is its own container, $6 a month more. Not decided.
- **2026-11-22 (open): how Azure is configured.** No Azure connector is available in this environment. Plan: Bicep in `deploy/`, run from GitHub Actions with a federated credential (my suggestion, not in the PRD; see `docs/azure/setup-checklist.md` section 3). Ahmed does the portal and subscription steps.
- **2026-11-22 (Ahmed): the Supabase-era docs are archived, not deleted.** Moved with `git mv` to `docs/archive/supabase-era/`: the build plan, setup checklist, phase question lists, student-first prompts and questions, hardening plan, performance audit, restore drill and the `code/` map. Active references now point there. `CLAUDE.md` is rewritten for the Azure build. Nothing is committed yet.
- **2026-11-22 (note): PRD prices were not re-fetched.** The Azure price API could not be reopened in this session. Every price in `docs/azure/prd.md` needs checking in the pricing calculator before commit (listed in the setup checklist, section 1).
- **2026-11-22 (Ahmed): `realtime` gets its own container.** Third always-on service container, $6 a month more; `floor_model.py` gives $57.49 a month for the three-container floor (two containers: $51.34). The PRD's floor table and network section still show two containers and the open question; update pending.
- **2026-11-22 (Ahmed): free student pro is an entitlement grant in `billing`, not a price.** Checkout stays dormant.
- **2026-11-22 (Ahmed): teacher-portal tables copy to Azure at cutover.** Only the teacher portal's SQL (about 2,980 lines) waits for a later phase.
- **2026-11-22 (Ahmed): the VAPID key pair is exported from Supabase Vault, not regenerated,** so existing push subscriptions keep working.
- **2026-11-22 (done): PRD floor updated for `realtime`'s own container.** `docs/azure/prd.md` now shows `web` plus three service containers (`core-a`, `core-b`, `realtime`), $57.49 a month, $7.49 over the $50 ceiling. The Network open question is closed (record 12 in the PRD). The launch-size rows in the cost table still use the earlier layout and need recomputing with `floor_model.py`.
- **2026-11-22 (note): Bicep templates in `deploy/` are not compiled.** The Bicep compiler is not installable in the development sandbox (the download is blocked). They are written from the PRD's floor table and need `az bicep build` on a machine that can run it; CI compiles them on pull requests (`.github/workflows/deploy-floor.yml`). The Postgres admin password is a deploy-time prompt, not a GitHub secret, so the first deploy runs from Ahmed's machine (`deploy/README.md`).
- **2026-11-22 (Ahmed): accepts the three-container floor at $57.49 a month,** $7.49 above the $50 ceiling. Recorded in the PRD as record 12.
- **2026-11-22 (done): VAPID pair regenerated; supersedes the "exported, not regenerated" entry above.** The old private key was not in Supabase Vault under its names, and the eight unnamed rows are not P-256 keys (lengths 80 and 40). Zero push subscriptions existed, so no device re-subscribes. New pair generated with `web-push` and stored in Vault as `vapid_public_key`, `vapid_private_key`, `vapid_subject`; `NEXT_PUBLIC_VAPID_PUBLIC_KEY` set in Vercel production and redeployed. Test: `notify-worker` logged two `chat_message` pushes accepted (`outcome: ok`), and the notification reached a phone. The eight unnamed rows stay until cutover, then delete them.

- 2026-11-24 (Ahmed, deviation): the GHCR pull token is a secure deploy parameter (`ghcrToken`) written into each Container App and job's secrets, not Key Vault. This breaks the "secrets live only in Key Vault" rule, chosen over a two-stage deploy. The token is never in the repo; rotate it after the first deploy, and move it to Key Vault when deploys move to GitHub Actions. Review in W16.

## 2026-11-15 — Student UX pass (Ahmed)

One PR: the chat crash, Openings cards, the sidebar's second tier, Your progress, onboarding, the welcome screen and the tour. Where these differ from the PRD or the screen spec, this entry wins.

- **/chat crashed for anyone holding a DM with a deleted account.** `chat_thread_members.user_id` cascades from `auth.users`, so when the other member is deleted (their own request, or the phase 14 portal clean-up) the thread stays with one member and `my_threads()` returned a null title; the thread list threw on it and the whole layout fell into the error page. Fixed in `20261116000000_chat_deleted_member.sql` (the title is never null: "Deleted account"), in `getThreads` and in `initials()`, and such a thread opens read-only. Confirmed in the schema and by pgTAP `62`, and **confirmed in production on 2026-11-16**: the browser console on /chat shows `TypeError: Cannot read properties of null (reading 'trim')`, the crash reproduced locally.
- **`main` had merge-conflict markers in `components/auth/turnstile.tsx`** (commit `e28e377`), which stopped the build. Resolved by keeping the incoming `size: "flexible"` line (Ahmed confirmed this side, 2026-11-16).
- **Openings cards.** The empty card's action sits on its own row and may wrap (a nowrap button beside the text pushed the column wider than the card, and the card clipped it). The grid sizes to its own width with container queries, This week leads as a full-width banner, and the cards follow the sidebar's groups; `cardSpan(index, total)` widens the last card so no row ends with a gap when portals add cards. Order is set in TypeScript (`GRID_ORDER`), not SQL.
- **The sidebar's second tier is one panel with headings** (`NavLevel.group`): Openings is Overview, Build, Join, Grow; Me is You, Proof, Career, Account. Places with two or three levels stay a plain list. Rows show the rail's live counts.
- **Your progress is a column beside the feed** (supersedes PRD 5.25 and screen spec 3.13, "above the feed"). It shows from 1244 px of window (960 px of page after the sidebar); below that a one-line chip above the feed opens the same card in a sheet. A viewport breakpoint, not a container query: `container-type` would make the page the containing block for fixed children. The card is a flat tile, since it isn't pressable.
- **Onboarding keeps its six steps** and shows the profile taking shape beside each one (a column on wide screens, a fold-out strip on phones), with "about n min left", titles that lead with what the student gets, and the skills step listing what GitHub already found. From recaps of Mobbin's study of 1,460 onboarding flows (the video itself could not be fetched): length is not the problem, the time to the first moment of value is. No required field was removed: department, programme, batch and handle are what the gate and the feeds need; everything else was already optional, and the people step was already skippable (it now says so).
- **"You're in" is now "Welcome to Skilient"** at the same route (supersedes PRD 5.27's checklist page; the checklist lives in the progress column). Clouds cover the screen and part on the mark, the wordmark, what Skilient is and what to expect, then "Start the tour". **Spectral is used here**: the welcome joins the belief moments. **It is the one exception to the brief's "no decorative motion"**, like the tier-up's moment of light: it plays once per browser, never loops, is skippable by button, key or tap, and is a still frame under reduced motion. It is a CSS timeline (transform, opacity, clip-path; no filters) so it runs from first paint and without JavaScript. "Skip to Home" records the tour as skipped. Seen-once is `localStorage`, not account state. Settings has "Replay welcome".
- **The tour is a spotlight across pages** (supersedes PRD 5.27's "one coach mark per nav item"): 15 steps on desktop, 14 on phones, through Home, into Openings and Me, ending on Home with "Write your first post", which focuses the composer. `TourStep` gains `path`, `media` and `cta`. The saved step is the index in the declared list. A reload resumes in the same tab from anywhere; a later session resumes only from Home. While it runs, first-visit tips are hidden and Openings is not marked as seen, and the page behind cannot be pressed. People who finished or skipped the old tour are not shown the new one; Settings replays it.
- **Three browser analytics events**: `welcome_viewed`, `welcome_tour_started`, `welcome_skipped` (no personal data; `tour_completed` and `tour_skipped` already come from the database).
- **The tab's welcome and tour flags are kept per account** (`skilient:welcome-seen:<user id>` in `localStorage`; `skilient:tour-active` and `skilient:tour-ended` in `sessionStorage` hold the user id): on a shared computer the next student gets their own welcome and tour and never resumes someone else's.
- **Onboarding copy changed from PRD 5.27's table**: titles lead with the benefit, and the "why" lines drop recruiters and job fairs while those portals are off.
- **A student who was mid-way through the old nine-step tour** resumes at the same index in the new list (so partway through Home's steps). Not migrated: few accounts are in that state, and the tour can be replayed from Settings.
- **2026-11-16, three races the tour's stress run found (four copies in parallel), all fixed in `components/tour/tour-host.tsx` and `lib/tours/active.ts`:**
  - *Resume a step or two back.* The step is saved to the account by a background request, and a reload could arrive before it landed. The tab now also notes its own step (`skilient:tour-active` holds `<user id>:<step>`), and a reload in the same tab resumes from that.
  - *React hydration error 418 after a reload mid-tour.* Floating UI's focus manager inserts a hidden `<span>` right after its reference element. The tour now points at page content as well as the shell, and after a reload that content may not be hydrated yet, so React found a span where the next list item should be. The target is now only the card's position reference (`refs.setPositionReference`), never its focus reference, so nothing is inserted into the page.
  - *A replayed tour restarting itself.* Ending the tour before the router had noticed `?tour=1` was gone started it again. A forced start is now honoured once per appearance of the parameter.
- **2026-11-16, two CI fixes on PR #126.** (1) `supabase/tests/34_ranking_nightly.test.sql` tests 42 and 46 had been a date time bomb since 7 November: the test simulates days in early November, but upholding a rapid-gain flag stamps the adjustment with the real time, and a ranking as of a simulated day counts only adjustments made by then. The test now dates that adjustment to its simulated day; the product is unchanged (real upholds happen in real time). It failed on `main` too, unseen because `main`'s recent runs stopped before pgTAP. (2) `tests/e2e/ventures.spec.ts` matched the sidebar's Requests link by its exact name, which now carries the waiting count ("Requests 1 waiting"); it matches the start of the name instead.

- **2026-11-23, scheduled job alerts.** (1) `uni-stats` had failed every night with "aggregate function calls cannot be nested": four groups in `private.uni_stats_compute` put `count(*)`/`percentile_cont` inside `jsonb_agg` at the same level (plpgsql only plans them at run time, so the migration applied cleanly). Each is now counted in a subquery; output shape unchanged. (2) `job_failed` alerts resolved 15 minutes after the failure whether or not the job recovered, so a nightly failure read as "resolved" every night. The alert now stays open until a later run of the job succeeds (failures over 8 days). (3) `billing-events` (every 10 s) gets an occasional pg_cron `job startup timeout` when worker slots are busy; the next start succeeds, so under (2) it no longer pages. Schedule unchanged. Migration `20261123000000_job_alert_fixes.sql`, pgTAP `63`.
- **2026-11-23, Turnstile never finished (since `e28e377`, 2026-11-15).** `loadScript()` in `components/auth/turnstile.tsx` called `turnstile.ready()`, which throws `TurnstileError` 3857 when `api.js` was loaded async or deferred, and a script injected from JavaScript always is. The load promise never settled, the 15 s timeout showed "The human check couldn't finish", and Retry failed at once, so production refused every Turnstile-gated form (signup, recruiter signup, email-code sign-in, sign-in after failures, Talk to us, university request). The component resolves on `onload` again, as it did before 2026-11-15. No test caught it: CI sets no `TURNSTILE_SITE_KEY`, so the widget never renders there.

## 2026-11-23 — Yearbook removed

- 2026-11-23: Yearbook removed from the product (PRD 5.33, phase 18). Why: owner's decision (Ahmed); reason to be filled in. Kept: report_target enum values (Postgres can't drop them), universities.final_year_batch (graduation), private.department_key (people you may know).
  - `supabase/migrations/20261124000000_remove_yearbook.sql` refuses to run while any yearbook table or the `yearbook-photos` bucket holds rows (production held none on 2026-11-23). `report_snapshot`, `can_report`, `resolve_case` and `overturn_decision` are the pre-yearbook versions again, with the grants the wrappers had; `can_report` refuses `yearbook_page`/`yearbook_note`. Old `/yearbook` URLs 404 (no redirect). pgTAP `64_remove_yearbook`.
  - **`platform_config` rows deleted despite the append-only trigger.** The three `yearbook.*` keys are removed (as asked) with `platform_config_no_update` disabled for that one statement inside the migration; every other key stays append-only.
  - Analytics events `yearbook_signed`/`yearbook_voted` are retired: the migration lists them as `-- retired-event:` lines, which `tests/unit/analytics.test.ts` subtracts from the events old migrations still write.
- **2026-11-24, Back after Finish broke onboarding (Sentry WEB-C).** Finish worked and the welcome screen opened, but Back returned to the wizard from the router's history; pressing Finish or Continue there sent a server action that `proxy.ts` redirected (the account is onboarded), and the action client threw "An unexpected response was received from the server", so the page showed "This page didn't load". Now: `finishOnboarding` redirects with replace, the proxy lets server-action POSTs on `/onboarding/*` through instead of redirecting them, and `begin()` in `lib/actions/onboarding.ts` sends an onboarded account to `/feed`. The same error on `/societies/[slug]/manage` (2026-11-16) is a separate case, not fixed here.

## 2026-11-24 — W0 foundation finished (azure branch)

- **The Next.js app moved, unchanged, to `apps/web`** (git mv, with `supabase/`, `scripts/` and its configs; it still drives the current stack until W13). Root is a pnpm workspace (`apps/*`, `services/*`, `packages/*`, `jobs/*`, `tools/*`). CI, ZAP, load-test and restore-drill jobs run in `apps/web`. `tests/unit/legal-parts.test.ts` reads `../../docs/legal`. The archived `scripts/docs/*` citation tools were not re-pointed (history only).
- **HTTP/2 and HTTP/1.1 on two ports, not one.** h2c (Connect) on `PORT` 8080, the Bicep ingress port with transport http2; Express 5 on `HTTP1_PORT` 8081 for probes, tools and Connect over HTTP/1.1. Why: Node's HTTP/2 server reads the socket natively, so a first-bytes sniff on one port lost the preface (sessions closed with error 2); wrapping every connection in a JS stream would slow every inter-service call. Both ports answer `/livez` and `/readyz`.
- **Service tokens are HS256 with one key per environment** (Key Vault `service-token-key`, optional `service-token-key-previous` for rotation), 60 s, audience = target service. Any holder of the key can name any caller; per-service asymmetric keys are a W16 review item.
- **Call depth header** `x-skilient-depth`: web sends 1, a service calling another sends 2, more is refused (`call_depth_exceeded`).
- **The sample is two services**, `sample` and `sample-relay`, so co-hosting and a container-to-container HTTP/2 call can both be shown from one image. Neither owns data; remove them once a real service covers the same tests.
- **Deferred to the first service that needs them (W1/W3):** event log (outbox), job queue, scheduler, caches, idempotency keys for writes, `jobs/migrate`, Bicep env for `CORE_A_URL`/`CORE_B_URL` on the core containers, `AZURE_CLIENT_ID` for the user-assigned identities, HTTP probes on 8081, publishing the image to GHCR.
- **Local note:** testcontainers' Ryuk cannot reach Docker's socket on this Fedora host; run the Postgres harness with `TESTCONTAINERS_RYUK_DISABLED=true` locally. CI runners need nothing.
- **2026-11-24, `main` CI red after the UX pilot merge (#133).** Typecheck failed on `scripts/ux-pilot/*` (one-off probe scripts, not app code), so `next build` failed and the E2E, Lighthouse jobs failed with it. Gitleaks flagged two false positives: an Azure built-in role id in `deploy/modules/apps.bicep` (on the `azure` branch) and a copy-deck id in `docs/ux-pilot/heuristics/strings.json`. Fix: `scripts/ux-pilot` is excluded from `tsconfig.json` and from ESLint, and both fingerprints are added to `.gitleaksignore`. The pilot scripts stay in the repo; they are not product code and they are not type-checked.

## 2026-11-25 — W1 identity tracking sheet

- **2026-11-25 (Ahmed): W0 is done on its done-when; no sample deploy to Azure before W1.** Reason: the W0 description says "a sample service deployed", but the done-when does not require it, and the done-when is the gate.
- **2026-11-25: CI does not run on pushes to `azure`.** Dispatch it with `gh workflow run ci.yml --ref azure`. Reason: `ci.yml` triggers only on `pull_request`, `workflow_dispatch` and push to `main`.
- **2026-11-25 (Ahmed): the PRD service catalogue sets the identity boundary, not the W1 brief.** Profiles, universities, onboarding, friends and blocks go to `people` (W2), even though `_identity.sql` defines them. Reason: the brief listed profile and onboarding under identity, and the catalogue gives them to `people`; Ahmed chose the catalogue.
- **2026-11-25 (Ahmed): seam functions stay in identity with a note.** The signup gates that read `university_domains` and the signup trigger that writes `profiles` and `onboarding_state` are identity's, and the cross-service read or write is flagged in `docs/azure/identity-function-bins.md`. Reason: they run inside sign-up and sign-in, which identity owns.
- **2026-11-25: open, decide before the W1 port starts: how identity gets signup-gate data and fills people's tables at sign-up.** `validate_signup`, `domain_admits_students` and `email_domain_allowed` read `universities` and `university_domains`, and `handle_new_user` writes `profiles` and `onboarding_state`, all owned by `people`. Options: a call to `people`, a `user.created` event that `people` handles, or a copy of the gate data held by identity. Reason: the boundary decision above puts these tables in `people`, and each option changes W1's contracts, the order of W1 and W2, and whether sign-up is one transaction.
- **2026-11-25: the 17 "Wrapper or plumbing that only existed for Supabase" functions in `docs/azure/identity-function-bins.md` are not ported, and golden tests skip them.** Reason: they exist only because Supabase exposes SQL to the browser (security-invoker `public.*` wrappers over `private.*`, four generated by `pg_temp.expose`). Each passes its arguments straight through, so the golden test of the private function it calls already covers its output.
- **2026-11-25 (Ahmed): seam, signup gate: identity keeps its own copy of the allowed university domains, fed by a `people` event.** This settles the gate-data half of the open item above. Reason: signup is the hot path, and a runtime call to `people` would add latency and a failure mode to every signup.
- **2026-11-25 (Ahmed): seam, profile creation: identity emits `user.created`, and `people` creates the profile from it through an idempotent handler; onboarding handles a missing profile explicitly, and signup does not depend on `people` being up.** This settles the profile half of the open item above. Reason: a signup must not fail or half-finish when `people` is down. Trade-off: a newly added university domain takes a moment to reach the gate; staff add domains rarely, so this is acceptable.
- **2026-11-25 (Ahmed): password hashes are imported from Supabase unchanged, verified with the same algorithm, and rehashed to the new scheme on the user's next successful sign-in. Open: the hash algorithm is unconfirmed; confirm it from the Supabase export before the W1 port.** Reason: the W1 done-when requires "imported hashes verify".
- **2026-11-25 (Ahmed): RLS and `is_staff`: each function's signature stays stable through W1, each table's policy stays with the service that owns the table, and a refusal test for each of the 17 policies that call identity functions is a W1 done-when item.** Reason: RLS cannot cross schemas, so the policies cannot move into identity.
- **2026-11-25 (Ahmed): follow-up, not W1: move staff role checks into JWT claims.** Reason: it removes the policies' dependence on identity's functions, but it changes every staff check, so it waits until W1 is done.
- **2026-11-25 (Ahmed): writes from other services into identity data go through an identity command: `sanction_user`, `lift_sanction_row`, `complete_github_link` and `disconnect_github`; each command keeps the staff-role, two-factor and audit-before-and-after rules, and the ban path gets a golden test and a refusal test.** Reason: banning and ending sessions must stay under identity's rules.
- **2026-11-25 (Ahmed): `hook_before_user_created` is Supabase-only and is removed at cutover.** Reason: it exists only because Supabase Auth runs the signup gate.
- **2026-11-25 (Ahmed): `delete_closed_portal_accounts` is not ported.** Reason: it was a one-off and has already been applied.
- **2026-11-25 (Ahmed): `rate_limit` (`private.rate_limit` and its `public.rate_limit` wrapper): port the current definition and golden-test the port against the Supabase one.** Reason: about 60 functions across most services call it, so its behaviour must not change.
- **2026-11-25 (Ahmed): `set_updated_at` is copied into each service that needs it.** Reason: it is a ten-line trigger used by 21 tables across services, and no service may use another's schema.
- **2026-11-25 (Ahmed): identity owns the seven `require_*` staff-role helpers, and they are kept.** Reason: they check staff roles, which identity owns.
- **2026-11-25 (Ahmed): supersedes the open seam entry above.** Signup gate and profile creation are settled by the entries that follow it.
- **2026-11-25: the identity goldens deviate from the recording plan in three places.** `packages/testing/src/golden.ts` gains `callCurrentStackSql`, `actAs` and `attempt` (Ahmed chose this; the `golden()` file format is unchanged); password change is recorded by a Playwright spec in `apps/web/tests/golden/` against `next dev` on the local stack, and its breached-password refusal is not recorded; the permanent-ban sentinel and the 14-day deletion delay are recorded as explicit checks. Reason: PostgREST cannot reach private functions, triggers or jobs; the password action runs only inside Next; the breached check calls the external Have I Been Pwned API; and `normalise` masks every timestamp.

- **2026-11-25 (Ahmed): auth export rehearsal: users, password hashes and TOTP secrets survive; all 12 triggers on auth.users are lost when only the auth schema is exported.** Reason: the triggers call private and cross-schema functions, so cutover must restore the full database and compare trigger lists against the source before it passes.
- **2026-11-25 (Ahmed): full-database export restores 205 of 206 triggers.** The missing one is cron.job_cache_invalidate, because pg_cron can't be created outside the postgres database. Also not restored by pg_dump: pg_cron jobs and Vault secrets. Reason: the rehearsal moves to the existing restore drill (docs/restore-drill.md, scripts/restore/), which reseeds Vault and cron and runs the verify step.
- **2026-11-25 (Ahmed, Huziafa): password hashes confirmed as bcrypt $2a$, cost 10. Accounts: 4 email-only and 1 email+Google with a hash; 8 Google-only with no password.** Reason: the W1 import keeps the 5 hashes and maps the 8 Google-only accounts to their provider identities. The linked account keeps both. The Google OAuth redirect URI must be updated before cutover.

## 2026-11-25 — W1 identity: platform prerequisites and first port

- **2026-11-25: the `platform` schema's migrations live in `packages/platform/migrations/`, owned by no service; every service role reaches it through the nologin role `svc` (granted with inherit), and each table's policy lets a role see only its own rows (the event log is readable by all).** Reason: prd.md "Layout" gives `platform` to the shared event log and job queue, and `tools/lint` now checks that folder too (advisor plan, step 1).
- **2026-11-25: event consumers read by a (txid, seq) cursor with `txid < pg_snapshot_xmin(pg_current_snapshot())`, not by seq alone.** Reason: a smaller seq can commit after a larger one; this implements prd.md "Events" (closing the slow-commit gap) and is proven by the race test in `packages/testing/test/platform-events.test.ts`.
- **2026-11-25: event payloads hold ids, flags and hashes only, never an email, name or content.** Reason: every service can read every event (`platform.events` read policy).
- **2026-11-25: scheduled jobs use `cron-parser` 5.10.3, evaluated in UTC; a missed slot runs once and is not caught up.** Reason: identity's two schedules (hourly deletion run, daily purge) must behave as pg_cron does today.
- **2026-11-25: `bcryptjs` 3.0.2 verifies imported hashes.** Reason: hashes are imported unchanged and verified with the same algorithm (decision above, confirmed bcrypt $2a$ cost 10); Argon2id rehashing comes with the sign-in handler.
- **2026-11-25: the auth import's writes live in `services/identity/src/store/import.ts`; `tools/cutover` only parses the export and calls it.** Reason: the no-foreign-schema lint rule stays on for `tools/cutover` (switching it off was refused), and identity is the only writer of its schema.
- **2026-11-25: the 17 policy refusal tests are recorded and asserted on the current local stack (golden group `policies`); each owning service replays its tables' policies in its own workstream.** Reason: each table's policy stays with the service that owns it (decision above); W1 proves today's refusals.
- **2026-11-25: golden replays compare by four rules: identity tables under the recorded names, projected to the recorded columns; other services' tables are their owners' half; a typed refusal maps to one SQLSTATE with the same message; an anonymous "permission denied for function X" equals the gate's not_signed_in (this last rule pending Ahmed).** Reason: the goldens name Supabase tables and grants that no longer exist; no recorded golden is changed (`services/identity/test/golden/replay.ts`, `outcome.ts`).
- **2026-11-25: golden defect, pending Ahmed: `signin.json#purge_security_data` records `job_runs.rows = 17`, counted over the whole local stack; the port removes the 5 fixture rows.** Reason: the recording depended on local data; it is reported, not edited, and stays unmatched until Ahmed approves re-recording it with a fixture-only count.
- **2026-11-25: `require_accounts_or_admin`'s coordinator path (session setting `skilient.coordinator_university`) is not ported yet.** Reason: no golden case exercises it, and university seats are market data (seam pending Ahmed, Q1).
- **2026-11-25, pending Ahmed (Q1): where identity gets the gate facts and deletion state.** `my_gate_state`, `email_domain_allowed`, `guard_email_change` and `ops_staff` read portals, live dates, onboarding, profiles and org membership, and `request_account_deletion` writes `profiles.status`: local copies fed by events (as for domains), or a call?
- **2026-11-25, pending Ahmed (Q2): should a repeat of a method that returns a secret (sign-in, refresh, backup codes) refuse with `already_applied` instead of returning the first result?** Reason: storing the reply would store the secret; `withWrite(..., { storeReply: false })` does this meanwhile.
- **2026-11-25, pending Ahmed (Q3): how `web` learns of token revocation: a read-only role on revocation events, `realtime`, or an identity stream?** Reason: services already refuse within a second; web is not wired.
- **2026-11-25, pending Ahmed (Q4): where identity's staff methods write their before-and-after audit rows: `identity.audit_log` plus an event for trust, or a shared `platform` audit table?**
- **2026-11-25, pending Ahmed (Q5): do service-level journey tests mirroring every auth-spec test satisfy W1, with the Playwright auth specs moved to W13's identity slice?** Reason: the Playwright specs need Mailpit, people's onboarding and a web re-point.
- **2026-11-25, pending Ahmed (Q6): who sends sign-up codes, magic links and reset emails: identity through Brevo, or notify through a job; and may identity use a fake mailer until W9?**
- **2026-11-25, pending Ahmed (Q8): event-log retention: purge events every cursor has passed after 30 days?**
- **2026-11-25, pending Ahmed (Q10): Key Vault names for identity: `identity-signing-key-<kid>`, `identity-totp-key`, `identity-refresh-pepper`?**
- **2026-11-25, pending Ahmed (Q11): should a local sign-out end only that device (by session id) instead of bumping the token version?** Reason: prd.md says sign-out bumps the version, which would sign the user out everywhere; today's app distinguishes local, others and global.
- **2026-11-25, pending Ahmed (Q12): should `rate_limit` move to `packages/platform` with a per-role `platform.rate_limit_events`, or each service keep its own copy?** Reason: about 60 functions in other services call it; it now lives in identity's schema.

## 2026-11-25 — W1 identity: Ahmed's answers to the open questions

- **2026-11-25 (Ahmed): Q1, gate facts and deletion state.** Identity keeps event-fed copies of the gate facts (portals flag, university live dates, profile-exists and onboarding-done, recruiters' company domains) and puts the gate flags in the access token; the deletion state (`status`, `delete_after`) moves into identity and `people` reacts to `user.deleted`; `ops_staff` gets names from `people`'s batch method. Reason: the gate state is read on every page load, and deletion is identity's in the PRD.
- **2026-11-25 (Ahmed): Q2, a repeat of a method that returns a secret (sign-in, refresh, create backup codes) refuses with `already_applied` and stores nothing; a user retry sends a new key.** Reason: storing the reply would keep the secret in the clear.
- **2026-11-25 (Ahmed): Q3, web gets no revocation feed.** Services refuse revoked tokens within a second; web refreshes every 10 minutes or on the first refusal, identity refuses the refresh for a revoked session, and web then signs the user out. Reason: keeps web away from the database and free of rules.
- **2026-11-25 (Ahmed): Q4, identity writes before-and-after audit rows to `identity.audit_log` in the same transaction and emits `audit.recorded` (ids only); trust builds the searchable `/ops` view from those events in W10.** Reason: no service writes another's schema, and the audit commits with the change.
- **2026-11-25 (Ahmed): Q5, W1's "pass the existing auth specs" is met by service-level journey tests mirroring every test in `auth.spec.ts` on both transports; the Playwright auth specs move to W13's identity slice.** Reason: they need Mailpit, `people` onboarding (W2) and web pointed at identity (W13).
- **2026-11-25 (Ahmed): Q6, identity sends its own auth emails (codes, magic links, reset, new-device alerts) through Brevo behind a mailer interface, which writes to Mailpit locally and in tests; `notify` keeps product notifications.** Reason: codes and links are secrets that must not travel in the event log, and sign-in must not fail when notify is down.
- **2026-11-25 (Ahmed): Q8, an event is purged once every consumer has passed it and it is 30 days old; applied-event ids are kept 30 days and idempotency rows 24 hours; one daily `platform` job runs the three purges.** Reason: 30 days covers a replay after an incident.
- **2026-11-25 (Ahmed): Q10, Key Vault names `identity-signing-key-<kid>`, `identity-totp-key`, `identity-refresh-pepper`; the signing key is a Key Vault secret and tokens are signed in the service.** Reason: Key Vault's managed keys don't support Ed25519, and signing through Key Vault would add latency to every sign-in.
- **2026-11-25 (Ahmed): Q11, a local sign-out ends only that device (by session id, with a `session.revoked` event); sign-out on other devices, sign-out everywhere, "not me", sanctions and role changes bump the token version.** Reason: today's app makes this distinction; this refines prd.md's identity section (line 440), which is to be updated to say so.
- **2026-11-25 (Ahmed): Q12, `rate_limit` moves to `packages/platform`, with `platform.rate_limit_events` scoped to each service role.** Reason: one implementation for about 60 callers, each service's data private.
- **2026-11-25 (Ahmed): the replay rule is approved: a signed-out caller's recorded "permission denied for function X" matches the new not_signed_in refusal, and nothing else.** Reason: the error came from Supabase grants, which go away.
- **2026-11-25 (Ahmed): re-record `signin.json#purge_security_data` so its row count covers only the fixture rows; the other recorded goldens stay unchanged.** Reason: the recorded 17 depended on what the local database held.

## 2026-11-25 — W1 identity, step 2: contract and wiring

- **2026-11-25: the identity contract is `packages/contracts/proto/skilient/identity/v1/identity.proto` (35 methods: 6 reads marked side-effect-free, 29 commands), each with a `perf/budgets.json` line and a caller list.** Reason: the advisor's step 2; methods not yet built answer Unimplemented rather than succeed.
- **2026-11-25: `ServiceDeps` gains `database()` (the service's own role, opened and closed by the host) and `http.get()` (plain GET routes on the HTTP/1.1 port); the host reads `DB_HOST`/`DB_NAME` with the managed identity's Entra token in Azure, or `DB_URL_<SERVICE>` locally.** Reason: identity is the first service that owns data and serves a non-RPC route (`/.well-known/jwks.json`).
- **2026-11-25: Argon2id runs as WebAssembly (`hash-wasm` 4.12.0, OWASP parameters 19 MiB, t=2, p=1), not as a native module.** Reason: the host is one esbuild bundle in a distroless image, which a native module cannot join; `host.mjs selfcheck` proves it inside the image during `pnpm services:smoke`.
- **2026-11-25: identity signs access tokens in-process with Ed25519 keys read from `identity-signing-key-<kid>` (`IDENTITY_SIGNING_KIDS`, newest first; every listed key is published, the first signs); tokens carry `tv`, `sid` and optional gate flags and live 10 minutes.** Reason: decisions Q1, Q10 and Q11; a rotation adds a key and drops the old one one token lifetime later.
- **2026-11-25: `StaffRolesOf` is a batch read callable by web, trust, work, credentials and market; `SanctionUser`/`LiftSanction` only by trust; `CompleteGithubLink`/`DisconnectGithub` only by work.** Reason: no service-to-service call inside a loop, and writes from other services go through identity commands.

## 2026-11-25 — W1 identity, steps 3 to 11 (built by three parallel agents, integrated)

- **2026-11-25: `user.created` carries ids and flags only (role, university id, provider, visibility, onboarding defaults, status, agreement accepted); people reads the sign-up name through a new batch read `GetSignupDetails` (callers: people only).** Reason: every service can read every event, and `appendEvents` now refuses payload keys that look like personal data or secrets (email, name, phone, password, token, code, secret, ip, content, at any depth).
- **2026-11-25: identity consumes four events into its gate copies through one idempotent consumer `identity.gate-facts`, ignoring any event not produced by its owner: `university.domains_changed` (people), `config.portals_changed` (trust), `profile.gate_changed` (people), `org.member_changed` (market).** Reason: decision Q1; those services emit them from W2, W10 and W11.
- **2026-11-25: at sign-up identity seeds its own `profile_facts` row with the defaults it sends in `user.created`, so the gate is right before people handles the event.** Reason: signup must not depend on people being up.
- **2026-11-25: refusals carry short codes (e.g. personal_email, university_not_on_skilient, google_domain, invalid_code, stale_version, wrong_password, breached_password, rate_limited) and web maps them to today's wording.** Reason: no user-facing text in services; the golden replays map codes back to the recorded wording in the test.
- **2026-11-25: SignUp answers the same for an address that already has an account (no enumeration), and runs the breached-password check that web runs today; SignInWithCode confirms an unconfirmed email; email codes are bound to the account with an HMAC under `identity-refresh-pepper`, 15 minutes, 5 tries.** Reason: parity with Supabase Auth's behaviour, without revealing accounts.
- **2026-11-25: Google sign-in exchanges the code itself (PKCE), verifies the id_token against Google's keys, honours the ticked agreement version (today's trigger ignored it), refuses an existing account whose email no longer fits its role, and requires its redirect URI under IDENTITY_APP_URL; Google identities live in `identity.identities` and the 8 Google-only accounts are imported into it.** Reason: Google sign-in is in scope (decision 2026-11-25, Ahmed and Huziafa).
- **2026-11-25: the email-change guard is ported as a store function (`changeEmail`); identity has no column for a pending address change, so a pending address is checked but not stored.** Reason: no contract method changes email yet; the guard and its goldens are ready for one.
- **2026-11-25: up to 5 verified authenticators per account (parity with today's MFA actions) and at most one unverified; the 0001 index allowing one verified factor is dropped by 0004.** Reason: Supabase allowed several factors; an import with more than one would otherwise fail.
- **2026-11-25: TOTP secrets are AES-256-GCM encrypted under `identity-totp-key` with the factor id bound in; codes are RFC 6238 (SHA-1, 6 digits, 30 s, one step either side) with replay protection by step; only verified TOTP factors are imported, and a secret that is not base32 stops the import.** Reason: decisions Q10 and the export rehearsal.
- **2026-11-25: two-factor events: `user.two_factor_changed` {on, reason} when it turns on or off, `user.mfa_reset` {reset_at} for a staff reset.** Reason: other services learn of the change without reading identity's tables.
- **2026-11-25: DeleteBackupCodes needs a two-factor session while an authenticator is on (today only a signed-in user); VerifyTotp with no factor id checks every verified authenticator; backup codes keep today's alphabet and format without its modulo bias.** Reason: tighter where it costs nothing; parity elsewhere.
- **2026-11-25: password reset links are stored hashed, single use, 1 hour, rate limited per email hash (3 an hour, also for unknown addresses); RequestPasswordReset takes no captcha and no network limit (the contract carries no IP hash), as today; ResetPassword confirms the email as Supabase's recovery link did; ChangePassword and ResetPassword end every other session, bump the token version and return a fresh session.** Reason: decisions Q2 and Q11.
- **2026-11-25: when trust or work calls identity, the acting user is the one in the forwarded token; identity reloads that person's staff roles from its own table and checks role and two-factor level with today's messages.** Reason: writes from other services go through identity commands with identity's rules.
- **2026-11-25: identity keeps `identity.sanction_marks` (keyed by trust's sanction id) to enforce one restriction at a time and to know whether lifting a ban leaves another in force; it writes its own audit row for its half of a sanction, so W10 must not audit the same half twice.** Reason: decision Q4 and the ban-path decision.
- **2026-11-25: `identity.users.status` holds only active or deleting (graduate stays with people, which restores it on `user.deletion_cancelled`); deletion emits `user.deletion_requested`, `user.deletion_cancelled` and `user.deleted`, and a daily check logs services that have not confirmed a deletion within 24 hours (counts only, never user ids).** Reason: decision Q1 (deletion state in identity).
- **2026-11-25: granting or revoking a staff role, an MFA reset, a suspension and a ban bump the target's token version and end their sessions where today's SQL ended them.** Reason: decision Q11.
- **2026-11-25: `OpsStaffResponse.Member` gains `name`, from people's batch method (a `PeopleNames` port; empty until people exists in W2).** Reason: the staff list is ordered and shown by name today.
- **2026-11-25: identity's test files run at most 3 at a time.** Reason: each starts its own Postgres and hashes passwords, and more at once starved the 2 s call deadline on a laptop; this is test load, not a service budget.
- **2026-11-25: `appendEvents` refuses any payload key that looks like personal data or a secret (email, name, phone, password, token, code, secret, ip, address, content, body, message, text, otp, also as the last word of a key such as `user_email`), at any depth.** Reason: every service can read every event (step 12 of the W1 plan).
- **2026-11-25: the platform purge runs as `host.mjs platform-purge` with the migration admin (PLATFORM_ADMIN_DB_URL locally; DB_HOST, DB_NAME and DB_ADMIN_USER with the managed identity in Azure), and also removes rate-limit hits older than a day; an event a registered consumer has not passed is kept even past 30 days.** Reason: decisions Q8 and Q12; it spans every service's rows, which no service role can touch.
- **2026-11-25: `rate_limit` now lives in `packages/platform` with `platform.rate_limit_events` (owner = the calling role, forced RLS); identity's `rate_limit_events` table is dropped by its migration 0006; the advisory lock key includes the role, so the same key in two services is two limits.** Reason: decision Q12; the identity goldens still match with the recorded table mapped to the platform one.
- **2026-11-25: service-level journeys mirroring the auth, portals, deletion and marketing specs live in `services/identity/test/journeys` (21 per transport) and run with `pnpm test:contract`; purely web parts are `it.todo` for W13.** Reason: decision Q5.
- **2026-11-25: identity's code emails carry the code in the subject, as the Supabase templates do, and the sign-up email also carries a confirmation link with the same code (web confirms it with VerifyEmail).** Reason: the auth specs read the code from the subject and confirm from the link.
- **2026-11-25: the journeys seed the personal-email list and the published agreement version directly (no event feeds them yet); every other gate fact arrives through its owner's events; a pending deletion's date is moved back with one update to stand in for the 14 days.** Reason: no owner publishes those two yet.
- **2026-11-25: deleting an account bumps its token version before the row goes, so every service refuses its tokens within a second.** Reason: otherwise a deleted account's access token works until it expires (up to 10 minutes).
- **2026-11-25: the contract gains `ListSecurityEvents` (newest 20, no IP hashes) and `ListAuthenticators` (verified only, never secrets), both web-only reads.** Reason: Settings → Security shows both today and W13 needs them.
- **2026-11-25, pending Ahmed: a sign-up for an address that already has an account gets the same answer as a new one (no enumeration), so web can no longer say "This email is already registered. Sign in instead."** Reason: telling which addresses have accounts lets anyone list students; the alternative is to keep today's message and accept that.
- **2026-11-25 (Ahmed): a sign-up for an address that already has a confirmed account is refused with `already_registered`, and web keeps today's message "This email is already registered. Sign in instead."; an unconfirmed address gets a fresh code, as Supabase resent the confirmation.** Reason: Ahmed chose today's wording over hiding which addresses have accounts; this supersedes the pending entry above.

## 2026-11-25 — W2 people

- **2026-11-25 (advisor, following decision Q1): the page shell's counts and checklist facts that other services own are an event-fed copy in people.** `badge.count_changed {user_id, key, count}` carries absolute counts (last by event order wins) and `milestone.reached` / `milestone.cleared {user_id, key}` carry facts; each key has one owning producer role and anything else is ignored (as identity's gate copies do); unknown keys read 0/false until their owner exists; `next_best_action` and `getting_started` are computed in people's domain code from the copied facts; the copy is updated on NOTIFY. Reason: "one DB trip per read" and "at most 3 calls per page"; Ahmed approved the same pattern for identity's gate facts.
- **2026-11-25 (advisor): `createConsumer` gains an optional `prepare(events)` hook, run once per batch before the per-event loop, its result passed to `handle` as a third argument; it must not write, and a failure rolls the batch back for the next wake.** Reason: people's `user.created` handler reads names through identity's GetSignupDetails batch read, and a call per event would be a call inside a loop.
- **2026-11-25 (advisor): "privacy specs" in the W2 done-when means the privacy centre settings people owns (profile visibility, recruiter visibility, leaderboard opt-out, chat read receipts, blocked list): each is stored by people and enforced by people's reads.** Journeys mirror every test in `friends.spec.ts` and `onboarding.spec.ts` and the people parts of `student-portal.spec.ts` (shell, tour, tips, deletion cooling-off and cancel, graduate status); the leaderboard opt-out journey checks only that people records and emits it (ranking output is W6). Feedback (trust), graduate posting (content) and avatar files (media) are `it.todo` for their workstreams. Reason: no spec file is named "privacy".
- **2026-11-25 (advisor): people owns the whole profile row and every privacy setting; read receipts, leaderboard opt-out, visibility, recruiter visibility and the onboarding step-5 fields are people commands; `save_recruiter_prefs`/`my_recruiter_prefs` stay market's (W11).** `profile.updated` v1 carries ids, enums and flags only (never `city`, names, usernames or bio); people keeps emitting `profile.gate_changed` exactly as identity's `gate-copies.ts` expects. Identity owns active/deleting; people owns graduate and mirrors deletion from `user.deletion_requested`/`user.deletion_cancelled`. Reason: the catalogue gives privacy settings to people; one page (Settings → Privacy) sets them.
- **2026-11-25 (advisor): departments and programmes are people's tables, and their edit commands are people methods callable only by market,** which checks the university seat (W11) before calling; people trusts the gate's caller check and the forwarded user. Reason: the catalogue gives departments to people; seats are market's.
- **2026-11-25 (advisor): university requests, live dates, domains, final-year batches and the HEC sync are people's; staff methods check role and two-factor through one identity StaffRolesOf call per request and write audit rows before and after to `people.audit_log` with an `audit.recorded` event (ids only); the anonymous request flow uses the platform `rateLimit`, and requester emails never enter an event.** Reason: they write people's tables and feed identity's gate copy (`university.domains_changed`).
- **2026-11-25 (advisor): `graduate_rollover` is a people schedule on the platform scheduler that emits `profile.updated` and `profile.gate_changed`.** `landing_stats` is not W2 (owner pending Ahmed).
- **2026-11-25 (advisor): extensions live in a shared `extensions` schema created by `packages/platform/migrations/0003_extensions.sql` (pg_trgm, unaccent, btree_gin, pgcrypto), usable by every service role through `svc`; `deploy/modules/data.bicep` allow-lists them with pg_stat_statements.** Reason: an extension lives in one schema per database, and people search needs pg_trgm; pg_stat_statements also needs `shared_preload_libraries` and a restart (Bicep not yet compiled or deployed).
- **2026-11-25 (advisor): people asks identity whether domains are personal through a new batch read `CheckEmailDomains` (callers: people only, ≤50 domains, one DB trip), once per request from RequestUniversity and OpsAddUniDomain.** Reason: `personal_email_domains` is identity's table; these are rare anonymous or staff paths, so one call beats a new event and copy.
- **2026-11-25 (W1 follow-up closed in W2): identity's `personal_email_domains` gets a cutover import (`importPersonalDomains` in `services/identity/src/store/import.ts`, parser in `tools/cutover`).** Reason: only tests seeded it, so production would have had an empty list.
- **2026-11-25 (Ahmed): landing_stats belongs to market (W11), as an event-fed read model for the marketing pages.** Reason: it combines several services' data for a public page.
- **2026-11-25 (advisor): three more event-fed copies in people, each with an allow-list of keys per producing role and a zod schema per key (anything else is logged and dropped): `skill.changed {user_id, skill_id, skill_label, level}` from work for people search; `group.member_changed {kind, group_id, user_id, member}` (ids only) from work and community for people-you-may-know, whose "In X with you" text comes from one batch label read per owner per request; structured facts `fact.value_changed {user_id, key, value}` (`tier.next`, `tier.points`, `paths.next`) from ranking and work for the next best action and the checklist.** Rule: a `*_label` field may only carry catalogue text staff curate (skills, paths, tiers); anything a user typed travels as an id and is resolved through its owner's batch read. Reason: decision Q1's pattern; venture titles and society names are user-written.
- **2026-11-25 (advisor): identity's GetSignupDetails also returns `email_domain`, and identity's `changeEmail` appends `user.email_domain_changed {user_id, email_domain}`; people stores the domain on the profile and answers the onboarding university list and SetMyUniversity alone; the W14 import computes it from auth.users.** Reason: set_my_university checks the student's email domain, which only identity holds; a domain is not personal data.
- **2026-11-25, pending Ahmed: people_you_may_know's `limit` never cut the list today (it sat on the one-row `jsonb_agg` query), so the port keeps that: every suggestion from the top 200 is returned.** Reason: the golden (search.json#people_you_may_know, ali_limit_1) records it; fixing it is a behaviour change. Ahmed: keep parity, or apply the limit (1-30, default 8) and re-record that case?
- **2026-11-25: people's golden replays drop two kinds of recorded rows with a stated owner: `public.notifications` (notify's, carried by `friend_request.changed`, W9) and the university-seat refusals in onboarding.json#departments (market's `require_uni`, W11); direct table writes the app made under RLS that no contract method can express (another user's row, a column outside the grants, a blocked user's insert) are matched as "no path" with the recorded refusal.** Reason: identity's replay rules (decision 2026-11-25), applied to people's halves.
- **2026-11-25: the graduation rule's date (1 September, Asia/Karachi) is a constant in people (`src/domain/graduation.ts`) until trust's config publishes `config.changed` (W10).** Reason: the rule lives in trust's `platform_config` today (`graduates.rule` = {month 9, day 1}) and no service may read another's schema.
- **2026-11-25 (test-only): identity's contract world hashes each distinct fixture password once per test file (`cachedHash` in `services/identity/test/contract/world.ts`).** Reason: the sessions test "Settings → Security reads" missed the 2 s call deadline under parallel load because suites hashed the same Argon2id password hundreds of times; the deadline is the PRD rule and stays, and the stored hash is as real as a fresh one. people's test world creates accounts through the same helper.
- **2026-11-25: people's API refuses a signed-out caller on every list and read that the current stack refused through its grants (my_friends, my_blocks, my_mutes, friendship_state, my_chat_settings), and `can_view_profile` with no caller passes only global profiles, as the SQL did.** Reason: golden parity (friends.json, profiles.json); every method that shows a profile requires sign-in first anyway.
- **2026-11-25: people's tables drop today's `profiles_public_card` (its card and search columns live on `people.profiles`), universities' claim, owner, slug-change and billing columns (the university portal's, market W11), and `onboarding_state`'s foreign key to auth.users (it references people.profiles).** Reason: the card table existed only to hide columns from RLS readers; the portal columns are market's data.
- **2026-11-25 (advisor, W2 Q10): the active restriction travels in the access token (`rst: {kind, until}` from identity.sanction_marks); LiftSanction bumps the token version so the claim clears at the next refresh; the platform parses it into `User.restriction` and `refuseIfRestricted(user)` refuses with today's wording; people calls it wherever `refuse_if_restricted` sat on a people table.** Reason: prd.md puts restriction flags in the session token, and every later workstream needs the same check without a call.
- **2026-11-25: shell.json#learn was recorded with each UI value passed as a postgres.js parameter cast to jsonb, which postgres.js JSON-encodes, so the stack stored the JSON text of the recorder's string; the replay passes people exactly that input rather than re-recording.** Reason: the recorded behaviour (store the given JSON value, refuse over 100 characters) is unchanged; only the recorder's input encoding differs.
- **2026-11-25: identity's OpsStaff reads names from people's `ProfileCards` (one call per request, depth 2), falling back to no names (sorted by email) if people cannot answer.** Reason: the W1 `PeopleNames` port was waiting for W2; the staff page must not fail when people is down.
- **2026-11-25: the people contract is `skilient.people.v1.PeopleService` (59 methods: 22 reads, 37 commands), each with a budget line; GetProfile, SearchPeople and UsernameAvailable are commands (they count toward rate limits: 300 profiles a day, 60 searches a minute, 120 username checks an hour), so they carry idempotency keys and may take more than one database trip.** Reason: the budgets rule "one database trip per read" applies to side-effect-free methods; the limits are today's (web applied the profile one, SQL the others).
- **2026-11-25: people's refusals carry short reason codes; `services/people/src/refusals.ts` lists each with its kind, today's wording (for web, W13) and the SQLSTATE the current stack raised (for the golden replays).** Reason: identity's convention (no user-facing text in services) and one table for both uses.
- **2026-11-25: the onboarding wizard's rules moved from web into people (each step saves its slice and moves the saved step forward, never back); a step after Finish is refused with `already_onboarded`.** Reason: CLAUDE.md, "No business rule in apps/web".
- **2026-11-25: people publishes `friend_request.changed`, `mute.changed`, `profile.image_replaced`, `onboarding.advanced`, `onboarding.completed` and `tour.ended` besides the catalogue's `profile.updated`, `friendship.changed` and `block.changed`.** Reason: each replaces a trigger another service owns today (notify_friend_requests, the feed's mute filter, avatar_cleanup, the analytics triggers).
- **2026-11-25: W2 people finished on its done-when (status in `docs/azure/people-status.md`).** Shell budget met (one trip, p95 under 30 ms on both transports); friends, onboarding, student-portal (people's parts) and privacy-centre journeys pass on both transports; 24/24 people goldens and identity's people halves match. Pending Ahmed: people_you_may_know's limit (parity kept), and committing the work so CI can run.
- **2026-11-25 (Ahmed): people_you_may_know applies its limit (default 8, at least 1, at most 30), as today's SQL intended; the golden case `search.json#people_you_may_know` was re-recorded with that limit applied to the old function's output (only `ali_limit_1` and `ali_limit_0` changed).** Reason: the page shows a handful of suggestions; sending up to 200 wasted the reply and the budget. Supersedes the pending entry above.
- **2026-11-25: people's shell budget test runs after the other people test projects, not alongside them.** Reason: it measures p95 latency and failed only when other test files were loading the CPU; on its own it passes.
- **2026-11-26: people's GetProfile, SearchPeople and UsernameAvailable keep no reply under their idempotency key (`countedRead`, `storeReply: false`).** Reason: they go through `withWrite` only for their rate limit, and a stored reply would keep profile and search data in `platform.idempotency` for 24 hours; a repeated key is refused with `already_applied`, as for identity's secret-returning methods. Contract test in `people.test.ts`.
- **2026-11-26: every event has a line in `packages/contracts/events.json` (producers, consumers, payload), and each service declares what it publishes and handles in `src/events.ts`.** Reason: identity's gate copies and people's shell copies wait on events from services not yet built; `tools/lint/test/events.test.ts` now fails if a service lands without an event it owes, handles one it isn't listed for, or writes a `type:` literal it hasn't declared, so nothing can be forgotten. `config.changed` for the graduation rule (trust, W10) is not in the registry yet: people does not read it today.
- **2026-11-26: the cutover import for people and for existing sanctions is built now with fixture tests (W14 obligations).** People's `src/store/import.ts` writes universities (with domains, departments, programmes) and profiles with onboarding state, ids kept, `email_domain` from the auth.users emails, and sends `university.domains_changed` and `profile.updated` + `profile.gate_changed` for new rows only; identity's `importSanctionMarks` keeps user warn, suspend and ban rows and reports rows whose account is missing. Order: identity's users first, because identity keeps profile facts only for accounts it knows. Parsers in `tools/cutover`; no network, no production data.
- **2026-11-26: the parts of the specs no service journey can check are `it.todo` naming the owing workstream, listed in `docs/azure/journey-handoff.md` (generated by `tools/lint/src/journey-todos.mjs`; a lint test fails if the list misses one or an item names no workstream).** The "university request sent once" to-do was people's, not web's: it is now a people contract test, and the to-do keeps only the landing field's wording (W13).
- **2026-11-26 (W3): content owns posts, media paths, post RSVPs, polls, comments, hides, link previews, the micro-survey, views, stats, feed sessions and the announcement-target rows; venture-update media and `followed_venture_updates` move to work (W5) with venture updates; `share_targets`, `undo_share` and the chat half of `share_post` move to messaging (W4), which asks content's `VisiblePosts` batch read whether the sharer may see the post.** Reason: each row lives with the service that writes it; sharing writes a chat message.
- **2026-11-26 (W3): content keeps event-fed copies (members, friendships, blocks, mutes, group members with role, ventures, venture follows, skills, societies, university seats, entitlements, config) and reads names through people's `ProfileCards`, one call per page.** New events, each in `packages/contracts/events.json` with its owing workstream: `venture.updated`, `venture.follow_changed`, `venture.completed` (work W5), `society.status_changed` (community W7), `university_seat.changed`, `university_hide.changed` (market W11), `entitlement.changed` (billing W12), `config.changed`, `content.removed`, `content.restored`, `post.reports_changed` (trust W10); content publishes `post.created`, `post.removed`, `comment.created`, `survey.answered`. `group.member_changed` gains an optional `role` (societies). Reason: the PRD's local-copy table; the feed and visibility checks cost no call.
- **2026-11-26 (W3): people's `profile.updated` carries `department_hash` (sha256 of the department text).** Reason: the feed's same-programme and seed-audience rules compare department text exactly; a hash keeps the text out of events.
- **2026-11-26 (W3): the feed's candidate pool is held in memory per audience for 60 s (`CONTENT_FEED_POOL_MS`) and dropped on this replica when a post is created or deleted; per-reader scoring is TypeScript over one reader query.** A new post by someone else reaches another replica's readers within 60 s. Reason: PRD "Hot paths"; the first page costs 3 database trips, the next 2.
- **2026-11-26 (W3): FeedPage claims no idempotency key; its only write is the reader's session list (a cache), written with the prune in one statement.** Reason: a repeated call is harmless and the key's claim and reply cost two trips on the hottest read.
- **2026-11-26 (W3): until media records files (W9), an uploaded image is checked against the poster's own folder only, not for the object's existence; until work and community serve their batch reads (W5, W7), cards carry no venture or society block and invite posts are refused (no venture copy).** Reason: the owners are later workstreams; the ports (`deps.ts`) are where they plug in.
- **2026-11-26 (W3): a university announcement's reach no longer matches a faculty member's free-text department against the target departments (teacher_profiles).** Reason: the faculty portal waits (decision 11, 2026-11-22); students and university staff reach as today.
- **2026-11-26 (W3): content's reads (PostCards, ListPosts, PostComments, PinnedAnnouncement, PostInsights, FeedPage) refuse a caller with no user, as the stack's grants did; ListPosts returns created_at as the exact text (microseconds) so it works as the next cursor.** Reason: goldens; postgres.js turns timestamp parameters into JavaScript dates and drops microseconds, so cursors are passed as text.
- **2026-11-26 (W3, test-only): the feed budget test seeds 300 students' week into content's schema and runs `vacuum analyze` as the admin; it times each call one at a time on both transports.** Reason: the service role cannot analyze tables it does not own (without statistics the first pool query took 15 s); the test database gives a service 2 connections, so concurrent calls measure queueing, and load at 30, 100 and 300 users is W15's k6 run.
- **2026-11-26 (W3): share.json (recorded) is replayed by messaging in W4; W3 replays the other 24 content cases.** Reason: every refusal in it after the first is a chat-side check.
- **2026-11-26 (W4): messaging owns threads, members, messages, reactions, pins and read marks, chat search and the chat half of sharing (`share_targets`, `share_post` through content's `VisiblePosts`, `undo_share`); contact DMs and fair calls (market, W11) open and close threads through market-only methods (`OpenContactThread`, `CloseThread`).** Reason: each row lives with the service that writes it.
- **2026-11-26 (W4): realtime is a host service with a WebSocket on the HTTP/1.1 port (`GET /realtime`, upgraded); the platform gained `deps.http.upgrade(path, handler)` and `deps.users` (the host's token verifier).** The protocol is in `realtime.proto`'s header; topics are `user:` (self only), `thread:` (messaging's `CanListen`), `feed:` (content's `CanListenFeed`; the Global Feed is the all-zero id) and `event:` (refused until community answers, W7); permission answers are cached 60 s. Realtime's database role only LISTENs. Reason: PRD "Realtime"; the container keeps one port pair. The Bicep for the `realtime` container must route its external ingress to the HTTP/1.1 port (W0's deploy is not compiled yet).
- **2026-11-26 (W4): a live message is a NOTIFY on channel `realtime` carrying the message itself (`publishRealtime` in packages/platform), with `hidden_from`: thread members blocked with the sender, whose sockets realtime skips; a payload over 7,600 bytes is sent as a reference (`{too_large, id}`) the page fetches.** Reason: one NOTIFY per thread reaches every replica; NOTIFY payloads stop at 8,000 bytes and messages may be 10,000 characters.
- **2026-11-26 (W4): the new-posts pill listens on `feed:{university or global}`: content NOTIFYs each new post; the Friends badge is live: people NOTIFYs `user:{id}` with the pending-request count on every request change; the chat badge is messaging's NOTIFY to each recipient plus `badge.count_changed` for people's shell copy.** Reason: the W4 hand-off to-dos (new-posts pill, live Friends badge) and the 500 ms badge target.
- **2026-11-26 (W4): messaging publishes `message.sent` (recipients: not muted, not blocked), `message.deleted` (an undone share's notices, deleted media), `thread.read` (notify marks the thread's chat notices read, as `mark_thread_read` did); work owes `conversation.allowed` for DMs an accepted application or a skill swap opens (W5).** Reason: notify's table is notify's (W9); payloads carry ids only, so notify reads excerpts back from messaging.
- **2026-11-26 (W4): content gained `LinkPreviews`, `QueueLinkPreviews` (callers: messaging) and `CanListenFeed` (realtime).** Reason: a chat message's link preview is content's cache, as today's shared `link_previews` table was.
- **2026-11-26 (W4): until market serves organisation names (W11), a contact DM is titled with the person's name only; until media records chat images (W9), an image is checked against the thread's folder (the replay passes the recorded upload fact); until work serves venture titles (W5), a team chat is titled "Venture chat".** Reason: those facts are other services'; the ports in `services/messaging/src/deps.ts` are where they plug in.
- **2026-11-26 (W4): the two-replica test runs two hosts on one database and one set of service keys: host A serves identity, people, content, messaging and realtime; host B only realtime, with its own login role, asking messaging over HTTP/2.** Reason: it is what two containers do; every socket got each of 60 messages once.
- **2026-11-26 (W4): the staff-removal events are `moderation.removed` and `moderation.restored` (trust, W10), not `content.removed`/`content.restored` as logged for W3.** Reason: "content." reads as content's schema to the no-foreign-schema lint in every other service that handles it (messaging); the rule stays as it is.
- **2026-11-26 (W5): work owns ventures (roles, questions, members, applications and their messages, invites, follows, updates and their images, deliverables, completions), the contribution log, the GitHub connection and evidence, skills and levels, endorsements, credentials, code checks, paths, proof tasks and skill swaps; the faculty portal's branches (teacher visibility, supervisor confirmations, teacher endorsements and grading) wait with the portal.** Reason: PRD service catalogue; the faculty portal is deferred (2026-11-22).
- **2026-11-26 (W5): a student's GitHub tokens are stored in work sealed with AES-256-GCM under the Key Vault secret `work-github-token-key` (the user id bound as additional data), as identity seals TOTP secrets; the ticket hop of the github-link Edge Function goes: the signed-in student calls `ConnectGithub(code, installation_id)` once, which exchanges the code and binds the account.** Reason: Supabase Vault is gone; one key in Key Vault, not a secret per student; the user is the token's.
- **2026-11-26 (W5): the github-worker Edge Function is the `harvest` job: one platform job of kind `github` per stage (discover, classify, harvest, extract, code_check, prs, pr, webhook, revoke); GitHub webhooks are verified by web (W13) and stored once through `RecordGithubWebhook`. Unsharing a repository cascades to its commits and evidence, as today.** Reason: PRD "Jobs"; the job table replaces pgmq.
- **2026-11-26 (W5): work publishes `skill.changed` (level 0 when a skill drops), `endorsement.given`/`endorsement.hidden`, `credential.changed`, `code_check.changed`, `task.completed`, `task_review.changed`, `swap.changed`, `swap.closed`, `swap.flagged`, `application.changed`, `venture.invite_changed`, the shell facts (counts `ventures.applications`, `ventures.invites`, `todo.confirm`, `todo.endorse`; milestones `venture.member`, `contribution.logged`, `endorsement.received`, `github.connected`, `skills.l2`; the fact `paths.next`) and `audit.recorded` for its staff actions.** Reason: the notices, Record entries, ranking facts and shell badges other services own read these (ids and catalogue labels only).
- **2026-11-26 (W5): facts other services own that work's rules read wait for their events: ranking tiers (`work.ranking_tiers`, W6; until then every path is a starter path), ranking's ring flags and trust's sanctions in the peer-review check (W6, W10; until then not applied), competition awards (`work.competition_awards`, W11), a credential file's facts (media, W9; until then the path's folder and extension).** Reason: no service reads another's tables; the copies fill when those workstreams publish.
- **2026-11-26 (W5): work's settings live in `work.config`; `credentials.limits` is stored as `credential.limits`.** Reason: the migration lint reads "credentials." as the credentials service's schema.
- **2026-11-26 (W5): refusals whose wording carries a value ("you already endorsed them for %", "you can follow up to % paths") send the values in `x-refusal-values` (catalogue names or limits only); the golden replays fill them in.** Reason: today's wording, without user content in a reason.
- **2026-11-26 (W5): venture pages and lists return user and university ids; names come from people (web, W13). Content's invite and Shipped cards read work's `VentureCards` and resolve team names in content's own people call; messaging titles team chats from `VentureTitles`. A skill swap no longer stores the DM's thread: accepting publishes `conversation.allowed` {reason swap} and messaging opens the DM on demand.** Reason: call depth two; thread ids are messaging's.
- **2026-11-26 (W5, Ahmed): students reconnect GitHub after the cutover; no token leaves Supabase Vault.** The import brings each GitHub account as revoked (`revoked_at` set, no tokens), with its repositories, commits, evidence and levels, so nothing a student earned is lost; the GitHub settings card shows Reconnect, and connecting the same GitHub account clears the revocation and starts a sync (`completeLink`). Reason: no secrets exported from Vault.
- **2026-11-26 (deploy): `deployApps=false` deploys the floor without containers; containers get `DB_HOST`/`DB_NAME`.** No images are pushed to GHCR yet (only the services image has a Dockerfile), so the switch lets Key Vault, the database and the rest exist first, for secrets. The Bicep set `POSTGRES_HOST`, which the host never reads (`packages/host/src/boot.ts` reads `DB_HOST` and `DB_NAME`); now it sets those, `DB_NAME=skilient`. GitHub App ids are deploy parameters (`githubAppId`, `githubClientId`, `githubAppSlug`), added to containers only when set, because with them set work needs its Key Vault secrets at startup.
- **2026-11-26 (deploy): the database's storage is set to classic Premium SSD (`Premium_LRS`, P4, 32 GB).** The first foundation deploy failed with `SkuNotAvailable` on B1ms; the portal states Burstable is not supported with Premium SSD v2, and the Bicep left the storage type unset. The PRD's sizing already assumed Premium SSD. With Premium SSD the portal offers Standard_B1ms in Central India, but the second deploy still failed with SkuNotAvailable, so storage was not the whole cause. `az vm list-skus` shows Standard_B1ms `NotAvailableForSubscription` in Central India, region-wide and in zones 1 to 3: a block on this subscription, so pinning a zone (`pgZone`, kept as an option) cannot help.
- **2026-11-26 (deploy, Ahmed): the Azure region is UAE North, not Central India.** Measured from Pakistan: traffic enters Microsoft's network in the UAE after about 65 ms and reaches Central India after about 200 to 220 ms; UAE North offers every resource the floor uses; B1ms is $0.0200 an hour there against $0.0245 (Container Apps the same). The empty Central India foundation is deleted and redeployed in UAE North once the subscription's B1ms block (also present in UAE North) is lifted. The PRD's cost tables are not re-run (about $3.30 a month lower). Supersedes "Central India" in the PRD and setup checklist.
- **2026-11-26 (deploy): `deployDatabase=false` deploys the foundation without the PostgreSQL server.** The sponsored subscription's B1ms block (support request pending, UAE North) would fail the whole deploy; with the switch, network, monitoring, Key Vault and storage exist now and secrets can be loaded. The containers require the database, so `deployApps` only takes effect with it. `pgAdminPassword` now defaults to empty (only needed with the database).
- **2026-11-27 (W6): ranking scores only from its own schema; every fact arrives as an event-fed copy.** New work events `contribution.logged`, `contribution.confirmed`, `pull_request.recorded`; `venture.completed` carries the completion work froze (`completion`), `skill.changed` the catalogue `category`, `credential.changed` `expires_on`/`recognised`/`created_at`, content's `survey.answered` the answer `weight`. Reason: the W6 done-when ("from its own schema") and the PRD's "Nightly scoring reads only its own schema"; adding fields keeps every existing consumer working.
- **2026-11-27 (W6): a copied fact's time is its event's time when the payload has none** (a join request's creation and decision, a post's creation, a survey answer). Reason: the owner writes the event in the same transaction as the row; the cutover import (W14) loads the old times directly.
- **2026-11-27 (W6): Record (W8), society (W7) and case (W10) facts are declared now and tested as fed events:** `record.sealed` (entry, kind, issuer, dates, `evidence {role, place, entrants, minutes}`), `record.revoked {status revoked|superseded}`, `society.status_changed` gains `verified_at`, new `case.resolved {case_id, owner_id, severity}` and `case.overturned {case_id}`, and ranking reads `config.changed` for `ranking.formula`, `feed.score` and `teacher.limits`. Reason: those services are not built; their obligations are now in `events.json`.
- **2026-11-27 (W6): ranking publishes `tier.changed`, `ranking.published`, `ranking_flag.changed` and `fact.value_changed {tier.next, tier.points}`, only when a value changed (`ranking.published` table).** Work keeps `work.ranking_tiers` and a new `work.ranking_flags` (open or upheld ring and swap flags) for the proof-task peer check. `milestone.reached`/`cleared` no longer list ranking as a producer: no milestone key is ranking's. Reason: what other services wait on, without republishing every student every night.
- **2026-11-27 (W6): the board's department filter matches people's `department_hash`; `LeaderboardFilters` returns hashes, not texts.** Reason: payloads carry no free text, so ranking never holds the department names. Question for Ahmed (in `ranking-status.md`): should people serve the texts for a set of hashes, or web keep showing the options from people's `DepartmentOptions`?
- **2026-11-27 (W6): among equal totals, a board's place order is by user id, not by name.** Reason: ranking holds no names. Ranks (ties share a rank) are unchanged; only who is listed first among equals differs.
- **2026-11-27 (W6): `MyScore` names skills from its copy and lists the other evidence as ids (`evidence`) for web to read from their owners in parallel.** Reason: venture titles, people, credential and post text and Record entries are other services' data; web's fan-out is allowed, a chain of five calls is not.
- **2026-11-27 (W6): a graduate's `graduated_at` is the time people's `profile.updated` first says `graduate` (or `graduated_at` when the payload carries it).** Reason: people's flags carry the status, not the date; the two change in the same write.
- **2026-11-27 (W6): a penalty from `case.resolved` has no reason in ranking (trust keeps it), and one penalty per case.** Reason: event payloads carry no free text; `case_id` names the decision and makes the event idempotent.
- **2026-11-27 (W6): AddExamPeriod's "university not found" means no one at that university is known to ranking.** Reason: universities are people's; a university without people has nobody whose decay could pause. The university portal's own exam methods (`UniAddExamPeriod`, `UniRemoveExamPeriod`, `UniExamPeriods`) are market's to call after its seat check, and market keeps the university audit.
- **2026-11-27 (W6): a ring's "outside evidence" and the flag case's deliverable count use the completion work froze.** Reason: ranking copies deliverables only at completion; for an in-progress venture they never counted as outside evidence.
- **2026-11-27 (W6): each `ranking-step` job queues the next step at once; the minute schedule stays as a safety net.** Reason: a 10,000-student run no longer waits a minute per batch of 500.
- **2026-11-27 (W6): reads that make more than one database trip are not marked side-effect-free in the contract** (Leaderboard, LeaderboardMe, MyScore, TiersFor, RankingFlagCase). Reason: `budgets.test.ts` allows a marked read one trip; their budgets state the trips they make.
- **2026-11-27 (W6): people's copy tables accept digits in keys (`0003_copy_keys.sql`), and identity's StaffRolesOf lists ranking as a caller.** Reason: work's `skills.l2` milestone failed people's check and rolled back people's copies batch (found by ranking's contract test); ranking's staff methods check roles like work's.
- **2026-11-27 (W6): golden replay rules for ranking** (`services/ranking/test/golden/replay.ts`): pull requests merged at the same moment are compared as a set (the stack's order among them is arbitrary); doubles at 15 significant digits and numerics as numbers; an unclaimed flag's `claimed_by_me` is null on the stack and false in the port; two steps of `exams.json#staff` that never reached the stack (a client-side `UNDEFINED_VALUE`) are skipped, and a new recording, `exams_remove.json`, covers removal. Reason: these are how the stack printed values, not behaviour; no recorded golden was edited.
- **2026-11-27 (deploy): the PostgreSQL server is in availability zone 1, and `pgZone` defaults to `1`.** After Microsoft enabled Flexible Server for the sponsored subscription in UAE North, creating B1ms with no zone chosen still failed twice with `SkuNotAvailable`; with zone 1 it succeeded (`skilient-pg`, PostgreSQL 17, B1ms, Premium SSD 32 GB, private). A server's zone cannot change, so later deploys keep 1. Containers in the same zone are not required (Container Apps environments are regional).
- **2026-11-27 (W7): each event's ticket secret is kept sealed (AES-256-GCM) under the Key Vault key `community-ticket-key`, the event id bound.** Reason: tickets must stay the stack's exact `SKT1.<registration>.<HMAC>` so imported tickets still scan; the per-event secret moves at cutover and is sealed as GitHub tokens are in work.
- **2026-11-27 (W7): publishing an event makes its post through content's CreatePost, as the officer, with the idempotency key `community-event-post-<event>`; the event is marked published after.** Reason: posts are content's; the key makes a retried publish return the same post instead of a second one (call depth two).
- **2026-11-27 (W7): names, usernames, avatars, departments, batches and university names in community's page documents are placeholders filled from people's ProfileCards and ListUniversities in one batch call per page (at most 500 people).** Reason: community keeps ids only; an event with more than 500 registrants needs paged manage lists (W13).
- **2026-11-27 (W7): refusals whose stack wording held a value carry it in x-refusal-values: the host university's id (web shows its name), the opening time in Pakistan time, limits and statuses.** Reason: one reason per university is impossible; web words it as today (golden replays fill the name).
- **2026-11-27 (W7): eligibility groups compare people's `department_hash` with the sha256 of each listed department.** Reason: the stack compared the department text exactly; the hash is the same test without community holding the text.
- **2026-11-27 (W7): a close-out's issuance is stored as `signed` when community publishes `event.closed` in the same transaction.** Reason: the stack's trigger made the Record entries and set `signed` at once; credentials (W8) makes them from the event now.
- **2026-11-27 (W7): payment disputes are published as `payment.disputed` and the payment keeps `disputed_at` (the stack kept the report case's id).** Reason: report cases are trust's (W10); the replays read `has_case` as `disputed_at`.
- **2026-11-27 (W7): community owns no shell count; it is no longer a producer of `badge.count_changed`.** Reason: the stack's nav badges count nothing of community's except Openings, which market computes from `event.updated` and `induction.changed`.
- **2026-11-27 (W7): identity gains ResolveEmails and people FilterByName, both one-trip batch reads for community only.** Reason: check-in by email needs the confirmed account and the address's universities; check-in search filters an event's registrants by name, which only people holds.
- **2026-11-27 (W7): the host builds its in-memory transport on first use, not when a service first asks for a client.** Reason: realtime makes its clients while the host is still creating services, so the event: topic's call to community (created after realtime) found no route over the co-hosted transport.
- **2026-11-27 (W7): content's society block (SocietyCards) and people's suggestion labels for societies are wired; venture labels on suggestions still wait for work to list people as a VentureTitles caller.** Reason: both read the same batch method; the venture half is W5's hand-off.
- **2026-11-27 (W7): golden recording keeps only stable steps.** `membership.json#officers` does not record society_manage after the handover (three terms end the same day and the stack orders by term_end alone) and `payments.json#details` does not record the page after three changes (history rows share now()); the close-out fixes and the payment uploads are moved apart in time by the owner so their order is fixed. Replay rule 6: event_manage's registrations (ties on registered_at) are compared as a set.
- **2026-11-27 (W7): the user deletion keeps societies the user created (created_by cleared) and drops their requests and open terms, as the stack's cascades did; a pending society whose requester left stays pending.** Reason: production behaviour; staff can reject it.
- **2026-11-27 (W7): the seat-lock journey calls RegisterEvent and CancelRegistration with a 60 s deadline instead of the 2 s call deadline; RegisterEvent reads the form and limits before taking the ticket type's lock.** Reason: 120 registrations queue on one row lock and the last waits several seconds on a laptop; the done-when is no oversell, latency under load is W15's (question 3 in community-status.md).
- **2026-11-27 (W7): realtime makes its community client when an event: topic is first asked for, and content's society block and people's society labels show nothing when community can't be reached.** Reason: hosts without community (messaging's budget test, content's and people's journeys) must still start and render; a missing byline or label is not an error.
- **2026-11-28 (W7, Ahmed): refusals about the host university carry its id in x-refusal-values and web shows the name; community keeps no copy of university names.** Reason: web already loads people's university list; a copy would need a new event for little gain (community-status question 1).
- **2026-11-28 (W7, Ahmed): identity's ResolveEmails stays in identity for check-in by email.** Reason: identity owns addresses, their confirmation and its own copy of university domains; splitting it would make two calls and spread email handling (question 2).
- **2026-11-28 (W7, Ahmed): web calls RegisterEvent and CancelRegistration with a 10 s deadline and does not retry them on deadline_exceeded; W15 measures the wait on Azure and may bring it back to 2 s.** Reason: under a seat rush the last registrations queue on the ticket type's lock; an automatic retry can't tell whether the seat was taken, and the idempotency key makes a manual retry safe (question 3).

- **2026-11-28 (W8): credentials signs with the key in the Key Vault secret `credentials-signing-key` (`{key_id, private_key}`), in memory; a key id it hasn't seen installs its public half and retires the old one at start.** Reason: Key Vault has no Ed25519 key type (prd.md, "Secrets and keys"); rotation stays manual as today (decisions 2026-10-01). Question Q1 in credentials-status.md.
- **2026-11-28 (W8): signing ported from Web Crypto to node:crypto; signatures are byte-identical (Ed25519 is deterministic), held by a cross-check with the web's own code both ways.** Reason: the services compile without DOM types.
- **2026-11-28 (W8): share-link tokens (CV and Record) are made by credentials and returned once, with the reply not stored for retries; web no longer hashes and sends them.** Reason: web holds no rules. Question Q2.
- **2026-11-28 (W8): the CV snapshot is assembled by credentials from one batch read each: work's new CvFacts (the skills, projects, open-source, endorsements and credentials parts in work's SQL, endorsers as `$name:` placeholders), people's ProfileCards (gains onboarding_complete, leaderboard_opt_out), identity's new EmailsOf (address, confirmed, banned), ranking's TiersOf (gains percentile).** Reason: those facts are the owners'; all additions are new fields or methods.
- **2026-11-28 (W8): the snapshot's `awards` is `[]` until market (W11) has a batch read for university badges; `faculty_reviewed` is false until the faculty portal's reviews exist in work.** Reason: neither owner holds the data yet; the golden fixtures have neither.
- **2026-11-28 (W8): content_hash (the "nothing changed" check for the monthly refresh) is computed in SQL over the snapshot's jsonb text, as the stack did.** Reason: imported versions compare equal after the cutover.
- **2026-11-28 (W8): Record entries are issued from events: event.closed and society.term_changed (community; titles, labels, walk-ins' addresses and society names through community's new RecordFacts, one call per batch in the consumer's prepare), venture.completed (titles through work's VentureTitles), task.completed, and swap.closed (work; the payload gains the catalogue `skill_label`).** Reason: the stack's triggers and callers lived in other services' functions.
- **2026-11-28 (W8): a walk-in's claim is matched at user.created (identity's EmailsOf) and again whenever the account reads its waiting count or claims; community's `event_email_attendees.claimed_by` is no longer set by the claim.** Reason: the stack's trigger on auth.users becomes an event; the address check is unchanged (the same confirmed address only); claimed_by is community's row and nothing reads it for the Record.
- **2026-11-28 (W8): identity publishes `user.banned {user_id, until}` when a ban starts; credentials revokes every CV version and link (cv_on_ban). Lifting a ban publishes nothing and restores nothing, as today.** Reason: the stack's trigger on auth.users.banned_until.
- **2026-11-28 (W8): officers' Record actions (confirm, correct, revoke) are kept in credentials' audit log (scope society), not community's society audit log; staff actions in the same table (scope staff) with `audit.recorded`.** Reason: no query names another service's schema.
- **2026-11-28 (W8): notices are events for notify (W9): record.awaiting, record.mistake_reported, record.mistake_declined, record.claim_held, cv.issued, cv.revoked; files go to media (W9) through a `Files` port and `cv_export.released`.** Reason: notify and media are not built.
- **2026-11-28 (W8): until media (W9) exists the hosted service can't see an uploaded PDF, so RecordCvExport refuses `pdf_missing`; the PRD's render job is `RequestPdf` → platform job `render` → a `Renderer` port (fake in tests; the Chromium image is W13).** Question Q3.
- **2026-11-28 (W8): MyRecord's `next_event` is null; web reads the next society event from community (W13). `appealable` ignores appeals already filed until trust (W10).** Reason: community's and trust's data.
- **2026-11-28 (W8): credentials removed from `endorsement.given`'s consumers and from `milestone.cleared`'s producers in events.json.** Reason: the CV reads endorsements from work when it is issued, and `cv.built` (a CV record exists) never clears.
- **2026-11-28 (W8): the public key file is served by `PublicKeys` byte for byte as the web route served it (PostgREST's JSON timestamp text, Response.json's key order).** Reason: the done-when keeps the file byte-identical.
- **2026-11-28 (W8): the golden recorder signs with the web's own cv-sign code and a key it installs inside the rolled-back transaction; one case (`signed.json#stack_signed`) keeps the signed values and public key as values for the done-when, recorded once on purpose (`GOLDEN_RECORD_SIGNED=1`).** Reason: the local stack had no signing key, and signatures differ on every run.
- **2026-11-28 (W8, Ahmed): Q1 approved. The signing key is one Key Vault secret, `credentials-signing-key` = `{key_id, private_key}`; rotation stays manual: a new secret version with a new key id and a restart, which publishes the new public half and retires the old one.** Reason: two secrets could drift apart; Key Vault keeps every version; no automatic rotation, as decided 2026-10-01.
- **2026-11-28 (W8, Ahmed): Q2 approved. Credentials makes CV and Record share-link tokens and returns them once (the reply is not stored for retries); web only shows them.** Reason: web holds no rules, and a stored reply could replay a token.
- **2026-11-28 (W8, Ahmed): Q3 approved. W9 (media) is built before W13; in W13 web's PDF routes switch to `RequestPdf` (the render job), and `RecordCvExport`/`RecordPdfExport` stay only for the transition. Until media exists, RecordCvExport's `pdf_missing` refusal stands.** Reason: Chromium belongs in the render job (prd.md, "Jobs"), and nothing reaches production before the phase passes.
- **2026-11-28 (W9): notify is fed only by events; every notice the stack's triggers and functions made with `private.notify()` is a case in `services/notify/src/domain/notices.ts`, keyed on the producer's event (60 functions now; the 56 whose producers are W10 trust, W11 market, W12 billing or the faculty portal are listed in `docs/azure/notify-function-bins.md` and wait for those events).** Reason: CLAUDE.md, "Never" (no cross-schema reads); the catalogue (20 categories, 132 types) is seeded whole so later producers only publish.
- **2026-11-28 (W9): titles, excerpts, reasons and names a payload can't carry are snapshotted into a notice's `data` when it is made, read in the consumer's `prepare` with one batch call per owner (content CommentExcerpts, messaging MessageExcerpts, work/community/credentials NoticeFacts, people ProfileCards); a failed read writes the notice without the decoration (the wording's fallbacks).** Reason: as the stack snapshotted them; a decoration must not fail a notification.
- **2026-11-28 (W9): the actor's name, username and photo are read at read time from people (ProfileCards and Relations, one call each) with people's own `canViewProfile` rule; blocks are a copy in notify (`block.changed`) for writes and counts.** Reason: my_notifications joined profiles live; the badge and the skip-on-block need no call.
- **2026-11-28 (W9): the wording (`describe.ts`), the email templates, the Brevo transport and Web Push are web's files copied verbatim into notify (two Node type names added to webpush); `test/unit/wording.test.ts` holds describe and the templates equal to web's. The teacher digest template is not ported.** Reason: "port the wording exactly"; the faculty portal is deferred.
- **2026-11-28 (W9): `badge.count_changed {key notifications}` is published with the absolute unread count after every change, and the same count goes to the user's realtime topic (`badge`), plus a `notification` message for the bell.** Reason: people's shell reads the key; the stack's bell listened to the table over Supabase Realtime.
- **2026-11-28 (W9): notify's secrets are optional at startup: without `notify-brevo-key` emails wait in the queue (logged as an error), without `notify-vapid-keys` pushes are dropped (logged), as the stack skipped pushes with no Vault keys.** Reason: the bell must work even when a channel isn't set up; credentials' keys, by contrast, sign and are required.
- **2026-11-28 (W9): the drains are platform jobs (`email-drain`, `push-drain` every minute, plus one queued per batch that adds mail or push, keyed on the newest queue row); the queues are notify's tables (email_queue, push_queue) and the cap's send log and the delivery ledger moved as they were.** Reason: pgmq and the wake-worker cron are Supabase plumbing; a finished job keeps its dedupe key, so a time-window key would drop a second wake-up (found by the push journey).
- **2026-11-28 (W9): a launch email's address and an ops alert's recipients are held in notify's email queue until sent (then the row is deleted); people marks the requests notified in `ClaimLaunchRecipients` (the university-launch job), the stack's queue_university_launch.** Reason: the address is people's; the job keeps call depth at one.
- **2026-11-28 (W9): the tier-up notice is not built: the stack has no tier notification type or wording (tier-ups are shown in the app).** Reason: closest to production; notify handles `tier.changed` and writes nothing (docs/azure/notify-status.md Q2).
- **2026-11-28 (W9): the formula notice is a paged job (`formula-notice`, ranking's new `ScoredStudents`) started by trust's `config.changed` when `ranking.formula` gains a version; data `{version, component: record, max: 100}` for version 2 as the_record.sql wrote it, `{version}` after.** Reason: the stack's one-off insert in a migration becomes an event-driven job.
- **2026-11-28 (W9): media's store is a port: Azure Blob Storage through REST with the container app's managed identity and user-delegation SAS in Azure, an in-memory store in every test (not the Azurite emulator).** Reason: Azurite doesn't sign user-delegation links, and the in-memory store lets tests prove a link opens only its file until it expires; no account key exists anywhere. The Azure adapter's SAS layout is unit-tested; it meets real Azure in W13's deploy.
- **2026-11-28 (W9): media records the uploader and keeps each bucket's type, size, folder rule and the policies' per-folder caps; the group checks the upload policies made (thread member, officer, buyer, organisation or university admin, Student Pro for PDF export) move to the owning service, which checks the uploader media returns (CheckFiles) when it attaches the file.** Reason: those rules are the owners' data; media can't read their schemas.
- **2026-11-28 (W9): chat images are readable only through a link messaging asks media for (web gets none, not even the uploader's); other private buckets give web the owner's own files; public buckets give their plain address.** Reason: the stack's chat_media_member_read showed chat images to thread members only; storage.objects selects in the media golden.
- **2026-11-28 (W9): the owners' existing tests keep the path rule (`MEDIA_CHECKS=off`, defaulted by people's contract world); the new hand-off journeys turn it on and host media.** Reason: their earlier worlds don't host media; production always checks.
- **2026-11-28 (W9): `my_notification_settings`' tie at position 10 (trust, feedback) is ordered `category desc` to reproduce the stack's table order.** Reason: the golden recorded trust first; the stack ordered by position alone.
- **2026-11-28 (W9, Ahmed): email moves from Brevo to Azure Communication Services Email.** Notify sends with `emails:send` (`services/notify/src/domain/mail.ts`) signed in with core-a's managed identity (no key; `notify-brevo-key` is dropped); a retried send keeps Azure's `repeatability-request-id`, as Brevo's idempotency key did, and the delivery ledger, the 60-a-day cap and ops alerts past it are unchanged. A 429 with a wait of an hour or more is Azure's quota and parks the queue until tomorrow. Resources: `skilient-email` (domain skilient.com, senders notify@ and security@) and `skilient-comms` in `skilient-rg`, data in the UAE, also in `deploy/modules/communication.bicep`; budget about $0.13 a month at 500 emails. Reason: Ahmed's choice, all on Azure. Identity's own emails (W1) still name Brevo; they move when identity is next touched.
- **2026-11-28 (W9, Ahmed): Q1, the schema lint reads only SQL-shaped names: lowercase, no space around the dot; and a short list of platform config keys (`CONFIG_KEYS`, today `ranking.formula`) is not a schema reference.** Reason: it flagged web's verbatim wording ("this month's work. It") and a config key; tightened with tests (`tools/lint/test/lint.test.ts`) that still catch foreign tables, in the same string too.
- **2026-11-28 (W9, Ahmed): Q2 and Q3 kept as recommended: no tier-up notice (none on the stack); push settings don't re-check onboarding (web's gate does).**
- **2026-11-28 (W9): skilient.com's SPF is one record merged for Zoho and Azure (`include:zohomail.com include:spf.protection.outlook.com ~all`); Azure's verification of it failed because it expects `-all`.** Reason: a domain may have only one SPF record; whether to harden it to `-all` (which affects every sender, including production's Brevo until the cutover) is Ahmed's call.
- **2026-11-28 (W9): core-a sets `AZURE_CLIENT_ID` (its user-assigned identity), media's 13 containers, CORS and the Blob Delegator role are in the Bicep, and the storage account turns shared-key access off.** Reason: with only a user-assigned identity, Azure's token endpoint needs the client id (Key Vault reads too); media signs user-delegation links and never uses an account key.
- **2026-11-28 (W10): staff roles, the staff list and two-factor resets stay identity's; trust adds nothing for them.** Checked first: identity (W1) already serves `OpsStaff`, `GrantStaffRole`, `RevokeStaffRole` (two-factor required, never the last super admin) and `OpsResetMfa`, each audited and copied into trust's view by `audit.recorded`; web calls them. Trust reads roles with `StaffRolesOf`, one call per staff request. Reason: one owner per fact; a wrapper in trust would be a third hop for nothing. Notify's `mfa_reset`, `deletion_requested` and `deletion_cancelled` notices now come from identity's own events.
- **2026-11-28 (W10): a sanction is trust's row first, then identity's half in the same request.** Trust validates and inserts the sanction (with its audit and `sanction.changed`) and calls identity's `SanctionUser` or `LiftSanction` with the staff member's token before its transaction commits; a refusal there rolls trust's row back. Reason: the stack did both in one transaction; identity keys its marks by trust's sanction id, so a retry after a lost reply is refused as a repeat, never doubled. Warnings made by "resolve case" are not sent to identity (no session change) and publish no `sanction.changed` (the stack sent no `account_restricted` for them).
- **2026-11-28 (W10): what was reported comes from each owner's new `ReportTargets` batch read (content, messaging, people, work, community, credentials; caller trust), names filled from people's `ProfileCards`.** Reason: `can_report` and `report_snapshot` read six services' tables; one call per report and owner keeps it within two hops. Messaging also returns the earlier messages to copy (same chat, sent before, not deleted). A record entry is reportable when pinned and shown; the stack's "an officer of the issuing society" branch is not checked (credentials has no officer copy); web reports from the society's page are staff work today.
- **2026-11-28 (W10): staff removals and their undoing travel as events: `moderation.removed` now also reaches people (a profile's bio and photo cleared) and work (a venture unlisted, its visibility kept in the new `work.ventures.unlisted_from`); `moderation.restored` reaches work; `appeal.overturned` reaches work (credential approved, code check passed) and credentials (a revoked entry issued again).** Reason: resolve_case and overturn_decision wrote five services' tables; each owner applies its own half. Comments, messages and cleared photos can't be restored, as on the stack.
- **2026-11-28 (W10): the /ops audit view holds trust's own rows (with before and after) and a copy of every other service's `audit.recorded` (ids, action, target, staff, time; the service's name in `service`).** Reason: payloads carry no state; the full row stays with its service. A copied row shows no diff in /ops until web asks the owner (W13).
- **2026-11-28 (W10): config values are checked with `z.fromJSONSchema` over the key's stored JSON schema (pg_jsonschema's job), and `config.changed` is published only for the keys other services copy** (feed.*, survey.*, ranking.formula, teacher.limits, societies.limits, events.ticket_limits, graduates.rule; `config.portals_changed` for portals.enabled). Reason: the event log refuses personal data, and alerts.recipients holds addresses; everything else is read through `ConfigValues`. The 43 keys are seeded at the stack's current version, value and reason (the import adds the earlier versions, W14).
- **2026-11-28 (W10): config keys that start with a service's name (`credentials.limits` and six `billing.*`) join `CONFIG_KEYS` in `tools/lint/src/schemas.mjs`, with a lint test.** Reason: trust holds every key; they are setting names, not tables.
- **2026-11-28 (W10): the inbox reads trust's queues in one query and the owners' with their existing reads (work's three evidence queues, ranking's `RankingFlagQueue`, community's `OpsSocieties`), in parallel; when the caller is trust, those reads accept trust's staff check instead of asking identity again, and community leaves `$name:` placeholders for trust to fill.** Reason: asking identity or people from there would be a third hop (web, trust, owner, identity). Trust has already required a trust reviewer with two-factor; the caller gate admits only trust and web. Queues of market and billing (organisations, university claims and domains, billing tasks) and faculty approvals wait for W11, W12 and the faculty portal.
- **2026-11-28 (W10): ops metrics are kept from events (signups from `user.created`, posts, messages, ranking runs) and an hourly backlog snapshot of trust's own queues.** Reason: the stack's materialised view joined every service's tables. Series that need market's or billing's data (contacts, hires, MRR) and weekly actives (notify's activity) wait for W11 and W12 or a read from notify.
- **2026-11-28 (W10): email delivery signals come from Azure Communication Services through Event Grid (a push subscription on the Communication Services system topic) to web's webhook, which calls trust's `RecordEmailSignal` with a hash of the report id; trust counts each once.** Reason: push costs nothing at the floor (Event Grid's first 100,000 operations a month are free) and needs no polling job; web already terminates outside webhooks. The subscription is in `deploy/modules/communication.bicep`, off until web serves the route (W13).
- **2026-11-28 (W10): the watchdog reads platform job health from one aggregate function, `platform.job_health()` (packages/platform/migrations/0004), instead of pg_cron's log and pgmq.** Reason: each service sees only its own jobs; the function returns owners, kinds, times and short error text, no payloads. Storage against its quota and the billing tables are watched by Azure Monitor and billing (W12).
- **2026-11-28 (W10): analytics forwards only the events the brief lists; where today's trigger read a column no event carries (onboarding's role, a chat's thread type and image), the property is left out.** Reason: payloads carry ids, enums and flags; PostHog's property filter is the stack's, verbatim. Market's and billing's analytics (contacts, hires, subscriptions, job applications), and the browser and identity-side events (email verified, account created, agreement, GitHub connected, CV exported, first L2) wait for their owners' events (W11, W12, W13).
- **2026-11-28 (W10): a deleted or removed post's case stays as it was (`post.removed` is handled and changes nothing).** Reason: the stack's cases had no tie to posts; the snapshot is the record a decision or an appeal reads.
- **2026-11-28 (W10): bug fixes found by the goldens: report reasons are listed in the enum's order (spam first), not alphabetically; documents keep their times when names are filled.** Reason: the replays compare with the stack exactly.
- **2026-11-28 (W10): the trust golden recorder's audit and vitals cases read only the fixture's rows (fixture staff; this transaction's vitals), re-recorded before the first commit.** Reason: the local stack held other staff work and real page vitals, which a replay can't reproduce and which change over time.
- **2026-11-28 (W10): view-as records the session and its pages, and returns no page documents; the pages are built by web from each owner as the staff member, inside the recorded session (W13, Q3).** Reason: the stack's ops_view_as_page read seven services' tables in one function; a trust read over all of them would need a batch read from each owner for one staff page.
- **2026-11-28 (W10): the schema lint skips registered event types (`packages/contracts/events.json`), as it skips `CONFIG_KEYS`; an unregistered `ranking.anything` is still flagged, with lint tests.** Reason: trust handles `ranking.published`, an event name that starts with a service's name, never a table; reshaping the code around the rule would hide what it handles.
- **2026-11-30 (W10, Ahmed): trust Q1, Q3, Q5, Q7, Q8 and Q9 approved as recommended** (`docs/azure/trust-status.md`): copied audit rows get their diff from the owner in W13; view-as pages are built by web from the owners inside the recorded session; work adds `OpsEditSkill`; owners add analytics hints to events they already publish; content publishes `post.flagged` for the soft signal; identity adds a roles-only `StaffHolders` read (or `staff_role.changed`) for the appeals stuck flag. Reason: each keeps one owner per fact and two hops at most.
- **2026-12-01 (W11): market ports its functions to TypeScript over its own schema, as every earlier service did; page documents are built in SQL with placeholders (`$name:`, `$university:`, `$dept:`, `$skills:`, ...) filled by one batch call per owner (`services/market/src/store/fill.ts`).** Why: one rule set, no logic left in Postgres.
- **2026-12-01 (W11): one portals gate over every portal method (`api/index.ts` `PORTAL`, from web's PORTAL_ROUTES), refusing `portal_closed` as not found.** Why: the done-when's 404 from one place; staff, Openings, leads, events and /u stay open as on the stack.
- **2026-12-01 (W11): entitlements are a copy of billing's `entitlement.changed`, fail-closed until W12 publishes; market counts quota usage itself (`market.quota_usage`) against the copied grant; licence-year allowances count the last 12 months (market Q7).** Why: billing isn't built; the stack's stubs also refused without a grant.
- **2026-12-01 (W11): market's notices are one event type (`market.notice`, and `market.notice_batch` for an announcement's reach) carrying ids and enums; notify reads what they quote through market's `NoticeFacts`.** Why: 23 notice types without 23 event types; no user text in payloads.
- **2026-12-01 (W11): the talent index is rebuilt every 15 minutes by a job from people's copy and one batch read per owner per 500 students (people's cards, identity's bans, work's skills with passed code checks and AI-assisted flags, ranking's tiers, notify's last activity), not by triggers.** Why: the facts are other services'.
- **2026-12-01 (W11): recruiter preferences (availability, city, remote) are market's table, as people's sheet assigned (W2 Q4); market Q11.**
- **2026-12-01 (W11): webhook signing secrets are sealed under Key Vault `market-webhook-key` (AES-256-GCM, the webhook's id bound); university event check-in codes derive each event's secret from `market-checkin-key`; the stack's `event_secrets` table is gone.** Why: no secrets in tables in clear.
- **2026-12-01 (W11): owners accept market's checks to keep call depth at two: people's `OpsAddUniDomain`/`OpsSetFinalYearBatch` accept accounts staff checked by market and skip identity's public-domain check for market (market checked it at the request); credentials' `RecruiterCv` returns the newest signed CV, not a live rebuild (market Q1); market's `AwardsFor` names no universities (credentials uses the student's own).**
- **2026-12-01 (W11): announcements split: content keeps the post, meta and targets (new market-only methods); market checks the seat, targets, category and daily limit (its `announcement_log`) and sends the notices from its members copy.**
- **2026-12-01 (W11): a university hide opens a soft-signal case through trust's new `OpenUniversityCase`; trust's `case.resolved` restores (dismiss, warn) or removes, matched by the case id market keeps.**
- **2026-12-01 (W11): messaging's `OpenContactThread` posts the accepted request's message first, at its original time (respond_contact_request on the stack).**
- **2026-12-01 (W11): deferred with questions (`docs/azure/market-status.md`): `uni_change_slug` (Q2), `landing_stats` and `public_pricing_extras` (Q3), the moderation page's cases list (Q4), the stats' venture and faculty panels (Q9), Openings' week posts and ideas (Q10); the faculty portal's teacher functions stay deferred (decision 11 of 2026-11-22); hackathon judges are faculty accounts (Q5); graduates stay fair-eligible without a date (Q6).**
- **2026-12-01 (W11): Openings keeps the stack's use of a job's deadline as its "updated" time (a jobs card stays new until the deadline), and swap teachers' titles are the skill's name (the stack added the teacher's first name).** Why: faithful port; the second because placeholders fill whole strings.
- **2026-12-01 (W11): pnpm override `cross-spawn: ">=7.1.0 <8"` for GHSA-ghv9-86vm-4v8m (critical, published after W10), reached through testcontainers in `packages/testing`.** Why: CI's `pnpm audit --audit-level critical --prod` failed on it; 7.1.2 is the patched release.
- **2026-12-02 (W12): billing owns the province, NTN and address on invoices (`billing.details`); market's ported `organizations.province`, `billing_ntn` and `billing_address` columns stay unwritten and the cutover imports them into billing.** Why: `save_billing_details` was billing's function; one owner per fact.
- **2026-12-02 (W12): `entitlement.changed` carries absolute values under each key's name and its aliases (`seats`, `saved_searches`, `analytics`, `competitions.create`, `privacy.viewer_names`) and market's derived `uni.dashboard_full`; null when a key is back at its free value; a limit's value includes running top-ups and carries `period_start`. Market reads null as the registry's free value for seats, live posts and admin seats.** Why: the consumers already read those names; the stack's free plan allowed one seat and one live post.
- **2026-12-02 (W12): quota periods follow market Q7's reading: billing publishes the counter period with each limit grant and market counts use against its copy (contact credits' billing period, competitions' quarter, the licence year); while a hiring fee is overdue billing publishes contact credits as none. `ConsumeQuota`/`ReleaseQuota` are built for market's switch (billing-status.md Q1).** Why: the 2026-12-01 decision has market count usage; calling billing from market's writes needs billing in market's test world.
- **2026-12-02 (W12): billing notices are one `billing.notice` per notice naming the subject; notify reads its readers (the student, an organisation's admin and billing members, a university's owner) through billing's NoticeFacts, which asks market once per batch; a sponsorship's university name comes from market's NoticeFacts.** Why: readers are market's data; the payload carries ids, enums and plan labels only.
- **2026-12-02 (W12): billing publishes `subscription.changed` (started, cancelled) for trust's `subscription_started` and `subscription_cancelled` captures; MRR stays on billing's `OpsRevenue`.** Why: the stack captured both from triggers on `subscriptions`; trust counts no money.
- **2026-12-02 (W12): the simulated checkout page's result is `CompleteSimulatedCheckout`, which signs the simulated webhook inside billing and sends it through the same verify-store-apply path; web's webhook route forwards the raw body and headers to `RecordGatewayEvent`, which verifies, stores, applies and signals trust.** Why: web keeps no rule and no gateway secret.
- **2026-12-02 (W12): gateway secrets move to Key Vault (`billing-simulated-secret`, `billing-safepay-*`, `billing-paddle-*`); the gateway choice stays in variables; production is a host with `KEY_VAULT_URL` (the simulated-in-production rule).** Why: secrets only in Key Vault; the stack's rule unchanged.
- **2026-12-02 (W12): the billing worker is billing's jobs `billing-charge` and `billing-refund` (dedupe key = the stack's idempotency key, five attempts, then a failed renewal); stored events are applied as soon as they are stored, and `billing-events` retries leftovers every minute (the stack's cron ran every 10 seconds).** Why: one path for webhooks and worker outcomes, without a queue of its own.
- **2026-12-02 (W12): a deleted account's grants, counters, trial claim, details and publish state go; a running plan ends with its saved payment method forgotten; invoices and payments stay with the account's id cleared (the invoice trigger allows only that change).** Why: tax and accounting records outlive the account; the stack kept them keyed by a dead id.
- **2026-12-02 (W12): gateway event names are constants (`GATEWAY_EVENT`) in the copied adapters.** Why: they are gateway events, not platform events; the events lint reads `type: "x.y"` literals as platform events.
- **2026-12-02 (W12): `OpsSetPlanPrice` and `OpsRefund` take optional amounts (absent = none / what is left).** Why: the stack refused a zero price and a zero refund; a proto3 zero can't mean "none".
- **2026-12-02 (W12): golden replays cover 13 of the 19 recorded cases at the store level; the tick, staff, account, add-on and hiring-fee cases are held by the journeys (billing-status.md Q10).** Why: those paths cross market's and notify's facts the replay would have to fake wholesale.
- **2026-12-02 (W12): market grants its role delete on `student_record_access_log` (`0003_record_log_delete.sql`) so its `user.deleted` handler can remove a deleted student's rows, as the stack's cascade did.** Why: billing's deletion journey found market's handler refused (`permission denied`); a bug in market fixed forward in market.
- **2026-12-02 (W12): trust's ops metrics window counts back from today in Pakistan time, as its counts are stored (`src/store/metrics.ts`).** Why: found while running W12's checks after 19:00 UTC: the window started from the UTC date, so the day's posts and messages fell outside it until midnight UTC.
- **2026-12-02 (W12, Ahmed): Pro plans are free for students during the beta: config `billing.beta.free_pro` (on) gives every active student Student Pro's grants, derived and never bought; billing's overview says "Pro plans available for free during beta phase" and lists the features; student checkout and trials refuse while it is on. Azure billing only.** Why: Ahmed's call for the beta; production is unchanged until the cutover.
- **2026-12-02 (W12, Ahmed): market spends contact credits through billing's `ConsumeQuota` and gives them back with `ReleaseQuota` (billing-status.md Q1); this replaces the 2026-12-01 reading for contact credits (market's own counter stays unused). Licence-year allowances still use the published period.** Why: exact top-up accounting and the stack's overdue-fee wording; market's tests now host billing.
- **2026-12-02 (W12, Ahmed): market applies a lower plan's limits (members, posts, API tokens) on entitlement.changed, with `ChooseSeats` and `ReopenPausedJob`; billing publishes `job.sponsored` for the label; market's `StaleOffers` feeds billing's offer follow-ups; people's `StudentsByName` serves billing's staff search (billing-status.md Q4, Q5, Q7, Q8).** Why: the stack's behaviour, each owned by the service whose tables it touches.


## W13 web re-point (2026-12-02)

### W13 slice A (foundation)

- **2026-12-02 (W13 A): web keeps identity's session in two HttpOnly cookies, `__Secure-skl-at` (access, 10 minutes) and `__Secure-skl-rt` (refresh, 30 days), plain `skl-at`/`skl-rt` outside production; proxy.ts verifies the access token against identity's public keys (`USER_TOKEN_JWKS_URL`) with no call, and refreshes it when it is expired or within 30 s of expiry.** Why: prd.md "How one page load travels" step 2 and "Sign-in and sessions"; HttpOnly is now possible because no browser code reads the session (the realtime socket gets its token from `/api/session/token`).
- **2026-12-02 (W13 A): web shares one identity `Refresh` per refresh token per replica for 30 s (`lib/services/refresh.ts`).** Why: identity rotates refresh tokens with no reuse grace and ends the session on reuse; a browser sends several requests at once when its access token runs out (prefetches, RSC), which would sign students out. The production reading closest to Supabase's 10-second reuse interval without storing tokens in the clear.
- **2026-12-02 (W13 A): the gate reads the token's `gate` claim; actions that change the gate (agreement, onboarding, deletion) wait up to 3 s for identity's copy (`GetGateState`) and refresh the session at once (`refreshGate`).** Why: decision 2026-11-25 Q1 put the flags in the token; identity-status "Left for later" asked web to refresh after agreement and onboarding.
- **2026-12-02 (W13 A): identity's token gate flags carry `has_factor` (a verified authenticator).** Why: the gate sends an aal1 session with two-factor to `/signin/mfa`; Supabase's `user.factors` gave web this before, and a call per page would break step 2.
- **2026-12-02 (W13 A): identity's emails keep web's existing URLs: the new-device link is `/auth/not-me?token=` (was `/security/not-me`); the sign-up link `/auth/confirm?email=&code=` and the reset link `/reset-password?token=` are served by the existing pages.** Why: the brief keeps callback and email-link URLs unchanged.
- **2026-12-02 (W13 A): `RequestEmailCode` gains `verify` (resend the sign-up code to an unconfirmed address, 3 an hour, PRD 5.27).** Why: the verify page's "Resend code" had no method; a non-breaking field on the owner's command.
- **2026-12-02 (W13 A): new reads `people.DomainDirectory` and `identity.PersonalEmailDomains` (signed-out web) feed the signup page's domain directory.** Why: web read `university_domains` and `personal_email_domains` tables directly; each owner serves its own half.
- **2026-12-02 (W13 A): web drops its own per-network sign-in limit (`auth_ip`, 100 per 10 minutes) and the breached-password and new-device steps; identity does each (its Postgres token buckets per address, HIBP, device records and alerts).** Why: prd.md "Rate limits are token buckets in Postgres for sign-in and signup" in identity; no business rule in web.
- **2026-12-02 (W13 A): the E2E stack is `tools/e2e-stack` (one process: Postgres 17 and Mailpit containers, every service in its own schema and role, core-a, core-b and realtime as three hosts calling over HTTP/2, media's memory store served over HTTP); specs seed through service calls and, where no method exists, the admin connection as the services' own test worlds do.** Why: the brief's "two-container setup of pnpm services:smoke" without building an image per run on a 7 GB machine; the hosts are the image's code.
- **2026-12-02 (W13 A): `perf/budgets.json` and this file carry one section per W13 slice (`$w13-a` … `$w13-d` markers); each slice inserts its lines under its own marker.** Why: three slice branches merge without touching each other's lines.
- **2026-12-02 (W13 A): CI's E2E job runs on the E2E stack and only the specs marked ported in `apps/web/tests/e2e/slices.ts` (`E2E_PORTED=1`) until W13 phase D.** Why: the app moves to the new backend slice by slice; a spec runs in CI from the day its pages are ported, and phase D ports and runs them all.
- **2026-12-02 (W13 A): web still sends the university-request email through Brevo and verifies Turnstile on marketing forms (web-status Q2, Q3).** Why: people's `RequestUniversity` takes web's token by design and no notify method sends a transactional email; recommended: notify `SendTransactional`, owners verify captchas.
- **2026-12-02 (W13 A): the agreement page shows the update wording to accounts that finished onboarding (web-status Q4).** Why: identity keeps acceptances but serves no read of past ones; an onboarded account accepted an earlier version.
- **2026-12-02 (W13 A): the restriction banner reads the access token's `rst` claim; last-active time goes through notify's `TouchActivity` after the response.** Why: the token already carries the restriction (W2 Q10); no call per page.
- **2026-12-02 (W13 A): the three slice agents start from phase A's commit (9b1a6ad) while phase A's checks, push and CI run, not after.** Why: the slices are most of W13's work and need only phase A's code, not its CI run; any fix phase A's checks need lands on `w13` and merges with the slices in phase C. Heavy commands (web typecheck, builds, container tests, E2E passes) run one at a time across the lead and the agents under one `flock`.
- **2026-12-02 (W13 A): `tools/e2e-stack` is exempt from the no-foreign-schema lint rule.** Why: it is a test harness that arranges rows as each owner's role (staff roles, the portals flag, the seed), as the services' test worlds do; it never ships in an image, and the database roles still confine each connection to its owner's schema.

### W13 slice B (social and real-time)

- **2026-12-02 (W13 B): the typing indicator is a `signal` frame on the realtime socket (thread topics the socket listens to, once a second, `{user_id}` to the others), not a service method.** Why: the Supabase broadcast channel it replaces carried no data and no rule; realtime owns no data, so the hub forwards it and checks only that the sender is subscribed (membership was checked at subscribe).
- **2026-12-02 (W13 B): messaging publishes `pins.changed`, `read` (DMs with receipts on at both ends) and `message.removed` (an undone share) on `thread:{id}`, and web re-reads through messaging on each.** Why: the old pings were sent by browsers on a members-only channel; with one socket and server-side checks the owner must send them. The pings carry no names or times.
- **2026-12-02 (W13 B): messaging gains `GetThread` (the thread row and `can_pin`), `ImageLinks` (signed chat-image links for members, through media) and `ReactionSummary`.** Why: chat-media links are signed only for services, and a new DM has no message yet, so `MyThreads` cannot open it.
- **2026-12-02 (W13 B): post and chat images are stored through `uploadFile` (media) and web removes nothing after a refused post or a delete.** Why: media's bins say a file goes only when its owner lets it go (`post.removed`, `message.deleted`); an upload left by a refused post is media's to sweep.
- **2026-12-02 (W13 B): the composer's venture list comes from work's `ProfileVentures` (owned, recruiting or in progress) and carries no visibility, so a Global choice for an unlisted venture is refused by content with its own message.** Why: work's list has no visibility field; asking work for one is a small addition for slice C (recommendation: add `visibility` to `ProfileVentures.Entry`).
- **2026-12-02 (W13 B): the Openings test of `community.spec.ts` is removed from slice B's file.** Why: Openings belongs to market and community (slices C and D); they port it with their pages.

### W13 slice C (proof and record)

- **2026-12-02 (W13 C): the public lookups web answers itself (verify pages, the CV and Record PDF routes) use a per-replica limit (`lib/security/local-limit.ts`) now that `rate_limit_events` went with Supabase.** Why: the old limit lived in the dropped database; Cloudflare's rules are the shared limit (question for Ahmed: a rate-limit check in credentials, or a Cloudflare rule).
- **2026-12-02 (W13 C): work answers web's `VentureCards` and `VentureTitles` as the signed-in reader (a viewer id in the request is ignored), and gains `GithubLoginOf`, `ClaimedSkills`, `MyContributions`, `EndorsementsGiven`, `OpsProofTasks`, `OpsSaveProofTask`.** Why: pages read these across ventures or for another person, with no method in the call map; visibility stays work's.
- **2026-12-02 (W13 C): the CV PDF stays rendered in web and is recorded with `RecordCvExport` (stored through media, 60-second download link); the Record certificate and transcript PDFs are returned, not stored, with `RecordPdfExport`.** Why: the least change to today's behaviour; credentials' `RequestPdf` job can replace it later.
- **2026-12-02 (W13 C): credential PDFs now go through the server action like images (body limit 9 MB), not browser-direct to storage.** Why: media issues the upload link from the server side; web has no storage client.

### W13 slice D (portals, staff and money)

- **2026-12-02 (W13 D): payments are open to a caller only where billing's `MayUseSimulated` says so (anyone outside production, staff and invited testers in production); no page links to a checkout otherwise, and students see the beta message instead of checkout while `billing.beta.free_pro` is on.** Why: web no longer knows the gateways; Q11 asked for no checkout link while payments are closed. `MayUseSimulated` now answers for non-production too.
- **2026-12-02 (W13 D): added `billing.PublicPlans`/`PublicPricingExtras` and `market.MyUniAnnouncements`/`LandingStats`, and `ip_hash` on `SubmitSalesLead` (5 an hour per network, 200 overall).** Why: web read these through SQL functions with no method; `LandingStats` returns hidden numbers until market keeps a read model.
- **2026-12-02 (W13 D): view-as pages and the user record show trust's half only; the faculty teacher lists, `uni_change_slug`, feature options and recent feed are empty or refused.** Why: no owner method exists yet (trust-status Q3, market-status Q2).

### W13 phase D (closing)

- **2026-12-03 (W13 D closing): `people.DepartmentOptions` returns `used_departments` (distinct non-empty student free-text departments at the viewer's university) in the same single SQL trip so `/leaderboard`'s department filter resolves custom departments from `ranking`'s hashes without changing the golden-tested `departmentOptions` store helper.**
- **2026-12-03 (W13 D closing): `work.VentureTitles` allows `content`, `people.StudentsByName` allows `trust` (for `/ops/users` name/username search), and `market.BillingSubjects` allows `messaging` (so contact-request DM titles show `<Recruiter> · <Org>`).** Why: real cross-service integration gaps uncovered by full E2E runs (`content`'s event consumer stalled on `venture.*` events without `VentureTitles`; `/ops/users` only resolved exact email/UUID/username; recruiter DMs lacked the organisation label).
- **2026-12-03 (W13 D closing): `/api/session/refresh` redirects with a relative `Location` header (avoiding `request.url`'s internal `localhost`/`0.0.0.0` hostname), `STALE_COOKIE` stores the rejected access token's tail (preventing loops on the same token while still allowing a freshly minted token that is revoked seconds later to refresh), and `getCurrentUser` / `portal.ts` call `unstable_rethrow(e)` inside `.catch()` so `staleToken()`'s `redirect()` is never swallowed.**
- **2026-12-03 (W13 D closing): when a candidate on `/recruit/candidates/[id]` has no signed CV yet, `getCandidate` reads `work.SkillsOf` + `work.SkillCatalogue` at call depth 1 so verified skills still show while keeping the "no signed CV yet" note; `getMyUni` falls back to `billing.BillingOverview` for the university plan badge.**
- **2026-12-03 (W13 D closing): `apps/web/tests/worker/{event-seats,fair-queue}.test.ts`, `apps/web/tests/golden/password.golden.spec.ts`, `apps/web/tests/load/lib/api.js`, `apps/web/supabase/`, and `db:*` scripts remain until W16 so CI's `database-checks` job stays green against local Supabase while production still runs on Supabase; zero `@supabase` imports remain in `apps/web/{app,lib,components,proxy.ts,tests/e2e,tests/captures}`.**
- **2026-12-03 (W13 Q1–Q6 follow-up, Ahmed): all six W13 recommendations implemented:**
  - **Q1 (refresh reuse grace)**: `identity` stores the rotated session sealed (`AES-256-GCM` under `identity-totp-key`, AAD bound to `token_hash`) in `identity.refresh_tokens.grace_session` (`0007_refresh_grace.sql`); reuse within 10 s returns the same next session (handling multi-replica bursts), reuse after 10 s revokes the session family (`refresh_token_reused`), and `purgeSecurityData` nulls expired grace blobs.
  - **Q2 (transactional emails)**: `NotifyService.SendTransactional` (`0002_transactional_email.sql`) owns `university_request`, `org_invite`, `uni_admin_invite`, and `fair_invite`, draining through Azure Communication Services bypassing the 60/day notification cap (as `ops_alert` does); `apps/web/lib/email/{send,brevo}.ts` removed so zero Brevo calls remain in `apps/web`.
  - **Q3 (Turnstile on marketing forms)**: `requireCaptcha` shared in `@skilient/platform` and enforced by `people` (`RequestUniversity`) and `market` (`SubmitSalesLead`) using Key Vault `turnstile-secret-key`; `apps/web/lib/security/turnstile.ts` keeps only the public site key.
  - **Q4 (agreement "What changed")**: `GetGateStateResponse.has_accepted_before` (same 1-trip SQL query, also carried in access-token `gate` claims) drives `/agreement`'s update banner accurately for Google sign-ups and newly published versions without touching golden-tested `readGateState`.
  - **Q5 (revocation cache on production hosts)**: `packages/host/src/boot.ts` starts `createRevocationCache` when `boot(env, { revocations: true })` runs in `serve()` with `USER_TOKEN_JWKS_URL` and a database, attaching it to `createUserTokenVerifier` and stopping it cleanly on `SIGTERM`/`SIGINT`.
  - **Q6 (shared verify/PDF rate limits)**: `CredentialsService.CheckRateLimit` enforces `cv_verify` (30/min per IP hash) and `cv_pdf`/`record_pdf` (5/min per signed-in user) in `platform.rate_limit_events` across all web replicas; `apps/web/lib/security/local-limit.ts` deleted.

### W14 (cutover tooling)

- **2026-12-04 (W14): `tools/cutover/table-map.yaml` maps all 263 tables ever created in `apps/web/supabase/migrations/` (256 live + 7 dropped in earlier Supabase migrations), plus `auth.*` (5) and `storage.objects` (1), with split rules for `public.events` / `public.event_registrations` / `private.event_secrets` (society events -> `community`, university events -> `market`, university check-in secrets dropped) and a Vitest completeness test (`tools/cutover/test/table-map.test.ts`) that fails if any migration table, `pgmq` queue, or `pg_cron` job is unmapped or points to a missing service table.**
- **2026-12-04 (W14): shared schema-agnostic import helper (`@skilient/platform/import`) powers `services/<name>/src/store/import.ts` across all 13 data services.** Why: every service writes strictly its own schema under its own DB role (`svc_<name>`), keeping `skilient/no-foreign-schema` clean while automatically handling `OVERRIDING SYSTEM VALUE` + sequence advancement (`setval`), `bytea` hex encoding, and self-referential FK ordering (`parent_id`, `reply_to_id`, `corrects_id`).
- **2026-12-04 (W14): implemented the Azure Communication Services Event Grid delivery webhook (`apps/web/app/api/webhooks/email/route.ts`, `apps/web/lib/monitoring/acs-webhook.ts`) answering `SubscriptionValidationEvent` and forwarding `EmailDeliveryReportReceived` (`Delivered` / bounced statuses) to `TrustService.RecordEmailSignal` with zero PII.**
- **2026-12-04 (W14): deferred two optional journey-handoff items to W15:** (1) moving CV/Record PDF rendering from `web` into `credentials`' render job — web's synchronous Chromium renderer already passes all 8 ATS PDF tests and `cv`/`record` E2E specs, whereas bundling Chromium into the distroless service image adds ~400 MB and RAM pressure to the $57 floor; (2) adding extra cross-service owner RPCs for `/ops/users/[id]` tabs and full view-as page documents (trust-status Q3) — `users-view-as.spec.ts` already passes on trust's half and the extra tabs are post-cutover polish.
- **2026-12-04 (W14 review): keep the PRD box "Old CV and Record codes verify; new ones verify with the same public key file" unticked until codes copied from a production database verify against `apps/web/docs/signing-keys/` and `/.well-known/skilient-cv-keys.json`.** Why: the local rehearsal only verified synthetic codes it signed itself with a newly generated key, not real pre-cutover production codes.
- **2026-12-04 (W14 deploy): the database access for `deployApps=true`.** Each container signs in to Postgres as its managed identity (`DB_ENTRA_USER`) and switches to `svc_<service>` at connection start; its identity holds only `SET` on the roles of the services it hosts (`DB_GRANTS`, built in `deploy/modules/apps.bicep` from the same lists as `SERVICES`). `skilient-jobs-id` is the server's Entra admin (`deploy/modules/pg-entra-admin.bicep`), because only an Entra admin can create Postgres users for managed identities; the migrate job (`packages/host/src/migrate-all.ts`) creates them by object id, then runs schemas, roles and migrations as the password admin `skilientadmin`, whose password the jobs read from Key Vault `postgres-admin-password`. Why: the server is private, so nobody can run setup SQL by hand; an Entra admin does not own the `skilient` database and cannot create schemas in it; tested on Postgres 17 (`packages/host/test/migrate-all.test.ts`: the switch, the refusal of an ungranted role, idempotence) and with the built image against a throwaway Postgres.
- **2026-12-04 (W14 deploy): images.** One services image for core-a, core-b, realtime and every job (`JOB=migrate|batch|render|harvest`; `jobImage` = `serviceImage`, no separate jobs image), and `apps/web/Dockerfile` (Next.js standalone, Debian slim with `libnss3` and `libexpat1` so the bundled Chromium prints PDFs; checked in the image). The web build has its own `apps/web/Dockerfile.dockerignore` so env files and keys never enter it; the root `.dockerignore` stays the services image's. `.github/workflows/images.yml` builds and pushes both by hand with the workflow's token. `AZURE_CLIENT_ID` added to core-b, realtime and the jobs (user-assigned identities need it for Key Vault and database tokens; only core-a had it).
- **2026-12-04 (W14 deploy): gitleaks false positives allowed by fingerprint.** A prose comment on line 7 of `tools/cutover/scripts/local-rehearsal.ts` (commit 8809cd6, a list of what the rehearsal seeds) matched generic-api-key; it is not a credential. Its fingerprint is in `.gitleaksignore`, with the two notes of commit ad617b9 that quoted the phrase. Notes about a finding name the file and line, never the matched text.

### Production cutover (2026-12-05 / 2026-12-06)

- **2026-12-05 (cutover): Postgres `max_connections = 100` in `deploy/modules/data.bicep` and Azure pool `max: 2` in `packages/host/src/boot.ts` (down from 5), with old Container App revisions deactivated after every rollout.** Why: `Standard_B1ms` defaults to 50 connections and `activeRevisionsMode: 'Multiple'` kept old revisions holding pools during rollouts, triggering Postgres `53300`. Before scaling above 1 replica, enable PgBouncer (check `LISTEN` and `SET ROLE` against transaction pooling) or upgrade the DB tier.
- **2026-12-05 (cutover): `skilient-realtime` external ingress `targetPort` moved from `8080` to `8081` (`deploy/modules/apps.bicep`).** Why: port `8080` is h2c-only (ConnectRPC), while `/readyz` and WebSocket `GET /realtime` run on HTTP/1.1 port `8081`; `transport: 'auto'` sending HTTP/1.1 to `8080` caused Envoy `502 protocol error`.
- **2026-12-05 (cutover): `services/identity` sends auth emails via Azure Communication Services (`acsMailer` in `services/identity/src/deps.ts`, `security@skilient.com`, managed identity) automatically whenever `NOTIFY_EMAIL_ENDPOINT` is set, and falls back from `IDENTITY_APP_URL` to `APP_URL` (`services/identity/src/captcha.ts`).** Why: `identity` previously only supported Brevo/Mailpit and fell back to `memoryMailer` in Azure, silently dropping signup/reset emails; `coreA` already holds `NOTIFY_EMAIL_ENDPOINT` and the `commsEmailOwner` role (`09976791-48a7-449e-bb21-39d1a415f350`, to be narrowed to a custom role later).
- **2026-12-05 (cutover): `skilient-core-a` receives `GOOGLE_CLIENT_ID` (`webGoogleEnv`) and `IDENTITY_APP_URL`, `skilient-web` receives `GITHUB_APP_CLIENT_ID` alongside `GITHUB_APP_SLUG`, and `apps/web/lib/security/turnstile.ts` falls back to `NEXT_PUBLIC_TURNSTILE_SITE_KEY`.** Why: `identity` needs `GOOGLE_CLIENT_ID` to verify Google OAuth callbacks; `web`'s GitHub Connect config requires both slug and client ID; Next.js only inlines `NEXT_PUBLIC_*` build args when referenced by that exact name.
- **2026-12-05 (cutover): production Supabase data cutover ran via a temporary Alpine SSH-tunnel Container App (`skilient-jump`) inside `skilient-env` (deleted immediately after), instead of a VM.** Why: `skilient-pg` is VNet-private and the sponsored subscription had `SkuNotAvailable` VM capacity restrictions in `uaenorth`; tunneling through `skilient-env` kept all Supabase credentials strictly in the operator's local shell. Added `sslmode=require` handling in `tools/cutover/src/cli.ts` and 3x retry / concurrency `2` in `tools/cutover/src/file-sync.ts`.
- **2026-12-06 (cutover): canonical apex domain `https://skilient.com` enforced via Cloudflare `www.skilient.com/* -> 301 https://skilient.com/${1}` (preserving query string), custom domain TLS bindings declared in `deploy/modules/apps.bicep`, origins restricted to Cloudflare's 15 IPv4 ranges (`deploy/main.bicep`), and `web`'s `REALTIME_URL` pointed to `https://realtime.skilient.com`.** Why: host-only session cookies and `IDENTITY_APP_URL` expect apex `skilient.com` (preventing `no_session` / `redirect_uri_invalid` on `www.`); declaring `customDomains` stops Bicep deploys from wiping TLS bindings; routing `/api/health`'s realtime probe through `realtime.skilient.com` lets `skilient-realtime` stay strictly locked to Cloudflare IPs (`403` direct).
- **2026-12-06 (cutover): raised `work().connectGithub` RPC timeout from the 2 s default to `8s` (`apps/web/app/api/github/callback/route.ts`).** Why: 2–3 sequential GitHub API calls from UAE North take ~2.5 s, causing a false `github=failed` timeout banner even when `work` succeeded and started harvesting.
- **2026-12-12 (Ahmed): previews and staging.** Every pull request from the repository gets `https://pr-<n>.skilient.com`, rebuilt on push and deleted on close; every merge to `main` redeploys `https://staging.skilient.com`. Both sit behind Cloudflare Access with synthetic data only, on demand, aiming at about $5 a month. Why: there was nothing between a laptop and production. Design in `docs/azure/preview-envs.md`.
- **2026-12-12 (previews): a separate resource group with its own unpeered virtual network, not a subnet in `skilient-vnet`.** Why: production's `network.bicep` declares its subnets inline, so its next deploy would try to remove a preview subnet; a separate network also means a preview cannot reach production's database at all. Costs $0.50 a month more (its private DNS zone).
- **2026-12-12 (previews): production's Bicep is left unchanged; previews have their own templates (`deploy/preview/foundation.bicep`, `instance.bicep`) that reuse `network`, `observability`, `data` and `pg-entra-admin`.** Why: parameterising `apps.bicep` would risk a production what-if diff for no gain; the plan's step 1 was dropped.
- **2026-12-12 (previews): one stoppable B1ms (`skilprev-pg`) holds a database per preview (`pr_<n>`, staging `main`); every container scales to zero; the server stops three hours after the last deploy and nightly.** Why: storage ($4.19) is the only fixed cost. The migrate job creates the database (`DB_CREATE=1`) and `preview-db-drop` removes it, both refusing anything but `SKILIENT_ENV=preview` with a preview name; previews set `DB_POOL_MAX=1` (new; default stays 2) and are capped at three at once.
- **2026-12-12 (previews): one core container hosts all 13 data services in a preview.** Why: half the containers, and every call is in-process; production's two-core split is unchanged.
- **2026-12-12 (previews): GitHub Actions deploys previews through an OIDC federated credential scoped to `skilient-preview-rg`; production deploys stay manual.** Why: no CI credential can reach production. GHCR pull tokens and the Cloudflare DNS token live in the preview Key Vault, not in GitHub secrets.
- **2026-12-12 (previews): demo accounts use the E2E fixtures' published password, and identity's codes go to a shared Mailpit.** Why: the data is synthetic and Cloudflare Access is the gate; no real email leaves a preview. Turnstile, GitHub, Google, PostHog, Sentry and Web Push are off in previews.
- **2026-12-12 (previews): the cost estimate is about $7 to $10 a month, not $5 to $8.** Why: the private DNS zone and realistic server hours; the budget alerts fire at $5 and $10.
- **2026-12-12 (UI overhaul): transitioned the app and marketing surfaces from Phase 14 warm brown/orange neumorphism to Obsidian Dark (`#09090d`) + Liquid Glass containers (`backdrop-filter` + specular rims, with `prefers-reduced-transparency` fallbacks) and a WCAG-verified Crimson-Red (`#e11d48`) to Electric-Blue (`#2563eb`) accent system (`defaultTheme="dark"`), keeping `/ops` in `.classic`.** Why: mentor & team review flagged dull colors, flat selected/unselected states, bare profile/section blocks, fixed-width sidebar, blank/unclickable `.epilogue` sections, and requested a click-to-enlarge leaderboard, centralized quiet feed tabs, and a compact `"What's cooking today?"` feed composer bar opening a Dialog.
- **2026-12-14 (Ahmed): the `azure` branch becomes `main`, staging deploys from `main`, and the previews land in the `ux-fixes` pull request (#151).** Why: production already runs the Azure code, while `main` still held the Supabase-era app.
- **2026-12-14 (Ahmed): CI no longer applies migrations or Edge Functions to the Supabase production project (`migrate-production` removed), and the old `main` is kept as `supabase-legacy`.** Why: production runs on Azure, and `azure` becoming `main` would have pushed to the retired Supabase project on every merge.
- **2026-12-14 (previews): one gitleaks false positive ignored by fingerprint: the public id of the Azure built-in role Key Vault Secrets User in `deploy/preview/foundation.bicep`.** Why: the same id is already ignored in `deploy/modules/apps.bicep`; it is not a credential.
- **2026-12-14 (previews): `DB_POOL_MAX` is 2 in previews, not 1.** Why: measured on the preview server, two of four core starts with 1 never finished (a consumer holds its service's only connection while calling another service in the same process); all four with 2 did. One awake core then uses about 40 connections, so about two previews can be awake together on `max_connections` 100.

## 2026-12-14 — December rework, part 1: removals (`docs/scope-2026-12-rework.md`, section 3)

- **2026-12-14 (Ahmed, scope rounds 3 and 10): skill swap, paths, proof tasks and code checks are removed, with their tables.** Forward-only migrations drop them: work `0013`, people `0005`, messaging `0003` (swap DM allowances), notify `0003` (notices, types, the "growth" category), trust `0003` (config keys, swap reports, code-check appeals), credentials `0003` (`taught` and `proof_task` kinds; none were ever issued), ranking `0003` (swap flags), market `0004` (Openings cards). PR #151's `0012_seed_starter_proof_tasks.sql` never ships. Why: Ahmed's scope for December 2026.
- **2026-12-14 (Ahmed, Q1): L4 already earned through a passed code check is kept in `work.code_check_passes`.** Its rows feed only the skill recompute and the "Code check passed" proof in the skill drawer. Why: nobody loses a level they earned.
- **2026-12-14 (Ahmed, Q2): the skill-level "AI-assisted" label is no longer shown anywhere (skill chips, the skill drawer, the CV, the CV's evidence, talent views).** `ai_assisted` stays in `work.user_skills` and in signed CV snapshots, unshown; work's `SkillLevel` and `SkillsOf` fields are reserved. A contribution's "AI-assisted (agent)" attribution and the `ai_pull_request` proof stay. Why: with code checks gone nobody could clear the label; the scope keeps the data, and changing the signed snapshot's shape would change every CV. The attribution names who wrote a contribution, which stays true.
- **2026-12-14: recruiters' "Has passed a code check" talent filter is removed.** Saved searches drop the key and the talent index drops `checked_skills` and `ai_skills` (market `0005`); the filter key is now refused like any unknown key. Why: it filtered on the retired feature and fed the retired label.
- **2026-12-14: 41 `WorkService` methods and their messages are deleted from `work.proto`, with retired fields reserved.** The contracts' breaking-change check reports these deletions on this branch by design: nothing calls them, and web and the services ship in one release. Why: keeping dead methods would be a workaround; Ahmed decides whether to merge past that one check.
- **2026-12-14: the platform scheduler's `register()` now deletes the schedules a service no longer lists.** Why: the retired jobs (`paths-weekly`, `proof-tasks-tick`, `swap-tick`, `code-checks-tick`) would otherwise keep their rows and wake the job watchdog.
- **2026-12-14: `ranking_flag.changed` is still published, with no consumer since work's flag copy was dropped.** Why: it leaves ranking's reference goldens untouched; a later change can stop publishing it.
- **2026-12-14: the cutover table map marks the 13 dropped work tables `dropped`; the Supabase stack (`apps/web/supabase/`, `apps/web/tests/worker/`) is left as frozen history until W16.** The web analytics test lists the retired server events itself, since the Supabase migrations it reads are frozen. Why: production runs on Azure; the old stack is not changed.
- **2026-12-14: people's next step for L2 now points at `/me/skills` ("Push your own code to a connected repository"), replacing the paths step; the Skill swap and Paths first-visit tips are gone.**
- **2026-12-14 (Ahmed, scope rounds 3 and 10): the faculty portal is removed.** `/teach`, `/ops/teachers`, `/faculty` (deleted, no redirect) and the venture Reviews tab are gone. Identity refuses every faculty signup (`faculty_portal_closed`); the faculty switch leaves `portals.enabled` as a new config version (trust `0004`), and `faculty` is reserved in identity's `Portals` and market's `PortalsStateResponse`. Why: Ahmed's call; nothing on the faculty side was ever built on the new backend.
- **2026-12-14: email domain kinds `faculty` and `both` are kept, now meaning domains university officials sign up with.** This departs from scope 3.1, which said to collapse them. Why: officials still sign up through those domains; collapsing them would need people and identity migrations for no change anyone sees.
- **2026-12-14: faculty accounts left in production are signed out by the web gate (`portal_closed`) until Ahmed deletes them.** The role value `faculty` stays in identity's enum and the services' copies until those accounts are gone; a follow-up removes it. Deleting them is Ahmed's step (production), not a migration: `docs/azure/faculty-accounts-deletion.md`.
- **2026-12-14: the closed university portal loses its faculty parts:** the teachers module and directory, the faculty spotlight block, the faculty dashboard area and teacher requests (market `0006`). Billing's `uni.faculty_panel` key goes too (Ahmed, 2026-12-14): billing `0003` takes it out of the university plans, grants and registry, and market `0006` drops its copy. The marketing plan lines no longer name it.
- **2026-12-14: hackathon judges were faculty and judged on `/teach/judging`, which is gone.** Market's judge methods stay behind the university-portal gate; web's judge calls were removed. Ahmed's answer: hackathons become events in part 3 and Skilient builds no judging (below). The `hackathon_judge` notice moves to category `university` and links to `/competitions/{id}`.
- **2026-12-14: faculty notice types and the faculty category are deleted (notify `0004`), the faculty tour goes (people `0006`), and staff metrics drop the faculty signup series.**
- **2026-12-14: "Faculty-confirmed", "Reviewed by faculty" and the Faculty label on endorsements are no longer shown.** The data stays, and so do the fields signed into issued CVs. Ranking's Luminary rule still reads a teacher endorsement until formula v3 drops the condition (Ahmed's answer, below).
- **2026-12-14: goldens for retired behaviour are edited to drop those cases.** Trust's `config` and notify's `prefs` and `push` goldens had failed since the first removal commit; they now match.
- **2026-12-14: `apps/web/tests/captures/pitch.capture.ts` is left as it is.** It seeds the old Supabase stack (port 54322) and can't run on the new backend; it goes with the Supabase files in W16.
- **2026-12-14: eight tests fail on `ux-fixes` (PR #151) without part 1 as well, and were left alone:** work golden `contributions > log_correct_confirm`, credentials golden `share links > cv`, people golden `friends > requests`, notify journey `push > a chat message pushes…` (both transports), ranking golden `flags > a rapid gain holds the published score…`, and content goldens `posts > create`, `posts > edit` and `feed > compute_stage` (the last three record the behaviour PR #151's image-only posts and seed-stage change, UX-103, replaced). Why: not caused by part 1; PR #151's goldens are its own to re-record.
- **2026-12-14: the E2E specs part 1 touches (auth, onboarding, marketing, marketing pages, ops shell, student portal, ventures, Explore, levels, endorsements, survey, notifications) fail the same 34 tests on `ux-fixes` without part 1.** Causes seen: the marketing pages stay dark when a test asks for light, axe `label-content-name-mismatch` on the account button, changed wording and timeouts in sign-in and onboarding, and a welcome test that fails 2 runs in 3 on both branches. Why: they come from PR #151's theme and UX changes; left for that work.
- **2026-12-14 (Ahmed): hackathons become events, and Skilient builds no judging.** In part 3 a hackathon is an event (with teams, in advanced mode); the organiser judges however they like and enters placements at close-out (`event_results`, as today), and results from verified hosts become Record `result` entries as today. Market's university hackathons, `competition_judges`, the judge methods and the `hackathon_judge` notice retire in part 3. Why: Ahmed, "judging and everything else go into organiser's headache."
- **2026-12-14 (Ahmed): Luminary no longer needs a teacher's endorsement or a hire.** Ranking formula v3 (part 3) drops the condition and the `teacher_or_hire` next-tier requirement; Luminary becomes total score and top share only. Why: teachers can no longer endorse and hires need the closed recruiter portal, so the tier was out of reach.
- **2026-12-14 (Ahmed): recruiters' skill competitions stay off.** They are not hackathons and do not become events; they stay in `market` behind the recruiter-portal flag, as they are. Why: Ahmed's answer to part 1's follow-up question.
- **2026-12-14: part 2 extends `PublicPost` instead of adding a method.** A University-audience post now returns a teaser (author, first line, first photo's path and size, counts) and a Global post its first three top-level comments, in the same single query; no new endpoint, so no new budget line. Why: one read per page, and the old method already owned "what a visitor may see of a post".
- **2026-12-14: the teaser's blur is made on the server.** `post-media` is a public container, so web fetches the University post's first photo (only from our own media origin, 3 s, 10 MB cap), shrinks it to a 24 px image with sharp and sends it inline; the photo's address never reaches the browser. Why: sending the real URL with a CSS blur would let anyone read the University-only photo.
- **2026-12-14: the photo viewer is an intercepting route** (`app/(app)/@modal/(.)post/[id]/photo/[n]`) over the feed, and `/post/[id]/photo/[n]` is its own page on a direct visit or reload; chat images, venture update images and event covers open the same stage in a dialog without comments. Why: the scope's "preview with comments on the right" needs a shareable address and Back to close, which a route gives and a plain dialog doesn't.
- **2026-12-14: the `@modal` slot's catch-all makes every path a page to `@next/next/no-html-link-for-pages`,** so four unit tests that use a plain `<a>` on purpose carry a disable line with the reason, and the CSP-sweep coverage test skips parallel-route slots (they render only inside other pages). Why: both are artefacts of the slot, not real links or pages.
- **2026-12-14: the survey's answer latency counts from when the question appears** (the qualified view), not from when the post first came on screen. Why: the question now appears only then, so the 0.8 s check keeps its meaning (a tap faster than a person can read the question).
- **2026-12-14: part 2's touch targets are written in pixels** (`min-h-[24px]`, `size-[44px]`). PR #151 set the root font size to 93.75% (15 px), so Tailwind's `min-h-6` is 22.5 px and `size-11` is 41.25 px, below WCAG 2.5.8's 24 px and the PRD's 44 px; axe failed the post card's time link and the photo panel's links. Only the files part 2 touches are changed; the same shrink applies across the app and is PR #151's to settle (fix the scale, or move the targets to pixels everywhere).
- **2026-12-14: two label mismatches from PR #151 fixed because they failed every feed accessibility check:** the sidebar profile links are named by their visible name and handle plus "your profile" (an `aria-label` only when collapsed to the avatar), and the search button's name is "Search or jump to… Ctrl K" (no brackets), so the visible text is inside the name (WCAG 2.5.3).
- **2026-12-14: touch targets are written in pixels across the whole app** (`min-h-[44px]`, `size-[44px]`, `min-h-[24px]`, `min-w-[24px]`), not only in part 2's screens. Why: PR #151's 15 px root font shrank Tailwind's `-11` and `-6` steps below the 44 px and 24 px minimums everywhere (Ahmed, "yes fix them").
- **2026-12-14: the tour's "Write your first post" step opens the composer.** PR #151 made the composer a dialog behind a button, so the step now clicks a button anchor instead of focusing it. Why: focusing the button left the student on a closed composer.
- **2026-12-14: browser tests choose light or dark through the stored theme** (`pickScheme` in `tests/e2e/support.ts` writes `localStorage.theme`), not by emulating the device's colour scheme. Why: PR #151 made the app dark by default and follows the stored choice, so emulation alone never showed the light theme.
- **2026-12-14: browser tests run against a build made with the E2E stack's `webEnv`** (`NEXT_PUBLIC_REALTIME_URL`, `NEXT_PUBLIC_MEDIA_URL` are fixed at build time). Why: a build without them has no realtime and mismatched media links.
- **2026-12-14: 9 browser tests still fail after the composer, theme and wording fixes** (comments, posts ×2, societies ×2, student-portal ×3, survey). Most find a page's content twice in the document during a full parallel run (posts, the welcome screen), and the check-in headcount doesn't update; neither repeats when the same steps run alone. Best guess: a refresh after a server action renders a second copy of the page under load. Left for Ahmed after two attempts, per CLAUDE.md.
- **2026-12-14: part 3.1, a student hosts an event as themself through the same community methods.** `SaveSocietyEvent` gains `as_me` (with `society_id` empty) and `cohost_usernames`; events get `host_user_id` and a generated `host_type`, `society_id` becomes nullable (community `0005`). Why: one set of event rules, seat locks, check-in and close-out for every host; organisations (part 3.4) add `host_org_id` the same way.
- **2026-12-14: the 14-day account rule counts from `community.members.joined_at`, a new column backfilled with the earliest of `joined_at` and `updated_at`.** Why: community holds no account creation date and may not read identity's schema; the copy is set when people's `profile.created` reaches community. Existing accounts may read a few days younger than they are, never older.
- **2026-12-14: community now consumes `config.changed` for `societies.limits`, `events.ticket_limits` and the new `events.limits` (`{"student_upcoming":3,"student_account_days":14}`, trust `0005`).** Why: staff change limits in `/ops/config`, which trust owns; community kept its own seeded copy that `/ops` could not reach.
- **2026-12-14: a student host's cover goes in `society-media/{their user id}/`.** Why: media's `society-media` folder is a group folder that the owning service checks, and community checks the folder is the host's (a society's id or the student's own); a new bucket would only duplicate the rules.
- **2026-12-14: content accepts an event post with no society only when the caller is community** (`callOf(ctx).caller`). Why: a student's event post is posted as the student, but people must not make event posts by hand through `CreatePost`.
- **2026-12-14: an event open beyond the host's university (chosen universities, all students) posts to the Global feed; my university and groups stay University.** Why: otherwise students at the chosen universities could register but would never see the post.
- **2026-12-14: anyone with a pending co-host invitation (the student, or an officer of the invited society) can open the event page, drafts included, and answer there.** Why: the invitation notice already linked to the page, but nothing on it let a society answer, and a student from another university or an invitation to a draft got "not found".
- **2026-12-14: the event form opens as a short form for every host, societies included; "More options" opens the seven steps, and an event that uses any of them opens there.** The short form also asks the event type (the scope lists title, cover, when, where, audience, seats, description). Why: the type is required and drives the `/events` filter; a default would file every student event as "Social".
- **2026-12-14: a publish that fails after the draft is saved now stays on the form with the reason.** Before, it showed the reason and immediately moved to the manage page, where it was gone; a new account's "14 days" refusal would never have been read.
- **2026-12-14: notify's push journey fails because PR #151 (`UX-081`) stopped chat messages creating notices, and pushes ride on notices.** So chat messages no longer push to phones at all. Left for part 5 (chat), which needs chat pushes without bell notices; flagged to Ahmed.
- **2026-12-14: part 3.2, a guest is an `event_registrations` row with no `user_id`, pointing at `community.event_email_attendees`** (one row per event and address, now with the guest's `name` and `erased_at`). Why: walk-ins added by email already live in that table, and close-out already lists them for the claim email, so guests need no second table of addresses and are listed as walk-ins once checked in.
- **2026-12-14: who may register without an account follows the event's audience** (Ahmed, Q42): "Anyone" (a new audience, `scope: public`) takes any address; students at any university take any address whose domain is a university's; chosen universities or my university take those domains; departments and batches take nobody. Team events and paid events take no guests: teams need accounts, and paid tickets wait for 3b.
- **2026-12-14: the guest's email code comes from identity, through two new methods only community may call (`SendAddressCode`, `CheckAddressCode`).** Why: identity already has hashed codes, five tries, expiry, the outbox and per-address limits; community keeps only the unfinished form (`community.guest_codes`, 15 minutes), never a code. Limits: Turnstile, 5 codes an hour per address (identity), and `events.guests` (5 forms an hour per address, 20 per network, a new trust config key copied to community).
- **2026-12-14: a guest's link is `SKG1.<registration>.<32 hex>`, an HMAC from the event's own secret; nothing extra is stored.** It opens the ticket page, the calendar file, cancel and emails off. Like a ticket sent by email, a forwarded link forwards the ticket; it stops working when the guest's data is erased.
- **2026-12-14: guest addresses never go in the event log** (`appendEvents` refuses personal data). `event.registered` carries `guest: true` and the registration id; `event.reminder_due` carries `guest_registration_ids`; notify reads names and addresses when it sends, through community's new `GuestContacts` (callable by notify only), as `guest_event` emails.
- **2026-12-14: guests get emails for their status (registered, waitlist, approval, moved in), reminders, host messages, changes and a cancellation; "turn reminders and messages off" stops reminders, messages and changes only.** Why: a guest has no bell; but a status change or a cancelled event must always reach them.
- **2026-12-14: when a student finishes onboarding with a confirmed address that registered as a guest, those registrations move to their account** (community's copies consumer reads confirmed addresses from identity's `EmailsOf`). An address that already has an account can't register as a guest (`guest_has_account`): sign in. Gmail guests, who can't sign up as students, wait for "Claim with another email" in part 3.3.
- **2026-12-14: hosts see a guest's name and address** (Ahmed, Q18): the registrations list with a "Guest" badge, the CSV's new "Guest email" column and check-in search; the form tells the guest before they send. A guest checks in by their ticket's QR or by search ("Guest · name"); approval decides by registration id.
- **2026-12-14: guests' names and addresses are erased 180 days after the event ends** (`events.guests.keep_days`), by the close-out tick; the registrations stay for counts.
- **2026-12-14: signed out, `/events/<id>` shows the whole page for an "Anyone" event and a teaser otherwise** (title, cover, when, host, university; no place, description or link; `noindex`), with the sign-up bar; its Open Graph image is locked unless public. The gate lets visitors reach the event page, `/guest`, `/guest/calendar` and the image.
- **2026-12-14: the user agreement is not changed in part 3.2.** Guests accept no agreement; the form states what the host sees and when it is deleted, and links the privacy notice. A sentence for the privacy notice (guest registrations: what is kept, who sees it, 180 days) needs Ahmed and counsel, because publishing a new version makes every account accept it again.
- **2026-12-14: the host's "checked in" count includes guests who registered, but not walk-ins added by address**, as before part 3.2. Why: walk-ins were never counted there (the recorded goldens show it), and counting them would show more people checked in than registered.
- **2026-12-14: the E2E stack sends only identity's email to Mailpit; notify's email has no endpoint there**, so browser tests can check a guest's code email but not their registration email. notify's email journey covers the guest emails.
- **2026-12-16: part 3.3, signed event certificates appear automatically in a profile's Credentials section (`CredentialsService/ProfileCertificates`), merged with `work`'s approved credentials in one call each (no loop).** Labelled with host and `"Verified"` (verifiable at `/verify/[code]`), and the owner can hide one from their profile through `SetRecordDisplay` without losing it from their Record.
- **2026-12-16: "Claim with another email" (`CredentialsService/StartClaimEmail` and `ConfirmClaimEmail`) reuses identity's `SendAddressCode` / `CheckAddressCode` (`purpose = "claim_address"`, now callable by `credentials` as well as `community`), refuses addresses belonging to another confirmed account (`claim_email_taken`), moves held entries for that hash, and publishes `record.email_claimed` (hash only, no raw email) so community links guest registrations under that hash.**
- **2026-12-16 (Ahmed, scope rounds 11 and 12): ranking formula v3 (`trust` `0007_formula_v3.sql`, `ranking` `0004_formula_v3.sql`) adds `record.attended = 5` for sealed `attended` and `completed` event certificates from verified hosts (one per event via `record.sealed`'s new `source_id`, inside the 30-day host verification hold, 50-point host cap and 100-point Record cap), and drops Luminary's `teacher_or_hire` condition.** Deliberate note on "Never sell rank": Skilient sells no rank and paid tickets carry no bonus over free tickets; points come strictly from verified-host attendance within the small Record caps (Ahmed's explicit trade-off to reward verified event participation).
- **2026-12-16: part 3.4, outside organisations reuse `market`'s `organizations` and `recruiter` work-email accounts with two split capabilities: event hosting is open now (`/host`, `/signup/organiser`, `/org/events`, `/org/settings`, `/org/members`, `/companies/[slug]`), while recruiting (`/recruit/*`, talent search, jobs, contacts, API) stays behind `portals.recruiter`.** `market` publishes `org.status_changed` (to `community`, `credentials`, `ranking`) and active `org_id` on `org.member_changed` (to `identity` and `community`); unverified orgs may draft events (`community` `0007_org_hosts.sql`), publishing requires staff verification (`org_unverified`), and verified orgs issue Record certificates (`credentials` `0004_org_issuers.sql`) counted in ranking (`ranking` `0005_org_issuers.sql`).
- **2026-12-16: part 3.5, event and society chats live in `messaging` (`0004_event_and_society_chats.sql`, `threads.type` widened to `'dm' | 'group' | 'event' | 'society'`), fed by `community`'s `event.updated`, `event.registered` and `society.member_changed` events (never cross-schema queries).** Event chats auto-create on publish, auto-add confirmed signed-in registrants and host/co-hosts, turn read-only 7 days after the event's last session (`read_only_after`), allow registrants to leave without cancelling registration (`LeaveThread`), and let hosts/co-hosts pin, remove messages and mute members (`ModerateThread`); society chats mirror `society_members` and officers moderate. CLAUDE.md's "Never" rule is updated to "No group chats beyond venture, event and society chats." University hackathons and `market.competition_judges` are retired (`market` `0007`, `notify` `0006`); hackathons run as `event_type = 'hackathon'` events with host-entered placements at close-out, while recruiter skill competitions stay untouched behind `portals.recruiter`.
- **2026-12-16: part 3b, paid event tickets run on `billing`'s simulated gateway (`billing` `0004_ticket_payments.sql`: `host_payout_accounts`, `ticket_checkouts`, append-only `ticket_ledger_entries`, `payout_batches`; `trust` `0008_paid_tickets_config.sql`: `events.ticket_fee` starting at `rate_pct = 0` and `gateway_enabled = false`; `community` `0008_paid_tickets_gateway.sql`).** Host payout accounts keep only last-4 digits and provider reference (never raw CNIC), with dual-officer confirmation for societies; first paid event has 0% Skilient fee (Ahmed Q42); host chooses buyer-pays vs host-absorbs per event (Q49); whoever cancels bears the gateway fee (Q46); verified societies/orgs get 80% weekly early payout with 20% held until 3 days after event end while students/unverified hosts have 100% held until 3 days after (Q43/Q51); interim society receipt upload stays intact until `events.ticket_fee.gateway_enabled` flips after provider/lawyer/tax sign-off (Q52).
- **2026-12-16 (Ahmed, scope rounds 4 and 5): part 4, global student project ideas live in `work` (`0014_project_ideas.sql`: `work.ideas`, `work.idea_votes`, `work.idea_comments`, `work.ventures.idea_id`) with Reddit-style up/down votes (net score, default `Top this week`, ideas below `-5` collapsed behind `"Show anyway"`, not on own idea, 3 ideas/week limit).** Deliberate exception to CLAUDE.md's no-likes rule for posts: idea votes apply only to ideas and never touch ranking, the feed, Openings ordering beyond the ideas list, or anything paid. Ideas appear in `/ideas`, `/ideas/[id]`, Openings' `"Project ideas"` card and Explore's `"Project ideas"` tab — never in the Global feed and never signed-out (Ahmed Q23/Q24). `trust` `0009_report_target_idea.sql` adds `idea` reports and moderation removal.
- **2026-12-16: part 5, DM & chat overhaul (`people` `0007_chat_settings.sql`, `messaging` `0005_dm_overhaul.sql`, `realtime` presence, `notify` grouped chat push).** Adds `"Who can message me"` (`dm_policy` defaulting to `'university'`, Ahmed Q33) and `"Show when I'm active"` (`show_active`) in Settings → Chat; DM message requests allow one text message, no images, and no read receipt until accepted (`RespondDmRequest`, daily request limit 10); any single emoji grapheme reaction replaces the fixed 6 (Ahmed Q32); adds sent/delivered/seen (`MarkThreadDelivered`), inbox pins up to 3 (`PinThread`), archive (`ArchiveThread`), filter tabs, combined people+messages search, date separators, unread jump, swipe-to-reply, double-tap react, per-thread drafts, paste/drag images (1 per message; voice notes & files stay out per Q30/Q31), full-screen mobile chat, in-app new-message toast, iPhone `"Add to Home Screen"` prompt (Q36), and fixes PR #151 (`UX-081`) by sending grouped Web Push per chat (`tag: thread:<id>`) on `message.sent` without creating bell notices.
- **2026-12-16 (W15 load testing): load tests run inside Azure (`skilient-preview-rg`, DB `load`) via an in-VNet Container Apps job (`skilprev-load-runner`), with temporary `skilprev-pg` scaling, pre-signed Ed25519 load tokens, and an optional external Cloudflare Access browser vitals pass (`docs/load-test.md`).** Why: (1) local laptops (7.5 GiB RAM) and cross-internet runners cannot represent UAE North ConnectRPC + Postgres capacity, and running in-VNet via `skilprev-load-runner` eliminates Cloudflare/WAF interference on 100–1,000 VU API traffic while strictly isolating load tests from production (`skilient-preview-deployer` has zero permissions on `skilient-rg`, `migrate-all.ts` allows `load` only when `SKILIENT_ENV=preview`, and `tools/load/entrypoint.sh` refuses any database other than `load`). (2) Rather than paying for a permanent second Postgres server, `.github/workflows/load-test.yml` temporarily scales `skilprev-pg` (`Standard_B1ms` for `smoke`/`beta`, `B2ms` for `launch`, `D2ds_v4` for `busy`, `D4ds_v4` for `stress-1k`) with `DB_POOL_MAX=2..3` and `max_connections=100..600` sized for `core`'s 13 service pools + 1 revocation pool, and enforces an `if: always()` teardown job that drops DB `load`, deletes `skilprev-load-*`, resets `max_connections=100` before downgrading back to `Standard_B1ms`, and fails loudly if post-check does not confirm B1ms. (3) Default `LOAD_AUTH_MODE=preminted` signs 2-hour Ed25519 JWTs with the preview Key Vault key while keeping a ~2% real Argon2id `SignIn` slice (plus optional full `signin` mode) so high-VU runs measure application and database capacity rather than synthetic login hashing. (4) Core Web Vitals (`LOAD_MODE=vitals`) run externally on `ubuntu-latest` through a Cloudflare Access Service Token (`CF_ACCESS_CLIENT_ID` / `CF_ACCESS_CLIENT_SECRET`) against temporary `load.skilient.com` and auto-skip cleanly when those secrets are absent.
- **2026-12-28 (Ahmed): a native Android app, in Flutter (`docs/mobile/plan.md`). This reverses scope Q36 ("not now; PWA only").** Android first; iOS is not in this work. Version 1 is the student loop: welcome, sign-up, onboarding, feed, chat, notifications, events with QR tickets, Me, friends, explore and basic settings. Everything else opens skilient.com in a Custom Tab.
- **2026-12-28 (Ahmed): the app talks to an app gateway inside web (`apps/web/lib/app-gateway/`, `/api/app/*`; contract `docs/mobile/gateway.md`), not to the services.** Only `web` and `realtime` face the internet, and the gate and the server-side sign-in fields already live in web. The gateway enforces the gate itself (`appStage`, web's own `decideRoute`), reads only the `Authorization` header, passes an allowlist of student methods, and answers 404 unless `APP_GATEWAY=on`, which only `deploy/preview/instance.bicep` sets, so merging changes nothing in production.
- **2026-12-28 (Ahmed): app pushes go through Firebase Cloud Messaging with the payload encrypted to a key only the phone holds (RFC 8291, as Web Push).** Firebase becomes a provider outside Azure, beside Cloudflare, GitHub Container Registry, PostHog and Sentry. Google sees that a push was sent to a device, not what it says; the privacy notice needs a line about it (counsel).
- **2026-12-28 (Ahmed): Google sign-in in the app is by ID token (`SignInWithGoogleIdToken`), from Android Credential Manager.** Google refuses sign-in inside a WebView, which is why the last attempt failed. The token must carry the SHA-256 of a one-time value the app sends beside it, so a token seen on its own can't be used. `SignInWithGoogle` is unchanged.
- **2026-12-28 (Ahmed): Play Integrity replaces Turnstile in the app, with no captcha screen.** A `pi1:` token is checked by identity's `requireHumanCheck`; every other token still goes to `requireCaptcha`. Off until configured.
- **2026-12-28 (Ahmed): test builds are the `preview` flavor, sent through Firebase App Distribution and able to reach only a pull request's preview.** Checked twice: CI refuses a preview build that names a production host, and the app itself refuses at start (`AppEnv.checkHost`).
- **2026-12-28 (Ahmed): the oldest app build that still works (`min_build`) is read from web's environment (`APP_MIN_BUILD_ANDROID`) for now**, not from trust's config: it is one number, and a config key would be a production change.
- **2026-12-28: Phosphor's fonts are bundled in the app with generated constants (`Ph.house`), instead of the `phosphor_flutter` package.** The package extends `IconData`, which is final in Flutter 3.47, so it doesn't compile.
- **2026-12-28: `pointycastle` does the app's P-256 key agreement for push.** The `cryptography` package the plan names has no Dart implementation of it; it still does the rest (HKDF, AES-GCM).
- **2026-12-28: Google sign-in and Play Integrity in the app are a small Kotlin channel over Google's own libraries, instead of `google_sign_in` and a plugin.** `google_sign_in` takes a nonce once per process, and a sign-in needs a new one each time; the one Play Integrity plugin found was last released in 2024.
- **2026-12-28: `contracts:check` compares a digest where Dart isn't installed.** The Node-only CI jobs can't regenerate the Dart contracts, so a changed contract fails there on the digest in `apps/mobile/lib/gen/contracts.sha256`; `mobile.yml` regenerates and compares.
- **2026-12-28: each Google ID token signs in once.** Its nonce is spent as a 24-hour rate-limit hit in identity, so someone who captured the whole request can't send it again while the token lives.
- **2026-12-28: identity starts without Google's client secret only in a named environment that isn't production.** Previews hold just the public client id, which is all the app's sign-in needs. Production's Bicep doesn't set `SKILIENT_ENV`, so an unnamed environment counts as production and a missing secret still stops the start.
- **2026-12-28: Play Integrity also needs `oauth2.googleapis.com`**, for the service account's access token, beside the host the plan names. It stays off in previews: Play recognises only builds it distributes itself, so it would refuse App Distribution's.
- **2026-12-28: a preview APK that holds the Cloudflare Access token is never attached to a workflow run; it goes only to Firebase App Distribution's testers.** This repository is public, so anyone signed in to GitHub can download a run's artifacts, and that token opens every pull request's preview. Until the token exists the APK is attached. This narrows plan §2, which wanted both.
- **2026-12-28: App Links cover only pages the app has a screen for** (`/post/<id>`, `/events/<id>`, `/events/<id>/ticket`, `/chat/<id>`), not all of `/events/*`: the wider pattern would catch pages the app opens on the website and send people round in a circle.
- **2026-12-28: the app compiles against Android SDK 37 with AGP 9.1.1**, above Flutter 3.47's own 36, because `flutter_local_notifications` 23.2 asks for it. The target stays Flutter's.
- **2026-12-28: in the app, a password alone never reaches past the two-factor step.** The gateway lets an account that owes its code call four methods only, so account deletion and the agreement wait for it. Web's pages do the same by redirecting.
- **2026-12-28: the gateway doesn't pass on the app's deadline or a dropped connection.** They would count as a service's failures in the circuit breaker that web's process shares with every page.
- **2026-12-28: the app registers with Firebase's token (`getToken`), which the plugin marks deprecated.** Its replacement gives an installation id, which would change `SaveAppDevice` and notify's sender; worth doing before the token API goes away.
- **2026-12-28: turning pushes off or signing out deletes the phone's push key before anything else**, so pushes become unreadable at once, even without a connection.
- **2026-12-28: "Continue with Google" works without ticking the agreement.** An existing account needs no tick, and a new one accepts on the agreement page, which nobody can pass without accepting.
- **2026-12-28: a notification or link that arrives before someone is signed in waits, and opens once they are in**; where they were going also survives two-factor and the agreement, as on the web.
- **2026-12-28: a push that fails because of Google or our own set-up never counts against a phone.** Web Push drops a device on a 4xx; doing the same for a wrong key or project would delete every phone. Those failures stop the run's app pushes and wait for the next. The browser channel's rules are unchanged, and each channel is retried for its own failures only.
- **2026-12-28: the app tells notify about its phone again once a day**, because notify drops one after five failures in a row and would otherwise never hear of it again.
- **2026-12-28: five gitleaks findings in the Android app's tests are ignored by fingerprint.** They are the alphabet as a made-up reset token, the example key RFC 8291 publishes, and a made-up idempotency id; none is or ever was a credential.
- **2026-12-29: the app's crash reports carry error types, not messages, unless Dart or Flutter wrote the message.** An error can quote what it failed on (a `FormatException` holds the text it couldn't read), and Flutter describes the widgets around an error with the text they show. Everything else web scrubs is left out too, and requests, taps and screens are never recorded.
- **2026-12-29: unsent chat messages and their photos are kept in the app's private folder** and sent again under the same idempotency key, in the order they were written. After 20 hours one needs a tap, because the server forgets keys after 24. Signing out deletes them with the drafts.
- **2026-12-29: chat in the app differs from the web in three small ways:** deleting a message asks first (web's four-second Undo never deletes if the app is closed), an incoming request shows Accept and Decline in place of the composer, and messages missed in a long gap show as a marked hole that fills when someone reaches it.
- **2026-12-29: the last 10 opened tickets and 8 recent searches are kept in the phone's encrypted storage**, marked with whose they are, and deleted when the session ends, however it ends. A ticket shows when it was last updated.
- **2026-12-29: the app tries a failed read twice more only when the connection or our side was at fault**, never after a refusal. Riverpod's default repeats any failure ten times, which would keep a rate limit from clearing.
- **2026-12-29: in the app anyone's profile offers Message, and messaging decides who gets through** (`dm_policy`, part 5). The web still disables the button for people who aren't friends, which that part made out of date.
- **2026-12-29: the last Home page is kept in the app's cache folder under its owner's id, and post drafts in encrypted storage**; both go at sign-out.
- **2026-12-29: sharing a post can be undone for 15 seconds in the app, messaging's own limit** (the web offers 10).
- **2026-12-29: the app has no working default for its core.** `lib/providers.dart` holds no fakes: tests set them in `test/flutter_test_config.dart`, and `main` must bring every real part, so a forgotten one stops the app instead of signing anyone in on a fake.
- **2026-12-29 (Ahmed): a student's feed holds 150 posts (`feed.window.feed_size`, content's default, trust `0010_feed_size.sql`).** Recent posts (7 days, 14 for Shipped) rank as before and always come first; when there are fewer than 150, the best older posts fill the rest; when there are more, the lowest-scoring leave the feed first, then the oldest. Posts only leave the feed: nothing is deleted, and they stay on profiles. Replaces PRD 5.28's "a post older than 7 days never appears in the ranked feed" and the 300-post `candidates` cap (still accepted in the setting, no longer read). A new key rather than a smaller `candidates` because cutover imports today's stored 300. The pool behind it is the window or the newest `score_pool` (1,000) posts of the audience, so a feed holds fewer than 150 only when the reader can see fewer than that (or on a rare filter tab).
- **2026-12-29 (Ahmed): a dot clears once you open the place it points to.** Opening `/notifications` reads them all (the "Mark all read" button went; what was new stays marked for that visit); opening `/friends` or `/requests` marks what is waiting as seen (`MarkFriendRequestsSeen`, `MarkRequestsSeen`, `seen_at` on people's `friend_requests` and work's `applications` and `venture_invites`), while the requests stay pending and stay in the to-do counts. Work publishes `ventures.new` (unseen) beside its pending counts.
- **2026-12-29: messaging sends the chat badge whenever a count drops, not only on a new message** (reading, muting, answering a request, archiving, leaving, a deleted message, a block). Why: nothing told the nav a chat had been read, so the dot stayed until the next message. A message request is now marked read when opened (the sender still can't tell until it is accepted), and declined requests and archived chats no longer count.
- **2026-12-29: for 5 seconds after an owner (or the page itself) gives a count, the browser keeps it over `/api/shell/badges`.** Why: that read uses people's copy, which trails the owner by a moment, so a cleared dot came back on the next page. The tab listens once per account, not once per page, and reads the counts again a second after its socket subscribes (and after the 5 seconds, if the two disagreed): a message that landed while a page was still connecting showed no dot until the next page.
- **2026-12-30: a tab's realtime parts share one connection attempt, and a failed token request is tried again with the same backoff as a dropped socket.** Why: each part that subscribed while the token was being fetched opened a socket of its own, so a page held three; only the newest was ever used or closed when the tab was hidden. With one attempt for everyone, one failed request must not leave the tab without live updates.
- **2026-12-29 (Ahmed): a message's actions sit behind three dots beside the bubble** (`components/chat/message-menu.tsx`), shown on hover or focus with a mouse and always on touch. The "new messages" divider also moved to `--signal-ink`: its old red failed the contrast check in `chat-extras.spec.ts` on `main`.
- **2026-12-29: the address in verify links and QR codes falls back to `NEXT_PUBLIC_APP_URL`.** Why: the Azure images and every deploy workflow set only that name, while the code read only `NEXT_PUBLIC_SITE_URL`, so their QR codes opened `http://localhost:3000`.
- **2026-12-30: the app's gateway waits longer than platform's 2 seconds: 10 s for sign-in calls, and 80 s for every call on a preview** (`apps/web/lib/app-gateway/patience.ts`; the app itself waits 90 s there). Why: identity sends its new-device email before it answers, and a preview's services and mailbox sleep, so a sign-in that had worked was shown as a failure.
- **2026-12-30 (Ahmed): a demo world for pitch screenshots, on the pull request's own preview.** 500 invented students, 30 societies, 50 events and 150 posts, asked for with the label `demo-world`; other previews keep their five students. NUTECH and nine other real universities, one fictional main student, English posts and mixed Roman Urdu chats, professional and academic in tone. Why: screenshots for an incubator and competition deck need a busy platform, and every preview should not pay for one. Design in `docs/azure/preview-envs.md`.
- **2026-12-30: the demo world's photos are listed by address, not committed.** Why: the repository is public, and free stock licences allow use in a product but not handing the files on as a collection.
- **2026-12-31: market may call community's `NoticeFacts`, beside notify.** Why: Openings reads event, round and society titles through it (W11), but community's caller list named only notify, so every read was refused and the events and inductions cards, lists and "This week" were always empty. Market asks for titles only; the refusal is swallowed so one owner's outage can't take the page down, which is what hid this. A journey test now covers both cards.
