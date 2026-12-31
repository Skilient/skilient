// One preview (docs/azure/preview-envs.md): a pull request's `pr-<n>`, or staging's `main`. Three container apps
// at zero replicas when idle (web, one core hosting every service, realtime) and three manual jobs (migrate,
// seed, dropdb), in the preview foundation's environment (deploy/preview/foundation.bicep). Deployed by
// .github/workflows/preview.yml and staging.yml; deleted with the pull request.

targetScope = 'resourceGroup'

param location string = 'uaenorth'
param prefix string = 'skilprev'

@description('Short name in app names: pr<n>, stg, or load. Lowercase letters and digits.')
@maxLength(10)
param appName string

@description('The preview database: pr_<n>, main, or load (packages/host/src/migrate-all.ts refuses anything else).')
param dbName string

@description('Public hostnames, e.g. pr-12.skilient.com and pr-12-rt.skilient.com. Bound only when the foundation has its certificate.')
param webHostname string
param realtimeHostname string
param bindHostnames bool = true

@description('Deploy the web container app. Set false for API-only load runs when browser vitals are disabled.')
param deployWeb bool = true

@description('Expose realtime with external ingress (true for previews/staging; false keeps realtime internal to the Container Apps environment).')
param realtimeExternal bool = true

@description('Allow traffic from the Container Apps environment subnet (10.20.0.0/23) alongside Cloudflare ranges on external ingress.')
param allowEnvironmentIngress bool = false

param webImage string = ''
param serviceImage string
param seedImage string

@description('Optional scale, resource, and connection-pool overrides. Defaults preserve PR/staging preview behavior.')
param coreMinReplicas int = 0
param coreMaxReplicas int = 1
param coreCpu string = '0.5'
param coreMemory string = '1Gi'
param rtMinReplicas int = 0
param rtMaxReplicas int = 1
param rtCpu string = '0.25'
param rtMemory string = '0.5Gi'
param webMinReplicas int = 0
param webMaxReplicas int = 1
param webCpu string = '0.5'
param webMemory string = '1Gi'
@description('Postgres connection pool size per service (DB_POOL_MAX, integer 1..10).')
param dbPoolMax string = '2'

@description('GHCR user for the pull; the read-only token is Key Vault\'s ghcr-read-token.')
param ghcrUsername string

@description('Active identity signing key id(s) in the preview Key Vault, newest first.')
param identitySigningKids string

@description('The web OAuth client id identity checks the Android app\'s Google ID tokens against (public). Empty: Google sign-in is off.')
param googleClientId string = ''

@description('Seed the demo world as well (tools/e2e-stack/src/demo): 500 invented students for screenshots.')
param demoWorld bool = false

param cloudflareIpRanges array = [
  '173.245.48.0/20'
  '103.21.244.0/22'
  '103.22.200.0/22'
  '103.31.4.0/22'
  '141.101.64.0/18'
  '108.162.192.0/18'
  '190.93.240.0/20'
  '188.114.96.0/20'
  '197.234.240.0/22'
  '198.41.128.0/17'
  '162.158.0.0/15'
  '104.16.0.0/13'
  '104.24.0.0/14'
  '172.64.0.0/13'
  '131.0.72.0/22'
]

var pgAdminLogin = 'skilprevadmin'
var coreServices = 'identity,people,content,notify,trust,media,messaging,community,work,ranking,credentials,market,billing'

resource env 'Microsoft.App/managedEnvironments@2024-03-01' existing = {
  name: '${prefix}-env'
}

resource cert 'Microsoft.App/managedEnvironments/certificates@2024-03-01' existing = {
  parent: env
  name: 'origin-wildcard'
}

resource kv 'Microsoft.KeyVault/vaults@2023-07-01' existing = {
  name: take('${prefix}-kv-${uniqueString(resourceGroup().id)}', 24)
}

resource storage 'Microsoft.Storage/storageAccounts@2023-05-01' existing = {
  name: toLower(take('${replace(prefix, '-', '')}st${uniqueString(resourceGroup().id)}', 24))
}

resource pg 'Microsoft.DBforPostgreSQL/flexibleServers@2024-08-01' existing = {
  name: '${prefix}-pg'
}

resource webId 'Microsoft.ManagedIdentity/userAssignedIdentities@2023-01-31' existing = {
  name: '${prefix}-web-id'
}

