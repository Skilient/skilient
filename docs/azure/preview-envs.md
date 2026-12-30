# Previews and staging

Every pull request from this repository gets its own copy of Skilient at `https://pr-<n>.skilient.com`. It is rebuilt on every push and deleted when the pull request closes. `main` is the same thing at `https://staging.skilient.com`, redeployed on every merge. This needs the Azure code to be on `main` (decision 2026-12-14); scheduled and manual workflows (Sleep, reset) also run only from the default branch. All of it sits behind Cloudflare Access, holds synthetic data only, and is meant to cost **about $7 to $10 a month** (decisions 2026-12-12).

## How it is built

| Piece | What | File |
| --- | --- | --- |
| Foundation (once) | Resource group `skilient-preview-rg`: its own virtual network (not peered with production's), Container Apps environment `skilprev-env` (Consumption), PostgreSQL B1ms `skilprev-pg` (32 GB, zone 1, private, Entra on), Key Vault `skilprev-kv-*`, storage, Log Analytics, five managed identities shared by every preview, Mailpit `skilprev-mail`, the origin certificate, a $10 budget | `deploy/preview/foundation.bicep` |
| One preview | `skilprev-<app>-web` (external), `-core` (internal; all 13 data services in one host, `DB_POOL_MAX=2`), `-rt` (external realtime), all at **zero replicas when idle**; jobs `-migrate` (creates the database, `DB_CREATE=1`), `-seed`, `-dropdb` | `deploy/preview/instance.bicep` |
| Database | One per preview on `skilprev-pg`: `pr_<n>`, staging `main`. Roles are the server's and shared; schemas are per database (`packages/host/test/migrate-all.test.ts` proves a second database migrates beside the first) | `packages/host/src/migrate-all.ts` |
| Seed | Reference data (HEC universities, agreements) and a small world made through the services' own methods: `demo.admin@nutech.edu.pk` (super admin) and five students, three posts. Makes only what is missing, so re-running it is safe | `tools/e2e-stack/src/preview-seed.ts`, image `tools/e2e-stack/Dockerfile.preview-seed` |
| Pull requests | Build three images tagged `pr-<n>-<sha>`, wake the database, set the Cloudflare records, deploy, migrate, seed, comment the link. On close: drop the database, delete the apps, records and images | `.github/workflows/preview.yml`, `preview-deploy.yml` |
| Staging | The same deploy as instance `stg` with database `main`, kept between deploys so migrations run forward as in production. `reset` (manual) drops and re-seeds it | `.github/workflows/staging.yml` |
| Sleep | Hourly: stop `skilprev-pg` three hours after the last deploy; always at 01:00 PKT. Manual `wake`/`sleep`. Weekly: delete preview images older than 14 days | `.github/workflows/preview-sleep.yml` |
| Scripts | `run-job.sh` (start a job and wait), `dns.sh` (Cloudflare records; refuses any hostname that is not a preview's), `ghcr-prune.sh`, `bootstrap-secrets.mjs` (the preview's own keys; refuses production's vault) | `deploy/preview/scripts/` |

Production's Bicep (`deploy/main.bicep`, `deploy/modules/apps.bicep`) is unchanged. The preview foundation reuses `network`, `observability`, `data` and `pg-entra-admin` from `deploy/modules/` under its own prefix and resource group.

## The demo world

For screenshots and live demos, a pull request can ask for a full campus instead of five students: add the label **demo-world** before a push. The seed job then also builds 500 invented students (about half at NUTECH, the rest across nine universities), 30 societies, 50 events with registrations and one happening now, about 190 posts (24 polls), 36 ventures, 18 project ideas and the main student's chats. Sign in as `hania.tariq@nutech.edu.pk` (the student the data follows) or `ibrahim.qureshi@nutech.edu.pk` (society president and event host), with the demo password.

- **Code:** `tools/e2e-stack/src/demo/` (`people.ts`, `campus.ts`, `posts.ts`, `ventures.ts` hold the content, `world.ts` builds it). It goes through the services' own methods. Only dates, bulk votes and follows, skill levels and published scores are written directly, as the owning service's role. A stopped run resumes; what exists is kept.
- **Pictures:** `photos.json` lists free Unsplash photos by address, page and photographer; the seed fetches them, so no photo is in the repository. `scripts/demo-photos.mjs` finds and picks them, `scripts/demo-logos.mjs` draws the society logos.
- **On a laptop:** `pnpm --filter @skilient/e2e-stack serve`, then `pnpm --filter @skilient/e2e-stack demo-world` (about ten minutes). `apps/web/playwright.world.config.ts` takes the screenshots in light and dark. `.github/workflows/pitch.yml` does all of it in CI for a pull request with the label, the Android app included, and attaches the pictures to the run.
- **Say what it is.** The universities are real and the people, numbers and activity are not. Anywhere these screens are shown, say that they hold demo data.

## What differs from production

- `SKILIENT_ENV=preview`: no captcha (no `turnstile-secret-key` in the vault), identity's codes go to Mailpit (`https://mail-staging.skilient.com`, behind Access; messages are lost when it scales to zero), notify has no email endpoint (no real email leaves a preview), and the simulated payment gateway is allowed.
- Off: GitHub connect, Google sign-in, PostHog, Sentry and Web Push (no keys are built into the web image).
- One core container hosts every data service, with two Postgres connections per service (as production). One is not enough: services in the same container can wait on each other for ever.
- Every container scales to zero. The first request after a quiet spell waits about 10 to 20 seconds in the browser. The app's first call can take a minute, because it also waits for the services and for the mailbox its sign-in emails go to (`apps/web/lib/app-gateway/patience.ts`). If the database is asleep, run **Preview sleep → wake** (about three minutes).
- At most **three pull-request previews** can exist at once; a fourth deploy fails with a message until one closes. An awake preview uses about 40 of the server's 85 usable connections, so only **two can be awake together**, staging included; a third fails to start until one goes to sleep.
- Background consumers run only while a preview's core is awake, so a notice can wait for the next request.

## The Android app

A pull request that touches the app also gets an APK that talks to its preview and to nothing else. `.github/workflows/mobile.yml` builds it and comments on the pull request with how to install it (`docs/mobile/README.md`).

- **The way in:** the app calls `https://pr-<n>.skilient.com/api/app/*` (`docs/mobile/gateway.md`). The gateway is on because `instance.bicep` sets `APP_GATEWAY=on`; production has no such setting and answers 404.
- **Access:** the app gets past Cloudflare Access with a service token built into the APK, by a **Service Auth** policy on the `pr-*` application. Realtime hostnames sit outside Access already, so chat's socket needs no token.
- **The token is in the APK, and this repository is public.** So an APK that holds it is never attached to a workflow run, and goes only to the testers in Firebase App Distribution. Deleting the token in Cloudflare locks every build out at once.
- **Off until set up:** Google sign-in (the web client id), pushes (`notify-fcm-service-account` in the preview vault) and links that open the app (`APP_LINK_FINGERPRINTS`). The steps are in `docs/azure/setup-checklist.md`, section 11.
- **While testing:** codes go to Mailpit, as for the website, and the seeded demo students can sign in. The app's first call wakes the preview's containers, but not a sleeping database: run **Preview sleep → wake**.

## Isolation

- Its own resource group, network, vault, storage, identities and keys. A preview identity has no role on anything in `skilient-rg`, and the networks are not peered, so a preview cannot reach production's database at all.
- GitHub Actions signs in with an OIDC federated credential whose only roles are on `skilient-preview-rg`. Production deploys stay manual from Ahmed's laptop.
- Ingress accepts Cloudflare's ranges only (Mailpit also accepts its own environment's subnet), so `*.azurecontainerapps.io` cannot get past Access. Realtime hostnames sit outside Access (`pr-*-rt` through its own Bypass application, as `pr-*` matches it too): a socket needs a user token, which only the Access-protected web app gives out.
- The database jobs refuse anything but `SKILIENT_ENV=preview` and a `pr_<n>` or `main` name, and dropping `main` needs `DB_RESET=1`.
- Demo accounts use the E2E fixtures' published password (`PASSWORD` in `tools/e2e-stack/src/fixtures.ts`). That is acceptable because the data is synthetic and Access is the gate.

## Cost

| Line | Per month |
| --- | --- |
| `skilprev-pg` storage, 32 GB Premium SSD (billed while stopped) | $4.19 |
| `skilprev-pg` compute, B1ms at $0.0200 an hour, only while started (auto-stop) | about $2 to $4 |
| Private DNS zone | $0.50 |
| Containers at zero replicas, Key Vault, storage, logs | about $0 to $1 |
| Cloudflare Access (free to 50 users), GHCR (pruned) | $0 |
| **Total** | **about $7 to $10, budget alert at $5 and $10** |

The first month's bill is the real check (Cost Management, group `skilient-preview-rg`).

## Runbook

- **Wake for testing:** Actions → Preview sleep → Run workflow → `wake`.
- **Reset staging:** Actions → Staging → Run workflow → `reset`.
- **A stuck preview:** re-run its Preview job. To remove one by hand, run the teardown steps in `preview.yml` with `N=<n>`.
- **Rotate a preview key:** `node deploy/preview/scripts/bootstrap-secrets.mjs <vault> --rotate <name>`, then redeploy.
- **First-time setup:** `docs/azure/setup-checklist.md` section 10.
