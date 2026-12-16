// Container Apps manual job for running k6 load tests inside the preview VNet (skilient-preview-rg).
// Reuses the preview foundation's managed environment, Key Vault, storage account, Postgres server,
// and jobs identity (`skilprev-jobs-id`, which already holds Key Vault Secrets User, Storage Blob Data
// Contributor, and Postgres Entra admin in deploy/preview/foundation.bicep). Never targets production.

targetScope = 'resourceGroup'

param location string = 'uaenorth'
param prefix string = 'skilprev'

@description('Name of the Container Apps load-runner job.')
param jobName string = '${prefix}-load-runner'

@description('Short appName of the target preview instance (deploy/preview/instance.bicep), used to build default CORE_URL and REALTIME_URL.')
@maxLength(10)
param appName string = 'load'

@description('Target preview database name (must be allowed by packages/host/src/migrate-all.ts; default load).')
param dbName string = 'load'

@description('Container image built from tools/load/Dockerfile (e.g. ghcr.io/skilient/load-runner:<tag>).')
param loadImage string

@description('GHCR user for the pull; the read-only token is Key Vault\'s ghcr-read-token.')
param ghcrUsername string

@description('Active identity signing key id(s) in the preview Key Vault, newest first (same format as PREVIEW_IDENTITY_SIGNING_KIDS). The first kid is mounted as IDENTITY_SIGNING_KID / IDENTITY_SIGNING_PRIVATE_KEY.')
param identitySigningKids string = ''

@description('vCPU allocation for the load runner (Consumption supports up to 4.0 for 1k VUs).')
param cpu string = '1.0'

@description('Memory allocation for the load runner (Consumption supports up to 8Gi for 1k VUs).')
param memory string = '2Gi'

@description('Maximum job execution duration in seconds.')
param replicaTimeout int = 3600

@description('Optional override for CORE_URL (defaults to internal HTTPS URL of <prefix>-<appName>-core).')
param coreUrl string = ''

@description('Optional override for REALTIME_URL (defaults to internal TCP port 8081 of <prefix>-<appName>-rt).')
param realtimeUrl string = ''

@description('Optional web URL passed as WEB_URL and APP_URL when browser vitals are enabled.')
param webUrl string = ''

@description('Load profile name passed as LOAD_PROFILE (smoke, beta, launch, busy, stress-1k).')
param loadProfile string = 'smoke'

@description('Threshold policy passed as LOAD_THRESHOLDS (prd or strict).')
param loadThresholds string = 'prd'

@description('Authentication mode passed as LOAD_AUTH_MODE (preminted or signin).')
param loadAuthMode string = 'preminted'

@description('Execution mode passed as LOAD_MODE (api for in-VNet runner, vitals for external browser run).')
param loadMode string = 'api'

@secure()
@description('Synthetic password for seeded load accounts (stored as a Container Apps job secret when provided).')
param loadPassword string = ''

@description('Unique run identifier used as the Blob Storage prefix under RESULTS_CONTAINER.')
param loadRunId string = 'manual'

@description('Private Blob Storage container for uploaded k6 and Postgres reports.')
param resultsContainer string = 'load-results'

@description('Optional overrides passed through to seed.mjs / k6 when non-empty.')
param loadUsers string = ''
param loadScale string = ''
param loadRamp string = ''
param loadHold string = ''
param loadPeakVus string = ''

var pgAdminLogin = 'skilprevadmin'

resource env 'Microsoft.App/managedEnvironments@2024-03-01' existing = {
  name: '${prefix}-env'
}

resource kv 'Microsoft.KeyVault/vaults@2023-07-01' existing = {
  name: take('${prefix}-kv-${uniqueString(resourceGroup().id)}', 24)
}

resource storage 'Microsoft.Storage/storageAccounts@2023-05-01' existing = {
  name: toLower(take('${replace(prefix, '-', '')}st${uniqueString(resourceGroup().id)}', 24))
}

