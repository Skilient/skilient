# Setup checklist: Azure move

Things only a human can do. Nothing in this file is a value. Secrets are typed into Key Vault or a password manager, never into the repo, an image, a CI log or a chat. Tick a box when it is done; add the date and who did it, not the value.

Source for each item: [`prd.md`](prd.md). Items marked **(suggestion)** are not in the PRD.

## 1. Azure account and budget

- [x] Use the existing Azure account that has the $5k startup credits (PRD decision 5). Record the subscription's display name here: ____ **Done 2026-12-04:** subscription `Skilient-Azure`.
- [x] Resource group `skilient-rg` (2026-11-26). Region: UAE North (`uaenorth`), decision 2026-11-26 (it replaced Central India).
- [ ] Re-check prices in the Azure pricing calculator for UAE North before committing (B1ms $0.0200 an hour there on 2026-11-26): B1ms Flexible Server, Container Apps (vCPU and GiB rates, idle rate), Blob Storage LRS hot, Key Vault Standard, Log Analytics. The PRD's prices were not re-fetched.
- [x] Check whether B1ms is still offered. The PRD flags it as planned for retirement. If it is gone, the database size changes and the cost table needs redoing. **Checked 2026-12-04:** `skilient-pg` runs on `Standard_B1ms` in UAE North.
- [x] Create a monthly cost budget with alerts at **$40** and **$55** (actual cost), sent to Ahmed's email. **Checked 2026-12-04:** budget `skilient-rg-budget`, $55 a month, alerts at 73% (about $40) and 100% of actual cost.
- [x] Choose the Postgres admin login name and generate its password in the password manager. Put the password in Key Vault only after `deploy/` creates the vault. Not in the repo. **Done 2026-12-04/05:** `postgres-admin-password` stored in `skilient-kv-tohnfutbiqx5` (login `skilientadmin`), server password aligned and `skilient-migrate` succeeded.

## 2. Network and database decisions to confirm

- [x] Confirm the database is private, reachable only through the virtual network (decision 6). This cannot be changed after the server is created. **Checked 2026-12-04:** public access `Disabled`, delegated subnet `skilient-vnet/postgres`.
- [x] Decided 2026-11-22: `realtime` gets its own container (+$6 a month). Floor $57.49, accepted by Ahmed. Recorded in `decisions.md` and PRD record 12.

## 3. GitHub to Azure deploy access (suggestion)

The PRD says infrastructure is deployed by GitHub Actions from Bicep in `deploy/`. It does not say how Actions gets rights in Azure. The usual way without a stored password is a federated credential:

- [ ] (suggestion) Create a Microsoft Entra app registration, or a user-assigned managed identity, for the deploy workflow.
- [ ] (suggestion) Add a federated credential for `repo:Skilient/skilient` limited to the branch or environment that deploys (`azure` for the floor, `main` after cutover).
- [ ] (suggestion) Give that identity Contributor on the resource group only, not the subscription.
- [ ] (suggestion) Store the tenant id, client id and subscription id as GitHub repository variables. They are identifiers, not secrets. No client secret is created.

No Azure connector is installed in this environment. Everything above is done in the Azure portal or with the Azure CLI by Ahmed.

## 4. Key Vault and secrets

Key Vault is created by `deploy/`. Each secret below is entered by Ahmed once, and each container reads only the secrets it needs through its managed identity.