resource coreId 'Microsoft.ManagedIdentity/userAssignedIdentities@2023-01-31' existing = {
  name: '${prefix}-core-id'
}

resource realtimeId 'Microsoft.ManagedIdentity/userAssignedIdentities@2023-01-31' existing = {
  name: '${prefix}-realtime-id'
}

resource jobsId 'Microsoft.ManagedIdentity/userAssignedIdentities@2023-01-31' existing = {
  name: '${prefix}-jobs-id'
}

var appUrl = 'https://${webHostname}'
var coreApp = '${prefix}-${appName}-core'
var coreUrl = 'https://${coreApp}.internal.${env.properties.defaultDomain}'
var mailpitUrl = 'http://${prefix}-mail'
var blobUrl = replace(storage.properties.primaryEndpoints.blob, '.net/', '.net')

var cfRestrictions = [for (range, i) in cloudflareIpRanges: {
  name: 'cloudflare-${i}'
  ipAddressRange: range
  action: 'Allow'
}]
var ingressRestrictions = allowEnvironmentIngress ? concat(cfRestrictions, [
  {
    // The environment's own subnet (deploy/modules/network.bicep), for in-VNet load runner traffic.
    name: 'environment'
    ipAddressRange: '10.20.0.0/23'
    action: 'Allow'
  }
]) : cfRestrictions

// Pulls from GHCR with Key Vault's read-only token. Azure refuses an identity here for any registry but its own;
// the app's identity is used only to read the token (ghcrSecret).
func registry(username string) object => {
  server: 'ghcr.io'
  username: username
  passwordSecretRef: 'ghcr-read-token'
}

func ghcrSecret(vaultUri string, identityId string) object => {
  name: 'ghcr-read-token'
  keyVaultUrl: '${vaultUri}secrets/ghcr-read-token'
  identity: identityId
}

func httpScale(concurrent string, minReplicas int, maxReplicas int) object => {
  minReplicas: minReplicas
  maxReplicas: maxReplicas
  rules: [
    {
      name: 'concurrent-requests'
      http: {
        metadata: {
          concurrentRequests: concurrent
        }
      }
    }
  ]
}

// What every preview process shares: SKILIENT_ENV=preview (no captcha, no real email, preview-only jobs allowed),
// two connections per service, the preview database and Key Vault.
var common = [
  {
    name: 'SKILIENT_ENV'
    value: 'preview'
  }
  {
    name: 'DB_HOST'
    value: pg.properties.fullyQualifiedDomainName
  }
  {
    name: 'DB_NAME'
    value: dbName
  }
  {
    // Not 1: an event consumer keeps its connection while it calls another service in this same container, and
    // with one each they can wait on each other for ever (the core then never starts; decision 2026-12-14).
    name: 'DB_POOL_MAX'
    value: dbPoolMax
  }
  {
    name: 'KEY_VAULT_URL'
    value: kv.properties.vaultUri
  }
  {
    name: 'USER_TOKEN_JWKS_URL'
    value: 'http://${coreApp}:8081/.well-known/jwks.json'
  }
]

resource core 'Microsoft.App/containerApps@2024-03-01' = {
  name: coreApp
  location: location
  identity: {
    type: 'UserAssigned'
    userAssignedIdentities: {
      '${coreId.id}': {}
    }
  }
  properties: {
    environmentId: env.id
    configuration: {
      secrets: [
        ghcrSecret(kv.properties.vaultUri, coreId.id)
      ]
      registries: [
        registry(ghcrUsername)
      ]
      activeRevisionsMode: 'Single'
      ingress: {
        external: false
        targetPort: 8080
        transport: 'http2'
        additionalPortMappings: [
          {
            external: false
            targetPort: 8081
            exposedPort: 8081
          }
        ]
      }
    }
    template: {
      containers: [
        {
          name: 'core'
          image: serviceImage
          resources: {
            cpu: json(coreCpu)
            memory: coreMemory
          }
          env: concat(common, [
            {
              name: 'SERVICES'
              value: coreServices
            }
            {
              name: 'CORE_A_URL'
              value: coreUrl
            }
            {
              name: 'CORE_B_URL'
              value: coreUrl
            }
            {
              name: 'AZURE_CLIENT_ID'
              value: coreId.properties.clientId
            }
            {
              name: 'DB_ENTRA_USER'
              value: coreId.name
            }
            {
              name: 'MEDIA_BLOB_URL'
              value: blobUrl
            }
            {
              name: 'STORAGE_ACCOUNT'
              value: storage.name
            }
            {
              name: 'APP_URL'
              value: appUrl
            }
            {
              name: 'IDENTITY_APP_URL'
              value: appUrl
            }
            {
              name: 'IDENTITY_SIGNING_KIDS'
              value: identitySigningKids
            }
            {
              name: 'IDENTITY_MAILER'
              value: 'mailpit'
            }
            {
              name: 'MAILPIT_URL'
              value: mailpitUrl
            }
          ], empty(googleClientId) ? [] : [
            {
              name: 'GOOGLE_CLIENT_ID'
              value: googleClientId
            }
          ])
        }
      ]
      scale: httpScale('50', coreMinReplicas, coreMaxReplicas)
    }
  }
}

