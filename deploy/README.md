# Azure floor (Bicep)

The floor from `docs/azure/prd.md`: `web`, `core-a`, `core-b`, `realtime` (Container Apps), four jobs, one private PostgreSQL 17 server, Blob Storage, Key Vault, Log Analytics, the private DNS zone, and the $40 and $55 budget alerts.

**Status:** compiles cleanly (`az bicep build --file deploy/main.bicep`, 0 warnings). Full deploy (`deployApps=true`), Cloudflare DNS/proxy + origin IP lockdown, ACS Event Grid email delivery webhook, and the Supabase production data cutover are **live** as of 2026-12-06 (`https://skilient.com`, `https://realtime.skilient.com`; see `docs/azure/deploy-status.md`). Note: while `activeRevisionsMode` is `Multiple`, deactivate old revisions after each rollout so they do not hold Postgres connections.

**Previews and staging** live in their own resource group and templates (`deploy/preview/`), deployed by GitHub Actions; see `docs/azure/preview-envs.md`. Nothing in this file deploys them, and nothing there touches `skilient-rg`.

## Full deploy (`deployApps=true`, W14)

Each step needs the one before it.

1. **Postgres admin password into Key Vault** (once). The migrate and batch jobs sign in as `skilientadmin` with it to create schemas, roles and the platform purge; the containers never see it.

   ```bash
   read -rs PG_PW && printf %s "$PG_PW" | az keyvault secret set --vault-name skilient-kv-tohnfutbiqx5 \
     --name postgres-admin-password --file /dev/stdin --query id -o tsv; unset PG_PW
   ```