resource blobService 'Microsoft.Storage/storageAccounts/blobServices@2023-05-01' existing = {
  parent: storage
  name: 'default'
}

resource loadResultsContainer 'Microsoft.Storage/storageAccounts/blobServices/containers@2023-05-01' = {
  parent: blobService
  name: resultsContainer
  properties: {
    publicAccess: 'None'
  }
}

resource pg 'Microsoft.DBforPostgreSQL/flexibleServers@2024-08-01' existing = {
  name: '${prefix}-pg'
}

// `skilprev-jobs-id` already holds Key Vault Secrets User on `kv` and Storage Blob Data Contributor on `storage`
// from deploy/preview/foundation.bicep, so this deployment requires no extra RBAC writes.
resource jobsId 'Microsoft.ManagedIdentity/userAssignedIdentities@2023-01-31' existing = {
  name: '${prefix}-jobs-id'
}

var effectiveCoreUrl = empty(coreUrl) ? 'https://${prefix}-${appName}-core.internal.${env.properties.defaultDomain}' : coreUrl
var effectiveRealtimeUrl = empty(realtimeUrl) ? 'https://${prefix}-${appName}-rt.internal.${env.properties.defaultDomain}' : realtimeUrl
var activeIdentitySigningKid = empty(identitySigningKids) ? '' : trim(first(split(identitySigningKids, ',')))

var baseSecrets = [
  {
    name: 'ghcr-read-token'
    keyVaultUrl: '${kv.properties.vaultUri}secrets/ghcr-read-token'
    identity: jobsId.id
  }
  {
    name: 'postgres-admin-password'
    keyVaultUrl: '${kv.properties.vaultUri}secrets/postgres-admin-password'
    identity: jobsId.id
  }
  {
    name: 'service-token-key'
    keyVaultUrl: '${kv.properties.vaultUri}secrets/service-token-key'
    identity: jobsId.id
  }
  {
    name: 'community-ticket-key'
    keyVaultUrl: '${kv.properties.vaultUri}secrets/community-ticket-key'
    identity: jobsId.id
  }
  {
    name: 'credentials-signing-key'
    keyVaultUrl: '${kv.properties.vaultUri}secrets/credentials-signing-key'
    identity: jobsId.id
  }
]

var loadPasswordSecret = empty(loadPassword) ? [] : [
  {
    name: 'load-password'
    value: loadPassword
  }
]

var identitySigningSecret = empty(activeIdentitySigningKid) ? [] : [
  {
    name: 'identity-signing-private-key'
    keyVaultUrl: '${kv.properties.vaultUri}secrets/identity-signing-key-${activeIdentitySigningKid}'
    identity: jobsId.id
  }
]

var baseEnv = [
  {
    name: 'SKILIENT_ENV'
    value: 'preview'
  }
  {
    name: 'DB_NAME'
    value: dbName
  }
  {
    name: 'DB_HOST'
    value: pg.properties.fullyQualifiedDomainName
  }
  {
    name: 'DB_ADMIN_USER'
    value: pgAdminLogin
  }
  {
    name: 'DB_ADMIN_PASSWORD'
    secretRef: 'postgres-admin-password'
  }
  {
    name: 'CORE_URL'
    value: effectiveCoreUrl
  }
  {
    name: 'REALTIME_URL'
    value: effectiveRealtimeUrl
  }
  {
    name: 'PGHOST'
    value: pg.properties.fullyQualifiedDomainName
  }
  {
    name: 'PGPORT'
    value: '5432'
  }
  {
    name: 'PGDATABASE'
    value: dbName
  }
  {
    name: 'PGUSER'
    value: pgAdminLogin
  }
  {
    name: 'PGPASSWORD'
    secretRef: 'postgres-admin-password'
  }
  {
    name: 'PGSSLMODE'
    value: 'require'
  }
  {
    name: 'AZURE_CLIENT_ID'
    value: jobsId.properties.clientId
  }
  {
    name: 'KEY_VAULT_URL'
    value: kv.properties.vaultUri
  }
  {
    name: 'STORAGE_ACCOUNT_NAME'
    value: storage.name
  }
  {
    name: 'RESULTS_CONTAINER'
    value: resultsContainer
  }
  {
    name: 'LOAD_PROFILE'
    value: loadProfile
  }
  {
    name: 'LOAD_THRESHOLDS'
    value: loadThresholds
  }
  {
    name: 'LOAD_AUTH_MODE'
    value: loadAuthMode
  }
  {
    name: 'LOAD_MODE'
    value: loadMode
  }
  {
    name: 'LOAD_RUN_ID'
    value: loadRunId
  }
  {
    name: 'LOAD_FIXTURES'
    value: '/tmp/fixtures.json'
  }
  {
    name: 'SERVICE_TOKEN_KEY'
    secretRef: 'service-token-key'
  }
  {
    name: 'COMMUNITY_TICKET_KEY'
    secretRef: 'community-ticket-key'
  }
  {
    name: 'CREDENTIALS_SIGNING_KEY'
    secretRef: 'credentials-signing-key'
  }
]