resource realtime 'Microsoft.App/containerApps@2024-03-01' = {
  name: '${prefix}-${appName}-rt'
  location: location
  identity: {
    type: 'UserAssigned'
    userAssignedIdentities: {
      '${realtimeId.id}': {}
    }
  }
  properties: {
    environmentId: env.id
    configuration: {
      secrets: [
        ghcrSecret(kv.properties.vaultUri, realtimeId.id)
      ]
      registries: [
        registry(ghcrUsername)
      ]
      activeRevisionsMode: 'Single'
      ingress: {
        external: realtimeExternal
        targetPort: 8081
        transport: 'auto'
        allowInsecure: false
        ipSecurityRestrictions: realtimeExternal ? ingressRestrictions : []
        customDomains: realtimeExternal && bindHostnames ? [
          {
            name: realtimeHostname
            bindingType: 'SniEnabled'
            certificateId: cert.id
          }
        ] : []
      }
    }
    template: {
      containers: [
        {
          name: 'realtime'
          image: serviceImage
          resources: {
            cpu: json(rtCpu)
            memory: rtMemory
          }
          env: concat(common, [
            {
              name: 'SERVICES'
              value: 'realtime'
            }
            {
              name: 'CORE_A_URL'
              value: coreUrl
            }
            {
              name: 'CORE_B_URL'
              value: coreUrl
            }
            {
              name: 'AZURE_CLIENT_ID'
              value: realtimeId.properties.clientId
            }
            {
              name: 'DB_ENTRA_USER'
              value: realtimeId.name
            }
          ])
        }
      ]
      scale: httpScale('50', rtMinReplicas, rtMaxReplicas)
    }
  }
}

resource web 'Microsoft.App/containerApps@2024-03-01' = if (deployWeb) {
  name: '${prefix}-${appName}-web'
  location: location
  identity: {
    type: 'UserAssigned'
    userAssignedIdentities: {
      '${webId.id}': {}
    }
  }
  properties: {
    environmentId: env.id
    configuration: {
      secrets: [
        ghcrSecret(kv.properties.vaultUri, webId.id)
        {
          name: 'service-token-key'
          keyVaultUrl: '${kv.properties.vaultUri}secrets/service-token-key'
          identity: webId.id
        }
        {
          name: 'credentials-export-secret'
          keyVaultUrl: '${kv.properties.vaultUri}secrets/credentials-export-secret'
          identity: webId.id
        }
      ]
      registries: [
        registry(ghcrUsername)
      ]
      activeRevisionsMode: 'Single'
      ingress: {
        external: true
        targetPort: 3000
        transport: 'auto'
        allowInsecure: false
        ipSecurityRestrictions: ingressRestrictions
        customDomains: bindHostnames ? [
          {
            name: webHostname
            bindingType: 'SniEnabled'
            certificateId: cert.id
          }
        ] : []
      }
    }
    template: {
      containers: [
        {
          name: 'web'
          image: webImage
          resources: {
            cpu: json(webCpu)
            memory: webMemory
          }
          env: [
            {
              name: 'CORE_A_URL'
              value: coreUrl
            }
            {
              name: 'CORE_B_URL'
              value: coreUrl
            }
            {
              name: 'REALTIME_URL'
              value: 'https://${realtimeHostname}'
            }
            {
              name: 'SERVICE_TOKEN_KEY'
              secretRef: 'service-token-key'
            }
            {
              name: 'CV_EXPORT_SECRET'
              secretRef: 'credentials-export-secret'
            }
            {
              name: 'USER_TOKEN_JWKS_URL'
              value: 'http://${coreApp}:8081/.well-known/jwks.json'
            }
            {
              // The Android app's gateway (docs/mobile/gateway.md): previews only, so production answers 404.
              name: 'APP_GATEWAY'
              value: 'on'
            }
          ]
        }
      ]
      scale: httpScale('20', webMinReplicas, webMaxReplicas)
    }
  }
}

