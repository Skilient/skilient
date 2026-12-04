# Setup checklist: Azure move

Things only a human can do. Nothing in this file is a value. Secrets are typed into Key Vault or a password manager, never into the repo, an image, a CI log or a chat. Tick a box when it is done; add the date and who did it, not the value.

Source for each item: [`prd.md`](prd.md). Items marked **(suggestion)** are not in the PRD.

## 1. Azure account and budget

- [x] Use the existing Azure account that has the $5k startup credits (PRD decision 5). Record the subscription's display name here: ____ **Done 2026-12-04:** subscription `Skilient-Azure`.
- [x] Resource group `skilient-rg` (2026-11-26). Region: UAE North (`uaenorth`), decision 2026-11-26 (it replaced Central India).
- [ ] Re-check prices in the Azure pricing calculator for UAE North before committing (B1ms $0.0200 an hour there on 2026-11-26): B1ms Flexible Server, Container Apps (vCPU and GiB rates, idle rate), Blob Storage LRS hot, Key Vault Standard, Log Analytics. The PRD's prices were not re-fetched.
- [x] Check whether B1ms is still offered. The PRD flags it as planned for retirement. If it is gone, the database size changes and the cost table needs redoing. **Checked 2026-12-04:** `skilient-pg` runs on `Standard_B1ms` in UAE North.
- [x] Create a monthly cost budget with alerts at **$40** and **$55** (actual cost), sent to Ahmed's email. **Checked 2026-12-04:** budget `skilient-rg-budget`, $55 a month, alerts at 73% (about $40) and 100% of actual cost.
- [ ] Choose the Postgres admin login name and generate its password in the password manager. Put the password in Key Vault only after `deploy/` creates the vault. Not in the repo. **Now required before `deployApps=true` (W14):** the migrate and batch jobs read it as Key Vault secret `postgres-admin-password` (login `skilientadmin`). Pipe it in without echoing: `read -rs PG_PW && printf %s "$PG_PW" | az keyvault secret set --vault-name skilient-kv-tohnfutbiqx5 --name postgres-admin-password --file /dev/stdin --query id -o tsv; unset PG_PW`.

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
- [ ] `credentials-signing-key` (W8): the Ed25519 key that signs CVs and Record entries, as one JSON value `{"key_id": "cv-YYYYMMDD-xxxxxxxx", "private_key": "<PKCS#8, base64>"}`. At the cutover (W14) it is the stack's active key, moved by the command in `docs/azure/prd.md`, "Cutover runbook" (vault `skilient-kv-tohnfutbiqx5`); until then any key made with `generateSigningKey` in `services/credentials/src/signing/sign.ts` serves a non-production deployment. Rotation is a new value with a new key id and a restart: the service installs the new public half and retires the old one. Credentials stops at startup without it.
- [ ] `credentials-export-secret` (W8): the MAC key web's PDF routes share with credentials (today Vault `cv_export_secret` = Vercel `CV_EXPORT_SECRET`); at the cutover the same value, so exports recorded before still check; otherwise 32 random bytes as hex. Credentials stops at startup without it.
- [x] Email through Azure Communication Services (W9; decisions 2026-11-28, replaces Brevo; no secret). Done 2026-11-28 in `skilient-rg`: provider `Microsoft.Communication` registered; Email Communication Service `skilient-email` (data in the UAE) with the customer-managed domain `skilient.com` and senders `notify@` and `security@` (display name Skilient); Communication Services `skilient-comms` (`https://skilient-comms.uae.communication.azure.com`). DNS (Vercel): verification TXT, both DKIM CNAMEs, and merged SPF (`v=spf1 include:zohomail.com include:spf.protection.outlook.com -all`) all **verified** (SPF updated and verified 2026-12-04); `skilient.com` linked to `skilient-comms` and `linkEmailDomain` set to `true` in `deploy/main.bicep`. The role (Contributor on `skilient-comms` for `skilient-core-a-id`), `NOTIFY_EMAIL_ENDPOINT` and `AZURE_CLIENT_ID` on core-a are in `deploy/modules/apps.bicep` and land with the first app deploy. The resources are also in `deploy/modules/communication.bicep`, so a deploy adopts them.
- [ ] `notify-vapid-keys` (W9): the web-push keys, one JSON value `{"public_key": "<65-byte P-256 point, base64url>", "private_key": "<32-byte scalar, base64url>", "subject": "mailto:...|https://..."}`. At the cutover it is the stack's Vault `vapid_public_key`, `vapid_private_key` and `vapid_subject`, moved by the command in `docs/azure/prd.md`, "Cutover runbook", so browsers' existing subscriptions keep working; before then any pair made like `makeVapid` in `services/notify/test/fakes.ts` serves non-production. Without it notify starts, logs `notify.push_not_configured`, and drops pushes (the bell keeps everything), as the stack did.
- [x] Media's storage (W9, no secret): in the Bicep, landing with the next deploy. The existing account `skilientsttohnfutbiqx5a` (`deploy/modules/data.bicep`) gets the 13 containers (public read on `avatars`, `covers`, `post-media`, `society-media`, `university-media`; the rest private), CORS for `https://skilient.com` and `www` (PUT, GET, HEAD), and shared-key access off; `deploy/modules/apps.bicep` gives `skilient-core-a-id` Storage Blob Data Contributor (already there) and Storage Blob Delegator, and sets core-a's `MEDIA_BLOB_URL` from the account's blob endpoint. Media refuses to start in Azure without `MEDIA_BLOB_URL`. **Checked 2026-12-04:** all 13 containers exist in `skilientsttohnfutbiqx5a`.
- [ ] Payment gateway sandbox credentials, only when the billing gateway is switched on. Billing ships dormant, so this is not needed for the cutover.
- [ ] PostHog and Sentry project keys, if they change host or project.
- [x] `trust-posthog` (W10, set 2026-12-01): trust's server-side analytics, one JSON value `{"project_key": "phc_...", "project_id": "<digits>", "personal_key": "phx_..."}`. The project key is PostHog EU's public project key (the one the stack's analytics worker had as `POSTHOG_PROJECT_KEY`); the project id and a personal API key with only `person:write` scope (for deleting a deleted account's person) are made in PostHog, Settings. They are Edge Function secrets on the stack, not Vault values, so nothing is copied at the cutover: set it once from PostHog with the command in `docs/azure/prd.md`, "Cutover runbook". Without it trust starts, logs `trust.analytics_not_configured`, and captures wait in its outbox (purged after 7 days); deletions wait until it is set. Hosts are fixed to PostHog EU (`POSTHOG_HOST`, `POSTHOG_API_HOST` only override within EU).
- [x] `market-webhook-key` (W11): 32 random bytes (base64url) that seal organisations' webhook signing secrets in market's database (decisions 2026-12-01, W11). Make it as `work-github-token-key` was, piped straight into Key Vault: `head -c 32 /dev/urandom | basenc --base64url | tr -d '\n=' | az keyvault secret set --vault-name skilient-kv-tohnfutbiqx5 --name market-webhook-key --file /dev/stdin --query id -o tsv`. The stack's webhook secrets move at the cutover, sealed by the import (W14). Without it market starts, logs `market.keys_not_configured`, refuses CreateWebhook and sends no deliveries. **Present in Key Vault 2026-12-04.**
- [x] `market-checkin-key` (W11): 32 random bytes (base64url) from which each university event's check-in secret is derived; made the same way (`--name market-checkin-key`). Nothing moves at the cutover: codes rotate every 30 seconds. Without it check-in codes are refused as not configured. **Present in Key Vault 2026-12-04.**
- [x] `billing-simulated-secret` (W12): the simulated gateway's webhook signing secret (at least 32 characters), so non-production and invited testers can pay with no money moving (decisions 2026-10-05, 2026-12-02). Made, never typed: `head -c 32 /dev/urandom | basenc --base64url | tr -d '\n=' | az keyvault secret set --vault-name skilient-kv-tohnfutbiqx5 --name billing-simulated-secret --file /dev/stdin --query id -o tsv`. On the stack it was the Edge Function secret `SIMULATED_GATEWAY_SECRET`, not a Vault value: nothing moves at the cutover (simulated payments are tests). Without it billing starts, logs `billing.simulated_not_configured`, and every checkout refuses as not configured. **Present in Key Vault 2026-12-04.**
- [ ] `billing-safepay-api-key`, `billing-safepay-secret-key`, `billing-safepay-webhook-secret` (W12, placeholders until Safepay's merchant account exists): Safepay's keys from its dashboard, each typed at a hidden prompt and piped into Key Vault (`read -rs V && printf %s "$V" | az keyvault secret set --vault-name skilient-kv-tohnfutbiqx5 --name billing-safepay-api-key --file /dev/stdin --query id -o tsv; unset V`, and the same for the other two). On the stack they were Edge Function secrets (`SAFEPAY_*`), not Vault values. The adapter keeps its CONFIRM markers: nothing goes live until a sandbox confirms it and `BILLING_GATEWAY_LOCAL=safepay` and `SAFEPAY_ENVIRONMENT=production` are set on core-b.
- [ ] `billing-paddle-api-key`, `billing-paddle-webhook-secret` (W12, placeholders until Paddle's merchant-of-record account exists): Paddle's API key and the notification secret of its webhook destination, set the same way. On the stack they were Edge Function secrets (`PADDLE_*`). Off until `BILLING_GATEWAY_MOR=paddle` and `PADDLE_ENVIRONMENT=production`.
- [ ] Email delivery reports (W10, no secret in Azure): when web serves `/api/webhooks/email` (W13), deploy with `communication.bicep`'s `deliveryWebhookUrl` (a secure parameter: the URL with web's shared webhook secret in its query) so Event Grid sends Communication Services' delivery reports to web, which passes them to trust for the bounce-rate alert.
- [x] Identity signing key(s): `identity-signing-key-<kid>`, each a private Ed25519 JWK, with `IDENTITY_SIGNING_KIDS` (a plain variable, newest first) naming them. Generate one with `generateSigningKey()` in `services/identity/src/keys.ts`; never paste it into chat or a file (decision 2026-11-25, Q10). **Present in Key Vault 2026-12-04:** `identity-signing-key-id-20261204-ea841e78`; deploy with `-p identitySigningKids=id-20261204-ea841e78`.
- [x] `identity-totp-key`: the key that encrypts imported and new authenticator secrets (decision 2026-11-25, Q10). **Present in Key Vault 2026-12-04.**
- [x] `identity-refresh-pepper`: the secret mixed into stored refresh-token hashes (decision 2026-11-25, Q10). **Present in Key Vault 2026-12-04.**
- [x] `service-token-key` (W0, now also read by web, W13): web signs its calls to the services as caller `web` with it; `deploy/modules/apps.bicep` gives web's identity read access and maps it to `SERVICE_TOKEN_KEY`. No new secret: the same one the services hold. **Present in Key Vault 2026-12-04.**
- [ ] Web's variables (W13, not secrets; in `deploy/modules/apps.bicep` unless noted): `CORE_A_URL`, `CORE_B_URL`, `REALTIME_URL`, `USER_TOKEN_JWKS_URL` (identity's keys on core-a's internal port 8081, also given to every service), `GOOGLE_CLIENT_ID` (the Bicep parameter `googleClientId`; Google's public client id; the secret stays identity's `google-oauth-client-secret`), `GITHUB_APP_SLUG`; secrets from Key Vault: `SERVICE_TOKEN_KEY` (`service-token-key`) and `CV_EXPORT_SECRET` (`credentials-export-secret`, so web stamps CV and Record PDF exports with the MAC credentials checks). Build-time, in the web image's build arguments: `NEXT_PUBLIC_REALTIME_URL` (the realtime container's public address) and `NEXT_PUBLIC_MEDIA_URL` (the public files' address behind Cloudflare). Web no longer reads `NEXT_PUBLIC_SUPABASE_URL`, `NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY` or `SUPABASE_SERVICE_ROLE_KEY` once W13 is merged.

## 5. Exports from Supabase (first rehearsal)

Done under two-person review. Nothing is written to disk in plain text; the PRD's rule is that the values go straight to Key Vault.

- [ ] Password hashes and two-factor authenticator secrets from `auth.users` and its factor tables. Test that the export works in the first rehearsal. If it cannot be exported, users re-enrol and the PRD's identity section changes. **Counts checked 2026-12-04 (read-only, no values read):** 16 accounts, 8 with bcrypt hashes and 8 without a password; 2 verified authenticators, both with a stored secret; 14 files in 5 buckets; database 91 MB. The export itself is still the first rehearsal's job.
- [ ] Vault secrets listed in section 4.
- [x] Confirm `/.well-known/skilient-cv-keys.json` and the backups in `docs/signing-keys/` still match the keys that signed existing CVs and Record entries. **Checked 2026-12-04 (read-only):** production's one key `cv-20260930-6ec51b99` (15 CVs, 0 Record entries) has the same public key in `signing_keys`, the live `/.well-known/skilient-cv-keys.json` and `docs/signing-keys/2026-09-30.json`; Supabase Vault holds its private key, `cv_export_secret` and the three VAPID values.

## 6. Cloudflare (free plan)

- [ ] Keep the zone and DNS on Cloudflare. Today it points at Vercel. The switch happens at cutover, not before.
- [ ] Before cutover, create the custom domain names and certificates for `web` and `realtime` in Azure (the PRD's implementation plan, step 1.4).
- [ ] At cutover, restrict the Azure origins to Cloudflare's published address ranges (PRD network rule).

## 7. Image registry

- [ ] Use GitHub Container Registry for the images. The PRD says it is free at this size. Check the current pricing page for GHCR storage and bandwidth before the first push; the PRD's source for "free" is a secondary page.

## 8. Third-party accounts (no change now; cutover URLs later)

These stay as they are until cutover, when the URLs change:

- [ ] Brevo webhook URL (PRD cutover, T+45 minutes).
- [ ] GitHub App webhook and callback URLs. SkilientApp (App ID 5098600, https://github.com/apps/skilientapp), General page: Callback URL → `https://www.skilient.com/api/github/callback`, Webhook URL → `https://www.skilient.com/api/github/webhook`; then redeliver one delivery and check for 200. Steps in `deploy/README.md` "Turning GitHub on", step 3.
- [ ] Turnstile hostnames.

## 9. Rehearsals and sign-off

- [ ] Two full rehearsals and one rollback rehearsal completed and verified clean (PRD implementation plan, section 4).
- [ ] Restore drill passed against Azure (PRD build plan, done-when).
- [ ] Ahmed's go or no-go for the cutover day, given one day before.
- [ ] Supabase and Vercel left read-only for 14 days, then a final Supabase backup saved to Blob Storage and both projects closed (PRD section 6, day 14).