- [ ] CV and Record signing keys: Ed25519 private keys, one secret per key id. Export from Supabase Vault under two-person review (see section 5). Public keys do not change.
- [ ] CV export secret (the MAC key for PDF exports). Export from Supabase Vault under the same review.
- [x] Web Push VAPID key pair. Done 2026-11-22: the old private key could not be exported, so a new pair was generated with `web-push` and loaded into Supabase Vault as `vapid_public_key`, `vapid_private_key` and `vapid_subject`. Vercel `NEXT_PUBLIC_VAPID_PUBLIC_KEY` set to match. Zero push subscriptions existed, so no devices needed re-subscribing. Test push on 2026-11-22 reached a phone. Azure: copy the three values into Key Vault at cutover (do not use `scripts/restore/vapid-keys.mjs`). See `decisions.md`.
- [x] ~~Brevo API key and webhook secret~~: not needed on Azure. Email is Azure Communication Services (decisions 2026-11-28), reached with core-a's managed identity.
- [x] Cloudflare Turnstile secret key (the site key is public and goes in the web configuration). **Present in Key Vault 2026-12-04** (`turnstile-secret-key`).
- [x] (private key and client secret loaded 2026-11-26 by Ahmed into `skilient-kv-tohnfutbiqx5` in UAE North; webhook secret still to do) GitHub App private key and webhook secret. work reads them as `github-app-private-key` and `github-app-client-secret` (the App's client secret), with the App id and client id as plain variables `WORK_GITHUB_APP_ID` and `WORK_GITHUB_CLIENT_ID` (W5), passed as deploy parameters. Commands: `deploy/README.md` "Turning GitHub on".
- [x] (loaded 2026-11-26 by Ahmed) `work-github-token-key`: 32 random bytes (base64url) that seal students' GitHub tokens in work's database (decision 2026-11-26, W5). Tokens in Supabase Vault are not exported: students reconnect GitHub after the cutover (decision 2026-11-26).
- [x] (loaded 2026-11-28 by Ahmed) `community-ticket-key`: 32 random bytes (base64url) that seal each society event's ticket secret in community's database (decision 2026-11-27, W7); make it as `work-github-token-key` was. The events' secrets themselves move at the cutover (W14). Community stops at startup without it.
- [x] `credentials-signing-key` (W8): **Present in Key Vault** (`skilient-kv-tohnfutbiqx5`); all 15 existing CV codes verified `ok: true` after cutover on 2026-12-05.
- [x] `credentials-export-secret` (W8): **Present in Key Vault** (`skilient-kv-tohnfutbiqx5`) and mapped to `CV_EXPORT_SECRET` on `skilient-web`.
- [x] Email through Azure Communication Services (W9; decisions 2026-11-28, replaces Brevo; no secret). Done 2026-11-28 in `skilient-rg`: provider `Microsoft.Communication` registered; Email Communication Service `skilient-email` (data in the UAE) with the customer-managed domain `skilient.com` and senders `notify@` and `security@` (display name Skilient); Communication Services `skilient-comms` (`https://skilient-comms.uae.communication.azure.com`). DNS (Vercel): verification TXT, both DKIM CNAMEs, and merged SPF (`v=spf1 include:zohomail.com include:spf.protection.outlook.com -all`) all **verified** (SPF updated and verified 2026-12-04); `skilient.com` linked to `skilient-comms` and `linkEmailDomain` set to `true` in `deploy/main.bicep`. The role (Contributor on `skilient-comms` for `skilient-core-a-id`), `NOTIFY_EMAIL_ENDPOINT` and `AZURE_CLIENT_ID` on core-a are in `deploy/modules/apps.bicep` and land with the first app deploy. The resources are also in `deploy/modules/communication.bicep`, so a deploy adopts them.
- [x] `notify-vapid-keys` (W9): **Present in Key Vault** (`skilient-kv-tohnfutbiqx5`).
- [x] Media's storage (W9, no secret): in the Bicep, landing with the next deploy. The existing account `skilientsttohnfutbiqx5a` (`deploy/modules/data.bicep`) gets the 13 containers (public read on `avatars`, `covers`, `post-media`, `society-media`, `university-media`; the rest private), CORS for `https://skilient.com` and `www` (PUT, GET, HEAD), and shared-key access off; `deploy/modules/apps.bicep` gives `skilient-core-a-id` Storage Blob Data Contributor (already there) and Storage Blob Delegator, and sets core-a's `MEDIA_BLOB_URL` from the account's blob endpoint. Media refuses to start in Azure without `MEDIA_BLOB_URL`. **Checked 2026-12-04:** all 13 containers exist in `skilientsttohnfutbiqx5a`.
- [ ] Payment gateway sandbox credentials, only when the billing gateway is switched on. Billing ships dormant, so this is not needed for the cutover.
- [ ] PostHog and Sentry project keys, if they change host or project.
- [x] `trust-posthog` (W10, set 2026-12-01): trust's server-side analytics, one JSON value `{"project_key": "phc_...", "project_id": "<digits>", "personal_key": "phx_..."}`. The project key is PostHog EU's public project key (the one the stack's analytics worker had as `POSTHOG_PROJECT_KEY`); the project id and a personal API key with only `person:write` scope (for deleting a deleted account's person) are made in PostHog, Settings. They are Edge Function secrets on the stack, not Vault values, so nothing is copied at the cutover: set it once from PostHog with the command in `docs/azure/prd.md`, "Cutover runbook". Without it trust starts, logs `trust.analytics_not_configured`, and captures wait in its outbox (purged after 7 days); deletions wait until it is set. Hosts are fixed to PostHog EU (`POSTHOG_HOST`, `POSTHOG_API_HOST` only override within EU).
- [x] `market-webhook-key` (W11): 32 random bytes (base64url) that seal organisations' webhook signing secrets in market's database (decisions 2026-12-01, W11). Make it as `work-github-token-key` was, piped straight into Key Vault: `head -c 32 /dev/urandom | basenc --base64url | tr -d '\n=' | az keyvault secret set --vault-name skilient-kv-tohnfutbiqx5 --name market-webhook-key --file /dev/stdin --query id -o tsv`. The stack's webhook secrets move at the cutover, sealed by the import (W14). Without it market starts, logs `market.keys_not_configured`, refuses CreateWebhook and sends no deliveries. **Present in Key Vault 2026-12-04.**
- [x] `market-checkin-key` (W11): 32 random bytes (base64url) from which each university event's check-in secret is derived; made the same way (`--name market-checkin-key`). Nothing moves at the cutover: codes rotate every 30 seconds. Without it check-in codes are refused as not configured. **Present in Key Vault 2026-12-04.**
- [x] `billing-simulated-secret` (W12): the simulated gateway's webhook signing secret (at least 32 characters), so non-production and invited testers can pay with no money moving (decisions 2026-10-05, 2026-12-02). Made, never typed: `head -c 32 /dev/urandom | basenc --base64url | tr -d '\n=' | az keyvault secret set --vault-name skilient-kv-tohnfutbiqx5 --name billing-simulated-secret --file /dev/stdin --query id -o tsv`. On the stack it was the Edge Function secret `SIMULATED_GATEWAY_SECRET`, not a Vault value: nothing moves at the cutover (simulated payments are tests). Without it billing starts, logs `billing.simulated_not_configured`, and every checkout refuses as not configured. **Present in Key Vault 2026-12-04.**
- [ ] `billing-safepay-api-key`, `billing-safepay-secret-key`, `billing-safepay-webhook-secret` (W12, placeholders until Safepay's merchant account exists): Safepay's keys from its dashboard, each typed at a hidden prompt and piped into Key Vault (`read -rs V && printf %s "$V" | az keyvault secret set --vault-name skilient-kv-tohnfutbiqx5 --name billing-safepay-api-key --file /dev/stdin --query id -o tsv; unset V`, and the same for the other two). On the stack they were Edge Function secrets (`SAFEPAY_*`), not Vault values. The adapter keeps its CONFIRM markers: nothing goes live until a sandbox confirms it and `BILLING_GATEWAY_LOCAL=safepay` and `SAFEPAY_ENVIRONMENT=production` are set on core-b.
- [ ] `billing-paddle-api-key`, `billing-paddle-webhook-secret` (W12, placeholders until Paddle's merchant-of-record account exists): Paddle's API key and the notification secret of its webhook destination, set the same way. On the stack they were Edge Function secrets (`PADDLE_*`). Off until `BILLING_GATEWAY_MOR=paddle` and `PADDLE_ENVIRONMENT=production`.
- [x] Email delivery reports (W10): **Done 2026-12-06:** `Microsoft.EventGrid` registered, `email-webhook-secret` generated into Key Vault and mapped to `EMAIL_WEBHOOK_SECRET` on `skilient-web`, Event Grid system topic `skilient-comms-events` and subscription `email-delivery-to-trust` (`https://skilient.com/api/webhooks/email?key=...`) validated and active.
- [x] Identity signing key(s): `identity-signing-key-<kid>`, each a private Ed25519 JWK, with `IDENTITY_SIGNING_KIDS` (a plain variable, newest first) naming them. Generate one with `generateSigningKey()` in `services/identity/src/keys.ts`; never paste it into chat or a file (decision 2026-11-25, Q10). **Present in Key Vault 2026-12-04:** `identity-signing-key-id-20261204-ea841e78`; deploy with `-p identitySigningKids=id-20261204-ea841e78`.
- [x] `identity-totp-key`: the key that encrypts imported and new authenticator secrets (decision 2026-11-25, Q10). **Present in Key Vault 2026-12-04.**
- [x] `identity-refresh-pepper`: the secret mixed into stored refresh-token hashes (decision 2026-11-25, Q10). **Present in Key Vault 2026-12-04.**
- [x] `service-token-key` (W0, now also read by web, W13): web signs its calls to the services as caller `web` with it; `deploy/modules/apps.bicep` gives web's identity read access and maps it to `SERVICE_TOKEN_KEY`. No new secret: the same one the services hold. **Present in Key Vault 2026-12-04.**
- [x] Web's variables (W13): **Done 2026-12-05/06:** `CORE_A_URL`, `CORE_B_URL`, `REALTIME_URL` (`https://realtime.skilient.com`), `USER_TOKEN_JWKS_URL`, `GOOGLE_CLIENT_ID` (on both `web` and `core-a`), `GITHUB_APP_SLUG`, `GITHUB_APP_CLIENT_ID`, `SERVICE_TOKEN_KEY`, `CV_EXPORT_SECRET`, `EMAIL_WEBHOOK_SECRET`, and build-time `NEXT_PUBLIC_*` vars (`NEXT_PUBLIC_TURNSTILE_SITE_KEY` inlined via `apps/web/lib/security/turnstile.ts`).

## 5. Exports from Supabase (first rehearsal)

Done under two-person review. Nothing is written to disk in plain text; the PRD's rule is that the values go straight to Key Vault.

- [x] Password hashes and two-factor authenticator secrets from `auth.users` and its factor tables. **Done 2026-12-05:** migrated via `tools/cutover/src/cli.ts` (`freeze` → `load` → `sync-files` → `verify`) over temporary `skilient-jump` SSH tunnel (deleted after): 16 accounts/profiles (0 gate parity mismatches), 283 universities, 364 domains, 14/14 files synced to Azure Blob Storage, 15/15 CV Ed25519 signatures verified `ok: true`, Google + 2FA TOTP sign-in verified live.
- [x] Vault secrets listed in section 4. **Done 2026-12-05/06:** all active keys present in `skilient-kv-tohnfutbiqx5`.
- [x] Confirm `/.well-known/skilient-cv-keys.json` and the backups in `docs/signing-keys/` still match the keys that signed existing CVs and Record entries. **Checked 2026-12-04 (read-only):** production's one key `cv-20260930-6ec51b99` (15 CVs, 0 Record entries) has the same public key in `signing_keys`, the live `/.well-known/skilient-cv-keys.json` and `docs/signing-keys/2026-09-30.json`; Supabase Vault holds its private key, `cv_export_secret` and the three VAPID values.

## 6. Cloudflare (free plan)

- [x] Keep the zone and DNS on Cloudflare. **Done 2026-12-05:** nameservers switched at Hostinger to `amos.ns.cloudflare.com` / `dara.ns.cloudflare.com`; zone active, SSL `Full (strict)`, WebSockets on, `www.skilient.com/* -> 301 https://skilient.com/${1}` redirect rule deployed.
- [x] Create the custom domain names and certificates for `web` and `realtime` in Azure. **Done 2026-12-05:** `skilient.com`, `www.skilient.com`, and `realtime.skilient.com` bound (`SniEnabled`) with Azure Managed Certificates and preserved in `deploy/modules/apps.bicep`.
- [x] At cutover, restrict the Azure origins to Cloudflare's published address ranges (PRD network rule). **Done 2026-12-06:** all 15 Cloudflare IPv4 CIDRs defaulted in `deploy/main.bicep` and applied live on `skilient-web` and `skilient-realtime` (`403` direct, `200` via Cloudflare).

## 7. Image registry

- [ ] Use GitHub Container Registry for the images. The PRD says it is free at this size. Check the current pricing page for GHCR storage and bandwidth before the first push; the PRD's source for "free" is a secondary page.

## 8. Third-party accounts (no change now; cutover URLs later)

These stay as they are until cutover, when the URLs change:

- [ ] Brevo webhook URL (PRD cutover, T+45 minutes).
- [x] GitHub App webhook and callback URLs. **Done 2026-12-06:** SkilientApp (App ID 5098600) Callback URL → `https://skilient.com/api/github/callback`, Webhook URL → `https://skilient.com/api/github/webhook`; Connect GitHub + repo harvest verified live (note: `GITHUB_WEBHOOK_SECRET` still optional for push webhooks).
- [x] Turnstile hostnames. **Done 2026-12-06:** Turnstile widget rendering and verifying live on `https://skilient.com`.

## 9. Rehearsals and sign-off

- [ ] Two full rehearsals and one rollback rehearsal completed and verified clean (PRD implementation plan, section 4).
- [ ] Restore drill passed against Azure (PRD build plan, done-when).
- [ ] Ahmed's go or no-go for the cutover day, given one day before.
- [ ] Supabase and Vercel left read-only for 14 days, then a final Supabase backup saved to Blob Storage and both projects closed (PRD section 6, day 14).

## 10. Previews and staging (`docs/azure/preview-envs.md`)

Everything here is in a separate resource group, `skilient-preview-rg`. Nothing touches production.

- [ ] Create the resource group: `az group create -n skilient-preview-rg -l uaenorth`.
- [ ] Deploy the foundation from the laptop, typing a **new** admin password (never production's): `printf 'Preview Postgres admin password: '; read -rs PG_PW; echo; az deployment group create -g skilient-preview-rg -n foundation -f deploy/preview/foundation.bicep -p pgAdminPassword="$PG_PW" -p budgetContactEmails='["<alert email>"]'`. If B1ms is refused, the same zone-1 note as production applies (`docs/azure/deploy-status.md`).
- [ ] Restart the new server once, so `max_connections` 100 applies (until then it allows 50, 35 of them usable, and the core fails with Postgres error 53300): `az postgres flexible-server restart -g skilient-preview-rg -n skilprev-pg`.
- [ ] Give yourself Key Vault Secrets Officer on `skilprev-kv-*`, then store the same password: `printf %s "$PG_PW" | az keyvault secret set --vault-name <skilprev-kv-...> -n postgres-admin-password --file /dev/stdin -o none; unset PG_PW`.
- [ ] Make the preview's own keys: `node deploy/preview/scripts/bootstrap-secrets.mjs <skilprev-kv-...>`. It prints the identity key id for the variable below.
- [ ] `ghcr-read-token` in the preview vault: a classic GitHub token with only `read:packages`, typed at a hidden prompt and piped in, as above.
- [ ] Cloudflare: (1) SSL/TLS → Origin Server → Create Certificate for `*.skilient.com` and `skilient.com` (15 years). Import it as the Key Vault **certificate** `origin-certificate` (`openssl pkcs12 -export -in cert.pem -inkey key.pem -out origin.pfx -passout pass: && az keyvault certificate import --vault-name <skilprev-kv-...> -n origin-certificate -f origin.pfx -o none`; you need Key Vault Certificates Officer), then `shred -u cert.pem key.pem origin.pfx`. Before redeploying, add a DNS TXT record `asuid.mail-staging` with the environment's verification id (`az containerapp env show -g skilient-preview-rg -n skilprev-env --query properties.customDomainConfiguration.customDomainVerificationId -o tsv`), or the mail app fails with `InvalidCustomHostNameValidation`. Then redeploy the foundation with `-p deployCertificate=true`. Add the proxied CNAME `mail-staging` (to `skilprev-mail`'s address) only **after** the Access application in (3) exists: until then anyone could read the sign-up codes in Mailpit. (2) An API token with only Zone → DNS → Edit on `skilient.com`, stored as `cloudflare-dns-token`. (3) Zero Trust (Free) → Access → Applications → Self-hosted for `pr-*.skilient.com`, `staging.skilient.com` and `mail-staging.skilient.com`, policy "Emails" with the testers' addresses, one-time PIN login. Give each hostname **its own** application with the same policy: after a login Cloudflare visits every fixed hostname in the application, so one that does not exist yet (`staging`, before its first deploy) breaks the login for all of them. `pr-*` also matches the realtime hostnames (`pr-12-rt`), so add a second self-hosted application for `pr-*-rt.skilient.com` with a **Bypass** policy for Everyone, or chat's sockets are stopped at the login. `staging-rt` needs nothing.
- [ ] Deploy access for GitHub Actions: an Entra app registration `skilient-preview-deployer` with federated credentials for `<prefix>:pull_request` and `<prefix>:ref:refs/heads/main`, where `<prefix>` is `gh api repos/Skilient/skilient/actions/oidc/customization/sub --jq .sub_claim_prefix` (GitHub adds numeric ids: `repo:Skilient@342434551/skilient@1390264014`; the plain `repo:Skilient/skilient` form is refused with AADSTS700213). Give it **Contributor on `skilient-preview-rg` only**, plus Key Vault Secrets User on the single secret `cloudflare-dns-token` (secret scope, not the vault). No client secret.
- [ ] Repository variables (identifiers, not secrets): `AZURE_PREVIEW_CLIENT_ID`, `AZURE_TENANT_ID`, `AZURE_SUBSCRIPTION_ID`, `PREVIEW_KEY_VAULT` (`skilprev-kv-...`), `PREVIEW_MEDIA_URL` (the foundation's `blobEndpoint` output), `PREVIEW_IDENTITY_SIGNING_KIDS` (from the bootstrap), `PREVIEW_GHCR_USERNAME` (the read token's owner), `CLOUDFLARE_ZONE_ID`.
- [ ] GHCR: on the `services`, `web` and (after the first run) `preview-seed` packages, give the repository **Admin** under Manage Actions access, so the workflows can push and delete preview tags.
- [ ] Open a test pull request and follow the checks in `docs/azure/preview-envs.md`. After the first month, compare the bill with the cost table there.

### Load testing (W15, `docs/load-test.md`)

Runs strictly inside `skilient-preview-rg` against ephemeral database `load` using the existing `skilient-preview-deployer` OIDC role. The private `load-results` Blob container is created automatically by `deploy/preview/load-job.bicep`.

- [ ] GitHub repository secret `LOAD_PASSWORD`: synthetic password used by `seed.mjs` and k6 for the seeded `load-*` accounts (never reuse any real or production password).
- [ ] Give `skilient-preview-deployer` **Storage Blob Data Reader** on the preview storage account `skilprevst*` (required for `az storage blob download --auth-mode login` to fetch `k6-output.txt`, `k6-summary.json`, and `db-report.txt` from `load-results`, since shared-key access is disabled).
- [ ] GHCR: after the first load-test run creates the `load-runner` package, give the repository **Admin** under Manage Actions access so teardown can prune temporary `load-<sha>` tags.
- [ ] *(Optional — required only for external browser Core Web Vitals `run_vitals=true`; API-only load tests work without this)* Cloudflare Zero Trust → Access → Service Auth → Create Service Token for `load.skilient.com`, add a self-hosted Access application for `load.skilient.com` with a **Service Auth** policy allowing that token (`load-rt.skilient.com` needs no Access app), and store the token's Client ID and Client Secret as GitHub repository secrets `CF_ACCESS_CLIENT_ID` and `CF_ACCESS_CLIENT_SECRET`.
- [ ] Run **Actions → Load test → Run workflow** with confirmation string `load the preview environment` (start with `profile: smoke`, `keep_env: false`) and verify teardown returns `skilprev-pg` to `Standard_B1ms` (`max_connections=100`).

## 11. Mobile app (`docs/mobile/README.md`)

The Android app's test builds. Each step can be done alone and in any order: a build without it leaves that part out, and the comment on the pull request says which. After a step, re-run the pull request's Mobile workflow.

Secrets and variables below are in GitHub, the repository's Settings → Secrets and variables → Actions. `gh secret set <NAME>` asks for the value without showing it. Nothing here touches production, except where a step says so.

| Name | Kind | Unlocks |
| --- | --- | --- |
| `PREVIEW_APP_ACCESS_ID`, `PREVIEW_APP_ACCESS_SECRET` | secrets | everything online: without them the preview turns the app away |
| `ANDROID_PREVIEW_KEYSTORE_BASE64`, `ANDROID_PREVIEW_KEYSTORE_PASSWORD` | secrets | installing a build over the last one, and Google sign-in |
| `ANDROID_GOOGLE_SERVICES_JSON` | secret | pushes, and sending builds to testers |
| `FIREBASE_APP_DISTRIBUTION_KEY` | secret | sending builds to testers |
| `GOOGLE_CLIENT_ID` | variable | Google sign-in, in the app and in the preview |
| `MOBILE_SENTRY_DSN` | variable | crash reports (optional, milestone M5) |
| `notify-fcm-service-account` | preview Key Vault | pushes |

Do the first four steps before the first round of testing.

- [ ] **Preview signing key.** On your computer, make it once and keep the file and its password in the password manager. If either is lost, every tester must uninstall the app, and the Google step must be done again.

  ```bash
  keytool -genkeypair -storetype PKCS12 -keystore skilient-preview.keystore -alias preview -keyalg RSA -keysize 4096 -validity 10000 -dname "CN=Skilient Preview"
  base64 -w0 skilient-preview.keystore | gh secret set ANDROID_PREVIEW_KEYSTORE_BASE64
  gh secret set ANDROID_PREVIEW_KEYSTORE_PASSWORD
  keytool -list -v -keystore skilient-preview.keystore -alias preview | grep -E "SHA1|SHA256"
  ```

  The alias must be `preview`. The last command prints the two fingerprints the later steps ask for (they are public, and also in the summary of each Mobile run).

- [ ] **Firebase App Distribution.** In the Firebase console, open the project whose `google-services.json` you already have.
  1. Release & Monitor → App Distribution → choose the app `com.skilient.app.preview` → **Get started**. Without this click every upload is refused.
  2. Testers & Groups → Add group, with the alias exactly `testers` → add the testers' email addresses. Only people you would give a preview login to: the APK holds the token that opens the previews.
  3. In Google Cloud console, the same project → IAM & Admin → Service Accounts → Create: name `app-distribution`, role **Firebase App Distribution Admin** and no other. Then Keys → Add key → JSON.
  4. `gh secret set FIREBASE_APP_DISTRIBUTION_KEY < <the downloaded file>`, then delete the file.

- [ ] **Firebase file.** `gh secret set ANDROID_GOOGLE_SERVICES_JSON < google-services.json`. The file must have the app `com.skilient.app.preview` in it; yours has all three flavors. Keep it out of the repository.

- [ ] **Cloudflare Access for the app.** Do App Distribution first: from the moment these two secrets exist, a build is no longer attached to its run, because this repository is public.
  1. Zero Trust → Access controls → Service credentials → Service Tokens → Create Service Token: name `skilient-android-previews`, one year. The secret is shown once.
  2. On the existing Access application for `pr-*.skilient.com`, add a policy with the action **Service Auth** (not Allow) that includes this service token. Leave the "Emails" policy as it is, and don't add the token to `staging` or `mail-staging`.
  3. `gh secret set PREVIEW_APP_ACCESS_ID` and `gh secret set PREVIEW_APP_ACCESS_SECRET`.
  4. If an APK gets out, delete the token here: every build that holds it stops working at once. Then make a new one.

- [ ] **Google sign-in.** The app asks for a token meant for the website's OAuth client, and Google gives it only to an app whose package and key it knows. The file from Firebase has no Android OAuth client yet, so no key is registered.
  1. `gh variable set GOOGLE_CLIENT_ID` with the website's OAuth client id, the one `skilient-web` has as `GOOGLE_CLIENT_ID`. It is public.
  2. Find which project to register the key in: the number before the first `-` of that client id must be the project's. Compare it with `project_number` in `google-services.json`.
  3. If they are the same: Firebase console → Project settings → Your apps → `com.skilient.app.preview` → **Add fingerprint** → the SHA-1 of the preview key. Firebase makes the Android OAuth client itself.
  4. If they differ: Google Cloud console, the project of the website's client → Google Auth Platform → Clients → Create client → Android, package `com.skilient.app.preview`, and the same SHA-1. An Android client in another project does not work.
  5. For a `dev` build on a computer, do the same for `com.skilient.app.dev` with the SHA-1 of that computer's `~/.android/debug.keystore` (password `android`).
  6. No new secret, and the new `google-services.json` need not be uploaded: the app doesn't read the OAuth clients in it. Google can take some minutes to know a new key.

- [ ] **Pushes.** In Google Cloud console, the Firebase project: check that the **Firebase Cloud Messaging API** is enabled, then create a service account `skilient-push-previews` with the role **Firebase Cloud Messaging API Admin** and no other, and a JSON key. Put the whole file in the preview's vault, never production's, and delete it: `az keyvault secret set --vault-name <skilprev-kv-...> --name notify-fcm-service-account --file <the downloaded file> -o none`. Redeploy the preview. Until then notify drops app pushes and logs it.

- [ ] *(Optional)* **Links that open the app, on a preview.** Android reads `https://pr-<n>.skilient.com/.well-known/assetlinks.json` without the token, so Access hides it. Add a self-hosted Access application for `pr-*.skilient.com` with the path `.well-known/assetlinks.json` and a **Bypass** policy for Everyone. The file holds only package names and public fingerprints. The preview's web also needs `APP_LINK_FINGERPRINTS`: `com.skilient.app.preview=<the SHA-256 of the preview key>`.

### Later, for the release (nothing uses these yet)

- [ ] **Play Console account** (one payment, and an identity check that can take days), with the app `com.skilient.app`.
- [ ] **Release key.** As the preview key, with the alias `prod` and its own password, kept by Ahmed. The build reads `SK_PROD_KEYSTORE` and `SK_PROD_KEYSTORE_PASSWORD`; for a workflow, store them as `ANDROID_PROD_KEYSTORE_BASE64` and `ANDROID_PROD_KEYSTORE_PASSWORD` in the GitHub environment `Production`, not as repository secrets, so that no pull request can read them.
- [ ] **Google sign-in and App Links for the release**: the Google step again for `com.skilient.app`, with the SHA-1 of **Google's** signing key from Play Console (App integrity → App signing), and that key's SHA-256 in production's `APP_LINK_FINGERPRINTS`.
- [ ] **Play Integrity.** Play Console → App integrity → link a Google Cloud project; a service account in that project with a JSON key; then the production Key Vault secret `identity-play-integrity`, as `{"package_name": "com.skilient.app", "service_account": <the whole key file>}`. Until then the check is off.
- [ ] **Data safety form**, and a line in the privacy notice about Google as the carrier of pushes (needs counsel).
