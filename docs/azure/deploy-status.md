# Azure deploy: where it stands

Updated 2026-12-06. The live state of the Azure floor, what is deployed, and remaining follow-ups. Commands live in `deploy/README.md`; this file records live state and completed steps. Update it whenever a step is done.

## Region: UAE North (decided 2026-11-26)

The floor moves from Central India to **UAE North** (`uaenorth`, Dubai). Measured from Pakistan on 2026-11-26: traffic enters Microsoft's network in the UAE after about 65 ms, then takes about 155 ms more inside it to reach Central India (about 200 to 220 ms round trip). UAE North offers Container Apps, its jobs and PostgreSQL Flexible Server; B1ms is $0.0200 an hour there against $0.0245 in Central India; Container Apps prices are the same. `deploy/main.bicep` now defaults to `uaenorth`.

## What exists in `skilient-rg` now (subscription Skilient-Azure)

**In UAE North since 2026-11-26** (foundation deploy with `deployApps=false deployDatabase=false`, state Succeeded): `skilient-vnet`, `skilient-logs`, `skilient-appi`, `skilient-kv-tohnfutbiqx5`, `skilientsttohnfutbiqx5a`, and the private DNS zone with its link (global). Ahmed has Key Vault Secrets Officer on the vault.

**Database since 2026-11-27:** `skilient-pg` (`skilient-pg.postgres.database.azure.com`), PostgreSQL 17, Standard_B1ms, **zone 1**, Premium SSD 32 GB, public access off, Entra sign-in on; databases `skilient` plus Azure's own; `azure.extensions` set (PG_TRGM, UNACCENT, BTREE_GIN, PGCRYPTO, PG_STAT_STATEMENTS). Deployment `main` Succeeded. No containers yet.

Earlier the same day the same foundation was created in Central India and then deleted (Key Vault purged):

| Resource | Name |
| --- | --- |
| Virtual network (subnets `aca`, `postgres`) | `skilient-vnet` |
| Private DNS zone and its link | `skilient.private.postgres.database.azure.com`, `skilient-vnet-link` |
| Log Analytics, Application Insights (+ its Smart Detection action group) | `skilient-logs`, `skilient-appi` |
| Key Vault (RBAC), holding the three GitHub secrets | `skilient-kv-tohnfutbiqx5` |
| Storage account | `skilientsttohnfutbiqx5a` |

Kept: the budget `skilient-rg-budget` ($55 a month, alerts at about $40 and $55, from 2026-12-01; budgets have no region). The group's own metadata location stays `centralindia`; that does not matter.

Also in the group, not part of the floor: `skilient-foundry` (AI Foundry, created 2026-11-25 outside this plan). Deploys ignore it; do not delete it with the rest. If it is only for experiments, consider moving it out of the product's resource group.

## The database block (resolved 2026-11-27)

- **Error:** `SkuNotAvailable` on `Standard_B1ms`, twice, in Central India.
- **Cause:** the subscription is Sponsored (`quotaId` `Sponsored_2016-01-01`). `az vm list-skus` shows `NotAvailableForSubscription` for B1ms in Central India (region-wide and zones 1 to 3), South India and **UAE North**, and for D2ds_v5 in Central India. A block on the subscription, not the size, zone or storage.
- **Fixed on the way:** storage set to classic Premium SSD (`Premium_LRS`, P4); Premium SSD v2 refuses Burstable anyway. An optional `pgZone` parameter exists but is not needed.
- **Support request filed 2026-11-26** (Azure support, Service and subscription limits → Azure Database for PostgreSQL Flexible Server → Region access) for Central India, Burstable, 2 vCores, plus a Container Apps check. Ahmed closed it the same day and filed a new one for UAE North. **Microsoft enabled UAE North** (email, 2026-11-26 evening); afterwards `az vm list-skus` showed no restriction on B1ms there.
- **Still refused with no zone chosen** (2026-11-27 01:05 and 13:52 UTC, `SkuNotAvailable`); **succeeded with `pgZone=1`**. `deploy/main.bicep` now defaults `pgZone` to `1`: a server's zone cannot change, so every later deploy must keep it.
- Container Apps in UAE North: not tested yet (no images). If the full deploy hits a similar block, the same kind of support request applies.

## Next, in order