var loadPasswordEnv = empty(loadPassword) ? [] : [
  {
    name: 'LOAD_PASSWORD'
    secretRef: 'load-password'
  }
]

var identitySigningEnv = empty(activeIdentitySigningKid) ? [] : [
  {
    name: 'IDENTITY_SIGNING_KID'
    value: activeIdentitySigningKid
  }
  {
    name: 'IDENTITY_SIGNING_PRIVATE_KEY'
    secretRef: 'identity-signing-private-key'
  }
]

var optionalOverridesEnv = concat(
  empty(webUrl) ? [] : [
    {
      name: 'WEB_URL'
      value: webUrl
    }
    {
      name: 'APP_URL'
      value: webUrl
    }
  ],
  empty(loadUsers) ? [] : [
    {
      name: 'LOAD_USERS'
      value: loadUsers
    }
  ],
  empty(loadScale) ? [] : [
    {
      name: 'LOAD_SCALE'
      value: loadScale
    }
  ],
  empty(loadRamp) ? [] : [
    {
      name: 'LOAD_RAMP'
      value: loadRamp
    }
  ],
  empty(loadHold) ? [] : [
    {
      name: 'LOAD_HOLD'
      value: loadHold
    }
  ],
  empty(loadPeakVus) ? [] : [
    {
      name: 'LOAD_PEAK_VUS'
      value: loadPeakVus
    }
  ]
)

resource loadRunner 'Microsoft.App/jobs@2024-03-01' = {
  name: jobName
  location: location
  identity: {
    type: 'UserAssigned'
    userAssignedIdentities: {
      '${jobsId.id}': {}
    }
  }
  properties: {
    environmentId: env.id
    configuration: {
      secrets: concat(baseSecrets, loadPasswordSecret, identitySigningSecret)
      registries: [
        {
          server: 'ghcr.io'
          username: ghcrUsername
          passwordSecretRef: 'ghcr-read-token'
        }
      ]
      triggerType: 'Manual'
      replicaTimeout: replicaTimeout
      replicaRetryLimit: 0
      manualTriggerConfig: {
        parallelism: 1
        replicaCompletionCount: 1
      }
    }
    template: {
      containers: [
        {
          // Container name matches `${job##*-}` for `skilprev-load-runner` so deploy/preview/scripts/run-job.sh can tail logs on failure.
          name: 'runner'
          image: loadImage
          resources: {
            cpu: json(cpu)
            memory: memory
          }
          env: concat(baseEnv, loadPasswordEnv, identitySigningEnv, optionalOverridesEnv)
        }
      ]
    }
  }
  dependsOn: [
    loadResultsContainer
  ]
}

output jobName string = loadRunner.name
output storageAccountName string = storage.name
output resultsContainer string = loadResultsContainer.name
output coreUrl string = effectiveCoreUrl
output realtimeUrl string = effectiveRealtimeUrl