// The jobs. migrate creates the database (DB_CREATE=1), the Postgres users for the shared identities and the
// schema; seed fills a new database with synthetic data, as the core; dropdb removes the database when the pull
// request closes (staging's `main` only with DB_RESET=1, which the staging workflow's reset passes).
var adminSecret = {
  name: 'postgres-admin-password'
  keyVaultUrl: '${kv.properties.vaultUri}secrets/postgres-admin-password'
  identity: jobsId.id
}
var adminEnv = [
  {
    name: 'DB_ADMIN_USER'
    value: pgAdminLogin
  }
  {
    name: 'DB_ADMIN_PASSWORD'
    secretRef: 'postgres-admin-password'
  }
  {
    name: 'AZURE_CLIENT_ID'
    value: jobsId.properties.clientId
  }
]
var dbGrants = string([
  {
    principal: coreId.name
    oid: coreId.properties.principalId
    services: split(coreServices, ',')
  }
  {
    principal: realtimeId.name
    oid: realtimeId.properties.principalId
    services: [
      'realtime'
    ]
  }
])

func job(image string, identityId string, secrets array, env array, vaultUri string) object => {
  identityId: identityId
  image: image
  secrets: concat([ghcrSecret(vaultUri, identityId)], secrets)
  env: env
}

var jobSpecs = {
  migrate: job(serviceImage, jobsId.id, [adminSecret], concat(common, adminEnv, [
    {
      name: 'JOB'
      value: 'migrate'
    }
    {
      name: 'DB_CREATE'
      value: '1'
    }
    {
      name: 'DB_ENTRA_ADMIN'
      value: jobsId.name
    }
    {
      name: 'DB_GRANTS'
      value: dbGrants
    }
  ]), kv.properties.vaultUri)
  dropdb: job(serviceImage, jobsId.id, [adminSecret], concat(common, adminEnv, [
    {
      name: 'JOB'
      value: 'preview-db-drop'
    }
  ]), kv.properties.vaultUri)
  seed: job(seedImage, coreId.id, [], concat(common, [
    {
      name: 'AZURE_CLIENT_ID'
      value: coreId.properties.clientId
    }
    {
      name: 'DB_ENTRA_USER'
      value: coreId.name
    }
    {
      name: 'CORE_URL'
      value: coreUrl
    }
    {
      name: 'MAILPIT_URL'
      value: mailpitUrl
    }
    {
      name: 'DEMO_WORLD'
      value: demoWorld ? '1' : ''
    }
  ]), kv.properties.vaultUri)
}

resource previewJobs 'Microsoft.App/jobs@2024-03-01' = [for name in ['migrate', 'dropdb', 'seed']: {
  name: '${prefix}-${appName}-${name}'
  location: location
  identity: {
    type: 'UserAssigned'
    userAssignedIdentities: {
      '${name == 'seed' ? coreId.id : jobsId.id}': {}
    }
  }
  properties: {
    environmentId: env.id
    configuration: {
      secrets: jobSpecs[name].secrets
      registries: [
        registry(ghcrUsername)
      ]
      triggerType: 'Manual'
      replicaTimeout: name == 'seed' && demoWorld ? 6900 : 1800
      replicaRetryLimit: 0
      manualTriggerConfig: {
        parallelism: 1
        replicaCompletionCount: 1
      }
    }
    template: {
      containers: [
        {
          name: name
          image: jobSpecs[name].image
          resources: {
            cpu: json('0.25')
            memory: '0.5Gi'
          }
          env: jobSpecs[name].env
        }
      ]
    }
  }
  dependsOn: [
    core
  ]
}]

output webFqdn string = deployWeb ? web!.properties.configuration.ingress.fqdn : ''
output realtimeFqdn string = realtime.properties.configuration.ingress.fqdn
output coreUrl string = coreUrl
output realtimeUrl string = 'https://${realtime.properties.configuration.ingress.fqdn}'
output customDomainVerificationId string = env.properties.customDomainConfiguration.customDomainVerificationId
output appUrl string = appUrl