1. ~~Support request → UAE North~~ Done 2026-11-26.
2. ~~Delete the empty Central India foundation~~ Done 2026-11-26 (commands kept for the record). Nothing in it is used. Run from any folder; each line deletes one resource; the Key Vault is purged so its name can be reused in UAE North (the name comes from the group, so it is the same):
   ```bash
   RG=skilient-rg
   az network private-dns link vnet delete -g $RG -z skilient.private.postgres.database.azure.com -n skilient-vnet-link --yes
   az network private-dns zone delete -g $RG -n skilient.private.postgres.database.azure.com --yes
   az network vnet delete -g $RG -n skilient-vnet
   az monitor app-insights component delete -g $RG --app skilient-appi
   az monitor action-group delete -g $RG -n "Application Insights Smart Detection"
   az monitor log-analytics workspace delete -g $RG -n skilient-logs --force true --yes
   az storage account delete -g $RG -n skilientsttohnfutbiqx5a --yes
   az keyvault delete -g $RG -n skilient-kv-tohnfutbiqx5
   az keyvault purge -n skilient-kv-tohnfutbiqx5 --location centralindia
   az resource list -g $RG --query "[].name" -o tsv   # expect only skilient-foundry and its project
   ```
   On GitHub (SkilientApp → General), delete the private key and the client secret **generated on 2026-11-26** (check the dates; leave production's older ones). They were only ever in the purged vault.
3. ~~Now, before support answers~~ Done 2026-11-26: the foundation in UAE North without the database (`deployDatabase=false`), which the block cannot stop. No admin password needed:
   ```bash
   az deployment group create -g skilient-rg -n main -f deploy/main.bicep \
     -p deployApps=false -p deployDatabase=false -p budgetContactEmails='["<alert email>"]'
   ```
   **When support confirms UAE North:** the same deploy with the database (`deployDatabase` defaults to true) adds the server, its configurations and the `skilient` database:
   ```bash
   printf 'Postgres admin password: '; read -rs PG_PW; echo
   az deployment group what-if -g skilient-rg -n main -f deploy/main.bicep \
     -p deployApps=false -p pgAdminPassword="$PG_PW" -p budgetContactEmails='["<alert email>"]'
   az deployment group create -g skilient-rg -n main -f deploy/main.bicep \
     -p deployApps=false -p pgAdminPassword="$PG_PW" -p budgetContactEmails='["<alert email>"]'
   unset PG_PW
   ```
   The what-if must show `location: "uaenorth"` on every new resource.
3b. ~~The database~~ Done 2026-11-27 (zone 1; see above). Reply to Microsoft's email confirming the request is fulfilled.
4. ~~Reload the GitHub secrets~~ Done 2026-11-26 (private key PEM 1,675 characters, client secret 40, token key 43). On the App page, only the September key and production's client secret plus these new ones should remain; delete any other 2026-11-26 key or secret. Then `deploy/README.md` "Turning GitHub on", step 1, with a freshly generated private key and client secret (Key Vault cannot copy secrets between geographies). Then the rest of section 4 of the setup checklist: identity signing key(s), `identity-totp-key`, `identity-refresh-pepper`, service token and log hash keys, CV and Record signing keys and the CV export secret (export from Supabase Vault under two-person review), VAPID keys, Brevo, Turnstile, `github-webhook-secret` (W13).
5. **Images** (later workstream): Dockerfiles for `web` and `jobs` (only `packages/host/Dockerfile` exists), and a workflow that pushes `web`, `services` and `jobs` to GHCR tagged by commit.
6. **Database roles and migrations:** the PRD's implementation plan steps 2 and 3 (not in the Bicep).
7. **Full deploy with GitHub on:** `deploy/README.md` "Turning GitHub on", step 2 (`githubAppId=5098600`, `githubClientId=Iv23lisejML8tk7pljdJ`, `githubAppSlug=skilientapp`), only after the GitHub secrets exist in the new vault.
8. **At the cutover, not before:** SkilientApp's Callback URL → `https://www.skilient.com/api/github/callback`, Webhook URL → `https://www.skilient.com/api/github/webhook`, redeliver one delivery and check 200 (`deploy/README.md` step 3; setup checklist section 8). Then revoke the old private key and client secret on the App page.

## Loose ends on Ahmed's machine

- `~/Downloads/skilientapp.2026-09-27.private-key.pem` is the older App private key in plain text. Shred it once production's copy is confirmed stored: `shred -u ~/Downloads/skilientapp.2026-09-27.private-key.pem`.

## 2026-11-28: email and media (W9)

- Made by hand in `skilient-rg` (and in `deploy/modules/communication.bicep`, so a deploy adopts them): provider `Microsoft.Communication` registered; `skilient-email` with domain `skilient.com` and senders notify@ and security@; `skilient-comms` (`skilient-comms.uae.communication.azure.com`), data in the UAE. DNS on Vercel: verification TXT and both DKIM verified; SPF merged with Zoho's, Azure's SPF check failed (wants `-all`), so the domain is not linked yet (`linkEmailDomain=false`). See `docs/azure/setup-checklist.md` section 4.
- In the Bicep only (lands with the next deploy): media's 13 containers, CORS and shared-key access off on `skilientsttohnfutbiqx5a`; core-a's `AZURE_CLIENT_ID`, `MEDIA_BLOB_URL`, `NOTIFY_EMAIL_ENDPOINT`, `APP_URL`; roles Storage Blob Delegator and Contributor on `skilient-comms` for `skilient-core-a-id`. `az bicep build` clean.

## 2026-12-05 / 2026-12-06: full deploy, DNS cutover, and Supabase data migration (live)

**Production is live on Azure (`https://skilient.com`, `https://realtime.skilient.com`)** behind Cloudflare Proxy (`Full (strict)` TLS, WebSockets on).

### Live apps & revisions (`skilient-rg`, `uaenorth`)
- `skilient-web--0000004` (`ghcr.io/skilient/web:6821ca0645da5a69a03060a2c4d45bf3f3654fc5` + live env updates `REALTIME_URL=https://realtime.skilient.com`, `EMAIL_WEBHOOK_SECRET`, `GITHUB_APP_CLIENT_ID`) — Healthy, 100% traffic.
- `skilient-core-a--0000003` (`ghcr.io/skilient/services:6821ca0645da5a69a03060a2c4d45bf3f3654fc5`) — Healthy, 100% traffic.
- `skilient-core-b--0000003` (`ghcr.io/skilient/services:6821ca0645da5a69a03060a2c4d45bf3f3654fc5`) — Healthy, 100% traffic.
- `skilient-realtime--0000003` (`ghcr.io/skilient/services:6821ca0645da5a69a03060a2c4d45bf3f3654fc5`) — Healthy, 100% traffic.
- All older revisions deactivated (`activeRevisionsMode: 'Multiple'` keeps old revisions holding DB connections unless deactivated after each rollout).

### Code & IaC fixes landed on `azure` (`53177bd..7575ada`)
- **Postgres connection budget (`8acd30b`):** raised `skilient-pg` `max_connections` from 50 to 100 (codified in `deploy/modules/data.bicep`), lowered Azure Postgres pool `max` from 5 to 2 in `packages/host/src/boot.ts`, cleaned up duplicate internal URLs and fixed `commsEmailOwner` role GUID (`09976791-48a7-449e-bb21-39d1a415f350`) in `deploy/modules/apps.bicep`.
- **Realtime HTTP/1.1 port (`bd73d3b`):** changed `skilient-realtime` ingress `targetPort` from `8080` (h2c-only) to `8081` (HTTP/1.1 for `/readyz` and WebSocket `GET /realtime`).
- **Auth, Turnstile, Email, Google OAuth (`6821ca0`):**
  - Added `acsMailer` to `services/identity/src/deps.ts` and wired `services/identity/src/index.ts` to auto-select ACS (`security@skilient.com`, managed identity) when `NOTIFY_EMAIL_ENDPOINT` is set.
  - Updated `services/identity/src/captcha.ts` to fall back from `IDENTITY_APP_URL` to `APP_URL`, and added `IDENTITY_APP_URL` + `GOOGLE_CLIENT_ID` (`webGoogleEnv`) to `coreA` in `deploy/modules/apps.bicep`.
  - Updated `apps/web/lib/security/turnstile.ts` to fall back from `TURNSTILE_SITE_KEY` to `NEXT_PUBLIC_TURNSTILE_SITE_KEY` so Next.js inlines the build-time Turnstile site key.
  - Added `sslmode=require` support in `tools/cutover/src/cli.ts` and 3x retry / concurrency 2 in `tools/cutover/src/file-sync.ts`.
- **Custom domains & Cloudflare lockdown (`7a6011e`, `bbd7d38`):**
  - Declared `customDomains` (`skilient.com`, `www.skilient.com`, `realtime.skilient.com`) in `deploy/modules/apps.bicep` referencing the issued managed certs so future Bicep deploys preserve TLS bindings.
  - Defaulted `cloudflareIpRanges` in `deploy/main.bicep` to Cloudflare's 15 published IPv4 ranges and applied them live on `skilient-web` and `skilient-realtime` (`403` direct on `*.azurecontainerapps.io`, `200` via Cloudflare).
  - Updated `web`'s `REALTIME_URL` to `https://realtime.skilient.com`.
- **GitHub Connect (`d50bc71`, `7575ada`):**
  - Added `GITHUB_APP_CLIENT_ID` to `webGithubEnv` in `deploy/modules/apps.bicep` (and applied live to `skilient-web--0000004`).
  - Raised `work().connectGithub` RPC timeout to `8s` in `apps/web/app/api/github/callback/route.ts` (`7575ada`, lands on next `web` image build).

### DNS, TLS & webhooks
- Migrated `skilient.com` nameservers at Hostinger from Vercel (`ns1/ns2.vercel-dns.com`) to Cloudflare (`amos.ns.cloudflare.com`, `dara.ns.cloudflare.com`).
- Preserved Zoho MX, SPF/DMARC, Google/Zoho/MS/Brevo TXT verifications, and all DKIM CNAMEs (unproxied), added `CAA 0 issue "digicert.com"` for Azure Managed Certs, and enabled Cloudflare Proxy + `www.skilient.com/* -> 301 https://skilient.com/${1}` (preserving query string).
- Bound Azure Managed TLS certificates (`SniEnabled`): `mc-skilient-env-skilient-com-1933`, `mc-skilient-env-www-skilient-com-9357`, `mc-skilient-env-realtime-skilien-6967`.
- Registered `Microsoft.EventGrid`, stored `email-webhook-secret` in Key Vault (`EMAIL_WEBHOOK_SECRET` on `skilient-web`), created system topic `skilient-comms-events` and webhook subscription `email-delivery-to-trust` (`https://skilient.com/api/webhooks/email?key=...`) — validation handshake succeeded.
- Updated Google OAuth redirect URI (`https://skilient.com/auth/callback`) and SkilientApp GitHub callback/webhook URLs (`https://skilient.com/api/github/{callback,webhook}`).

### Supabase data cutover (completed 2026-12-05)
- Ran `tools/cutover/src/cli.ts` (`freeze` → `load` → `sync-files` → `verify`) over a temporary Alpine SSH-tunnel Container App (`skilient-jump`, deleted immediately after).
- Migrated all 13 services (16 accounts/profiles, 283 universities, 364 domains, 99 backfilled entitlements, 4 schedules) and all 14/14 Storage objects to `skilientsttohnfutbiqx5a` (`mediaRowsImported: 14`).
- `verify`: `gateParity.ok: true` (0 mismatches), `codes.ok: true` (15/15 CV Ed25519 signatures verified). Verified live sign-up (Turnstile), ACS email sending, Google OAuth + 2FA, GitHub connect + repo harvest, and realtime WebSockets.

### Remaining follow-ups
- Merge `azure` → `main` when ready.
- `GITHUB_WEBHOOK_SECRET` was missing on `skilient-web` from the cutover, so all 28 GitHub deliveries logged from 2026-12-05 to 2026-12-28 got a 503 (`not_configured`). Set 2026-12-30 from Key Vault `github-webhook-secret` (revision `skilient-web--0000012`); the same value was pasted on SkilientApp's page the same day, and a real push was then accepted (202) and extracted.
- Before scaling above 1 replica: enable PgBouncer (verify `LISTEN` and `SET ROLE` against transaction pooling) or upgrade Postgres above `Standard_B1ms`, and consider `activeRevisionsMode: 'Single'` (or automated post-deploy revision deactivation).
- Later: narrow `commsEmailOwner` on `skilient-comms` to a custom role.
- Day 14 (2026-12-19): archive final Supabase backup to Blob Storage and shut down frozen Supabase & Vercel projects.