2. **Public build values as repository variables** (once; public values compiled into the browser bundle): `NEXT_PUBLIC_TURNSTILE_SITE_KEY`, `NEXT_PUBLIC_VAPID_PUBLIC_KEY` (the public half of Key Vault's `notify-vapid-keys`), `NEXT_PUBLIC_POSTHOG_KEY`, `NEXT_PUBLIC_SENTRY_DSN`. Example: `gh variable set NEXT_PUBLIC_TURNSTILE_SITE_KEY --body '<site key>'`. Empty values build, but signup's captcha and push stay off.

3. **Images.** The first push goes from a laptop with your own token: a workflow's token may not create a new package in the organisation (the first run of `images.yml` was refused with `permission_denied` although it held `packages: write`). From a clean copy of the commit:

   ```bash
   git fetch origin && SHA=$(git rev-parse origin/azure)
   git worktree add /tmp/skl-$SHA origin/azure && cd /tmp/skl-$SHA
   docker build -f packages/host/Dockerfile -t ghcr.io/skilient/services:$SHA .
   docker build -f apps/web/Dockerfile -t ghcr.io/skilient/web:$SHA \
     --build-arg NEXT_PUBLIC_REALTIME_URL=https://realtime.skilient.com \
     --build-arg NEXT_PUBLIC_TURNSTILE_SITE_KEY=<site key> --build-arg NEXT_PUBLIC_VAPID_PUBLIC_KEY=<public key> \
     --build-arg NEXT_PUBLIC_POSTHOG_KEY=<phc_...> --build-arg NEXT_PUBLIC_SENTRY_DSN=<dsn> .
   read -rs GH_PUSH && printf %s "$GH_PUSH" | docker login ghcr.io -u Ahmed-Mursileen --password-stdin; unset GH_PUSH
   docker push ghcr.io/skilient/services:$SHA && docker push ghcr.io/skilient/web:$SHA
   cd - && git worktree remove /tmp/skl-$SHA
   ```

   Then on GitHub, Skilient → Packages → each package → Package settings: keep it private, connect it to `Skilient/skilient`, and under Manage Actions access give the repository **Write**. From then on `.github/workflows/images.yml` can push (push a tag `images-<short sha>`); it reads the four public values from repository variables of the same names.

4. **Deploy.** `ghcrToken` is a classic token with only `read:packages` (the packages are private). The same `pgAdminPassword` as the server's.

   ```bash
   SHA=<commit from the Images run>
   printf 'Postgres admin password: '; read -rs PG_PW; echo
   printf 'GHCR read token: '; read -rs CR_PAT; echo
   az deployment group what-if -g skilient-rg -n main -f deploy/main.bicep \
     -p pgAdminPassword="$PG_PW" -p budgetContactEmails='["<alert email>"]' \
     -p webImage=ghcr.io/skilient/web:$SHA -p serviceImage=ghcr.io/skilient/services:$SHA -p jobImage=ghcr.io/skilient/services:$SHA \
     -p ghcrUsername=Ahmed-Mursileen -p ghcrToken="$CR_PAT" \
     -p identitySigningKids=id-20261204-ea841e78
   # then the same with `create` instead of `what-if`
   unset PG_PW CR_PAT
   ```

   The jobs run the services image (`jobImage` = `serviceImage`): `JOB` picks migrate, batch, render or harvest. The deploy makes `skilient-jobs-id` the server's Entra admin (`modules/pg-entra-admin.bicep`). If a job or web fails on a Key Vault reference right after its role assignment (propagation can take minutes), run the same `create` again.

5. **Migrate, then restart.** The containers start before their schemas exist and fail their readiness checks until this runs:

   ```bash
   az containerapp job start -g skilient-rg -n skilient-migrate
   az containerapp job execution list -g skilient-rg -n skilient-migrate --query "[0].properties.status" -o tsv   # Succeeded
   for app in skilient-core-a skilient-core-b skilient-realtime skilient-web; do
     az containerapp revision restart -g skilient-rg -n $app --revision $(az containerapp show -g skilient-rg -n $app --query properties.latestRevisionName -o tsv)
   done
   ```

   The migrate job (`packages/host/src/migrate-all.ts`) creates a Postgres user for each container's managed identity (as the Entra admin), then the platform and service migrations, the `svc_<name>` roles and each identity's right to `SET ROLE` to exactly the services its container hosts (`DB_GRANTS`). It is safe to run on every deploy. Each container signs in as its identity and switches to `svc_<service>` at connection start (`DB_ENTRA_USER`).

6. **Check.** `az containerapp logs show -g skilient-rg -n skilient-core-a --tail 50` shows one `listening` line and no `keys_not_configured`; web's `/api/health` reports core-a, core-b, media and realtime.

### The foundation only (done 2026-12-04)

Deploy everything except the containers with `deployApps=false`: network, monitoring, the database, Key Vault, storage and the budget. This is enough to load secrets into Key Vault. The database runs (and costs) from here on.

While the subscription cannot create the database size yet (`docs/azure/deploy-status.md`), add `-p deployDatabase=false`: everything else is created and no admin password is needed. A later deploy without it adds the server.

```bash
# Once per subscription: the resource providers the floor uses.
for ns in Microsoft.Network Microsoft.OperationalInsights Microsoft.Insights Microsoft.DBforPostgreSQL \
          Microsoft.KeyVault Microsoft.Storage Microsoft.App Microsoft.ManagedIdentity Microsoft.Consumption; do
  az provider register --namespace "$ns" -o none
done

printf 'Postgres admin password: '; read -rs PG_PW; echo
az deployment group what-if -g skilient-rg -n main -f deploy/main.bicep \
  -p deployApps=false -p pgAdminPassword="$PG_PW" -p budgetContactEmails='["<alert email>"]'
az deployment group create -g skilient-rg -n main -f deploy/main.bicep \
  -p deployApps=false -p pgAdminPassword="$PG_PW" -p budgetContactEmails='["<alert email>"]'
unset PG_PW

# Check: prints the vault's name (skilient-kv-...).
az deployment group show -g skilient-rg -n main --query properties.outputs.keyVaultName.value -o tsv
```

### GitHub App (optional parameters)

The App is **SkilientApp** (https://github.com/apps/skilientapp). Its ids are public, not secrets. Add these lines to both commands **only after** the four Key Vault secrets exist (`github-app-private-key`, `github-app-client-secret`, `work-github-token-key`, `github-webhook-secret`; `docs/azure/setup-checklist.md` section 4): with the ids set, work reads the first three at startup and a missing one stops `core-b` from starting; web's revision needs the fourth.

```bash
  -p githubAppId=5098600 \
  -p githubClientId=Iv23lisejML8tk7pljdJ \
  -p githubAppSlug=skilientapp
```

- `githubAppId` and `githubClientId` become `WORK_GITHUB_APP_ID` and `WORK_GITHUB_CLIENT_ID` on `core-b` (which hosts work) and the `harvest` job. Both must be set; with either empty, neither variable is added and GitHub stays off (Connect GitHub is refused, the harvest job does nothing).
- `githubAppSlug` becomes `GITHUB_APP_SLUG` on `web`, for the install link (W13). With it and `githubClientId` set, web also gets `GITHUB_WEBHOOK_SECRET` from Key Vault `github-webhook-secret`. Empty leaves them out, and `/api/github/webhook` then answers 503 to every delivery.
- If work moves to another container, move `workGithubEnv` in `modules/apps.bicep` with it.

### Turning GitHub on (runbook)

Run after the first deploy (it creates the vault, `skilient-kv-<suffix>`) and before the cutover. Do not generate the App's private key or client secret until the vault exists, so they never wait anywhere else. Never paste a secret into chat, a file in the repo, or a command line; the steps below read each one from a hidden prompt or a file and delete the file afterwards.

**Step 1. Put the three secrets in Key Vault.**

```bash
RG=skilient-rg
VAULT=$(az keyvault list -g "$RG" --query "[?starts_with(name,'skilient-kv-')].name | [0]" -o tsv)
[ -n "$VAULT" ] || { echo "No skilient-kv-* vault in $RG: run 'Deploy (first time)' first."; return 1 2>/dev/null || exit 1; }
VAULT_ID=$(az keyvault show -n "$VAULT" --query id -o tsv)

# The vault uses Azure RBAC: give yourself write access to secrets (once per vault). It takes a minute or two
# to apply: wait before the next lines, or the first upload is refused (ForbiddenByRbac). Each shred runs only
# if its upload succeeded (&&), so a refused upload never destroys the file.
az role assignment create --role "Key Vault Secrets Officer" \
  --assignee "$(az ad signed-in-user show --query id -o tsv)" --scope "$VAULT_ID"

# 1. The App's private key: on the App's page, General → Private keys → Generate a private key (a .pem downloads).
#    Name the exact file: GitHub names it skilientapp.<date>.private-key.pem, and an older key may sit next to it.
ls -l ~/Downloads/skilientapp.*.private-key.pem
KEY=~/Downloads/skilientapp.<today, YYYY-MM-DD>.private-key.pem
az keyvault secret set --vault-name "$VAULT" --name github-app-private-key --file "$KEY" -o none && shred -u "$KEY"; unset KEY

# 2. The App's client secret: General → Client secrets → Generate a new client secret. Paste at the hidden prompt.
umask 077; printf 'Client secret: '; read -rs CS; echo; printf '%s' "$CS" > "$HOME/.cs.tmp"; unset CS
az keyvault secret set --vault-name "$VAULT" --name github-app-client-secret --file "$HOME/.cs.tmp" -o none && shred -u "$HOME/.cs.tmp"

# 3. The key that seals students' GitHub tokens: 32 random bytes, base64url. Generate once; never rotate casually
#    (a new key makes every stored token unreadable and students must reconnect).
umask 077; openssl rand 32 | base64 | tr '+/' '-_' | tr -d '=\n' > "$HOME/.tk.tmp"
az keyvault secret set --vault-name "$VAULT" --name work-github-token-key --file "$HOME/.tk.tmp" -o none && shred -u "$HOME/.tk.tmp"

# Check: names only, never values.
az keyvault secret list --vault-name "$VAULT" --query "[?starts_with(name,'github-') || name=='work-github-token-key'].name" -o tsv
```

The check must print all four names, so make the webhook secret too. It must equal the one on the App's page (General → Webhook → Secret); web checks every delivery's signature with it:

```bash
head -c 32 /dev/urandom | basenc --base64url | tr -d '\n=' | az keyvault secret set --vault-name "$VAULT" --name github-webhook-secret --file /dev/stdin --encoding utf-8 -o none
# Copy it to the clipboard without showing it, paste it on the App's page, save, then clear the clipboard.
az keyvault secret show --vault-name "$VAULT" --name github-webhook-secret --query value -o tsv | tr -d '\n' | wl-copy
wl-copy --clear
```

**Step 2. Redeploy with the GitHub ids.** The same command as "Deploy (first time)", plus the three lines:

```bash
printf 'Postgres admin password: '; read -rs PG_PW; echo
az deployment group create -g skilient-rg -f deploy/main.bicep \
  -p pgAdminPassword="$PG_PW" \
  -p webImage=ghcr.io/skilient/web:<commit> \
  -p serviceImage=ghcr.io/skilient/services:<commit> \
  -p jobImage=ghcr.io/skilient/jobs:<commit> \
  -p ghcrUsername=Ahmed-Mursileen \
  -p ghcrToken="$CR_PAT" \
  -p budgetContactEmails='["<alert email>"]' \
  -p githubAppId=5098600 \
  -p githubClientId=Iv23lisejML8tk7pljdJ \
  -p githubAppSlug=skilientapp
unset PG_PW

# Check: core-b is running with the two variables, and started cleanly.
az containerapp show -g skilient-rg -n skilient-core-b \
  --query "properties.template.containers[0].env[?starts_with(name,'WORK_GITHUB')].name" -o tsv
az containerapp logs show -g skilient-rg -n skilient-core-b --tail 50 | grep -i -E "error|github" | head
```

Run `what-if` with the same parameters first, as for the first deploy.

**Step 3. At the cutover (not before): point the App at Azure.** On https://github.com/settings/apps/skilientapp (or the organisation's Developer settings), General:

- **Callback URL:** change to `https://skilient.com/api/github/callback`.
- **Webhook URL:** change to `https://skilient.com/api/github/webhook`. Not `www`: it redirects, and GitHub does not follow redirects.
- **Webhook secret:** unchanged, unless you rotate it; if you do, update `github-webhook-secret` in Key Vault at the same moment.
- Save, then on Advanced → Recent deliveries press **Redeliver** on one push and check it returns 202 (a ping returns 200; 401 means the two secrets differ, 503 that web has none).

Until the cutover, production keeps the Vercel URLs. This is also in `docs/azure/setup-checklist.md` section 8 and the PRD's cutover runbook (T+45 minutes).

## Why deploys run from a laptop for now

The PRD says Bicep is deployed by GitHub Actions. That needs the Postgres admin password from somewhere, and the options are a GitHub secret or a Key Vault secret that must exist before the first deploy. A GitHub secret breaks the rule that secrets live only in Key Vault. So the first deploy takes the password at the prompt. Once Key Vault exists, the password can be stored there and the deploy can move to Actions. That choice is open; see the decision log.

## Known gaps

- Compiled, not yet what-if tested with `deployApps=true`.
- Container images on GitHub Container Registry are private. Each app and job pulls them with `ghcrToken` (a secure parameter) and `ghcrUsername`. The token sits in the apps' secret store, not Key Vault; see docs/decisions.md (2026-11-24).
- The render and harvest jobs are no-ops: those queues drain inside core-a and core-b (`packages/host/src/main.ts`).
- Cloudflare address ranges are empty, so `web` and `realtime` accept traffic from anywhere until cutover. Pass `cloudflareIpRanges` at cutover.
- The five alert rules are not in the templates (the database roles are made by the migrate job). The PRD steps 2 and 3 and section "Alerts" cover them.
- The PostgreSQL server uses classic Premium SSD (`Premium_LRS`, P4, 32 GB), set explicitly: Premium SSD v2 refuses Burstable sizes.
