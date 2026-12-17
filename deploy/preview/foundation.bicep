// The preview foundation (docs/azure/preview-envs.md): everything the pull-request previews and staging share,
// in its own resource group (skilient-preview-rg), with nothing in common with production. Deployed once from a
// laptop, then again only when this file changes; the previews themselves are deploy/preview/instance.bicep.
//
//   az deployment group create -g skilient-preview-rg -n foundation -f deploy/preview/foundation.bicep \
//     -p pgAdminPassword="$PG_PW" -p budgetContactEmails='["<alert email>"]'
//
// Its own virtual network (not peered with production's), its own stoppable B1ms server, Key Vault, storage and
// identities. The preview identities have no role on anything in skilient-rg.

targetScope = 'resourceGroup'

param location string = 'uaenorth'

@description('Resource name prefix. Short: app names add -pr<n>-web and must stay within 32 characters.')
@maxLength(8)
param prefix string = 'skilprev'

param pgAdminLogin string = 'skilprevadmin'

@secure()
@description('The preview server\'s admin password. Typed at deploy time; then stored in the preview Key Vault as postgres-admin-password.')
param pgAdminPassword string

@description('Budget alert recipients.')
param budgetContactEmails array

@description('First day of the budget period, UTC.')
param budgetStartDate string = '2026-12-01T00:00:00Z'

@description('The preview budget, US dollars a month (decision 2026-12-12).')
param budgetAmount int = 10

@description('false until the Cloudflare Origin CA certificate for *.skilient.com is imported into the preview Key Vault as the certificate origin-certificate. Custom hostnames need it.')
param deployCertificate bool = false

@description('The Mailpit hostname (behind Cloudflare Access).')
param mailHostname string = 'mail-staging.skilient.com'

@description('Cloudflare IPv4 ranges (https://www.cloudflare.com/ips-v4/); the same list as deploy/main.bicep.')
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

// The same layouts as production (deploy/modules), under the preview prefix, in this resource group.
module network '../modules/network.bicep' = {
  name: 'network'
  params: {
    location: location
    prefix: prefix
  }
}

module observability '../modules/observability.bicep' = {
  name: 'observability'
  params: {
    location: location
    prefix: prefix
  }
}

module data '../modules/data.bicep' = {
  name: 'data'
  params: {
    location: location
    prefix: prefix
    vnetId: network.outputs.vnetId
    postgresSubnetId: network.outputs.postgresSubnetId
    pgAdminLogin: pgAdminLogin
    pgAdminPassword: pgAdminPassword
    // Zone 1, as production: the sponsored subscription refused B1ms with no zone (decision 2026-11-27).
    pgZone: '1'
    // Every preview has its own hostname, and Blob Storage CORS takes exact origins or "*". Synthetic data only.
    appOrigins: [
      '*'
    ]
  }
}

// One identity per role, shared by every preview: the migrate job makes a Postgres user for each, once per server.
resource webId 'Microsoft.ManagedIdentity/userAssignedIdentities@2023-01-31' = {
  name: '${prefix}-web-id'
  location: location
}

resource coreId 'Microsoft.ManagedIdentity/userAssignedIdentities@2023-01-31' = {
  name: '${prefix}-core-id'
  location: location
}

resource realtimeId 'Microsoft.ManagedIdentity/userAssignedIdentities@2023-01-31' = {
  name: '${prefix}-realtime-id'
  location: location
}

resource jobsId 'Microsoft.ManagedIdentity/userAssignedIdentities@2023-01-31' = {
  name: '${prefix}-jobs-id'
  location: location
}

// The environment's own identity reads the origin certificate from Key Vault.
resource envId 'Microsoft.ManagedIdentity/userAssignedIdentities@2023-01-31' = {
  name: '${prefix}-env-id'
  location: location
}

module pgEntraAdmin '../modules/pg-entra-admin.bicep' = {
  name: 'pg-entra-admin'
  params: {
    serverName: '${prefix}-pg'
    principalId: jobsId.properties.principalId
    principalName: jobsId.name
  }
  dependsOn: [
    data
  ]
}

resource logs 'Microsoft.OperationalInsights/workspaces@2023-09-01' existing = {
  name: '${prefix}-logs'
  dependsOn: [
    observability
  ]
}

// The same names deploy/modules/data.bicep gives them, so the role assignments below can be named at the start.
resource kv 'Microsoft.KeyVault/vaults@2023-07-01' existing = {
  name: take('${prefix}-kv-${uniqueString(resourceGroup().id)}', 24)
  dependsOn: [
    data
  ]
}

resource storage 'Microsoft.Storage/storageAccounts@2023-05-01' existing = {
  name: toLower(take('${replace(prefix, '-', '')}st${uniqueString(resourceGroup().id)}', 24))
  dependsOn: [
    data
  ]
}

// Consumption only: nothing is billed while every app is at zero replicas.
resource env 'Microsoft.App/managedEnvironments@2025-01-01' = {
  name: '${prefix}-env'
  location: location
  identity: {
    type: 'UserAssigned'
    userAssignedIdentities: {
      '${envId.id}': {}
    }
  }
  properties: {
    appLogsConfiguration: {
      destination: 'log-analytics'
      logAnalyticsConfiguration: {
        customerId: logs.properties.customerId
        sharedKey: logs.listKeys().primarySharedKey
      }
    }
    vnetConfiguration: {
      infrastructureSubnetId: network.outputs.acaSubnetId
      internal: false
    }
  }
}

resource originCert 'Microsoft.App/managedEnvironments/certificates@2025-01-01' = if (deployCertificate) {
  parent: env
  name: 'origin-wildcard'
  location: location
  properties: {
    certificateKeyVaultProperties: {
      identity: envId.id
      keyVaultUrl: '${kv.properties.vaultUri}secrets/origin-certificate'
    }
  }
  dependsOn: [
    kvEnv
  ]
}

var cfRestrictions = [for (range, i) in cloudflareIpRanges: {
  name: 'cloudflare-${i}'
  ipAddressRange: range
  action: 'Allow'
}]
var mailRestrictions = concat(cfRestrictions, [
  {
    // The environment's own subnet (deploy/modules/network.bicep), for identity's sends.
    name: 'environment'
    ipAddressRange: '10.20.0.0/23'
    action: 'Allow'
  }
])

// Mailpit catches identity's sign-up and sign-in codes for every preview. No real email leaves a preview.
// Messages live in memory: they are lost when the app scales to zero after a few idle minutes.
resource mail 'Microsoft.App/containerApps@2024-03-01' = {
  name: '${prefix}-mail'
  location: location
  properties: {
    environmentId: env.id
    configuration: {
      ingress: {
        external: true
        targetPort: 8025
        transport: 'auto'
        allowInsecure: true
        // Cloudflare for the web UI (behind Access), and the environment's own subnet for identity's sends.
        ipSecurityRestrictions: mailRestrictions
        customDomains: deployCertificate ? [
          {
            name: mailHostname
            bindingType: 'SniEnabled'
            certificateId: originCert.id
          }
        ] : []
      }
    }
    template: {
      containers: [
        {
          name: 'mailpit'
          image: 'docker.io/axllent/mailpit:v1.27'
          resources: {
            cpu: json('0.25')
            memory: '0.5Gi'
          }
        }
      ]
      scale: {
        minReplicas: 0
        maxReplicas: 1
      }
    }
  }
}

// Built-in role definition IDs (as deploy/modules/apps.bicep).
var keyVaultSecretsUser = '4633458b-17de-408a-b874-0445c86b69e6'
var storageBlobDataContributor = 'ba92f5b4-2d11-453d-a403-e96b0029c9fe'
var storageBlobDelegator = 'db58b8e5-c6ad-4a2a-8342-4190687cbf4a'

func roleName(scopeId string, principalResourceId string, role string) string => guid(scopeId, principalResourceId, role)

resource kvWeb 'Microsoft.Authorization/roleAssignments@2022-04-01' = {
  name: roleName(kv.id, webId.id, keyVaultSecretsUser)
  scope: kv
  properties: {
    roleDefinitionId: subscriptionResourceId('Microsoft.Authorization/roleDefinitions', keyVaultSecretsUser)
    principalId: webId.properties.principalId
    principalType: 'ServicePrincipal'
  }
}

resource kvCore 'Microsoft.Authorization/roleAssignments@2022-04-01' = {
  name: roleName(kv.id, coreId.id, keyVaultSecretsUser)
  scope: kv
  properties: {
    roleDefinitionId: subscriptionResourceId('Microsoft.Authorization/roleDefinitions', keyVaultSecretsUser)
    principalId: coreId.properties.principalId
    principalType: 'ServicePrincipal'
  }
}

resource kvRealtime 'Microsoft.Authorization/roleAssignments@2022-04-01' = {
  name: roleName(kv.id, realtimeId.id, keyVaultSecretsUser)
  scope: kv
  properties: {
    roleDefinitionId: subscriptionResourceId('Microsoft.Authorization/roleDefinitions', keyVaultSecretsUser)
    principalId: realtimeId.properties.principalId
    principalType: 'ServicePrincipal'
  }
}

resource kvJobs 'Microsoft.Authorization/roleAssignments@2022-04-01' = {
  name: roleName(kv.id, jobsId.id, keyVaultSecretsUser)
  scope: kv
  properties: {
    roleDefinitionId: subscriptionResourceId('Microsoft.Authorization/roleDefinitions', keyVaultSecretsUser)
    principalId: jobsId.properties.principalId
    principalType: 'ServicePrincipal'
  }
}

resource kvEnv 'Microsoft.Authorization/roleAssignments@2022-04-01' = {
  name: roleName(kv.id, envId.id, keyVaultSecretsUser)
  scope: kv
  properties: {
    roleDefinitionId: subscriptionResourceId('Microsoft.Authorization/roleDefinitions', keyVaultSecretsUser)
    principalId: envId.properties.principalId
    principalType: 'ServicePrincipal'
  }
}

resource storageCore 'Microsoft.Authorization/roleAssignments@2022-04-01' = {
  name: roleName(storage.id, coreId.id, storageBlobDataContributor)
  scope: storage
  properties: {
    roleDefinitionId: subscriptionResourceId('Microsoft.Authorization/roleDefinitions', storageBlobDataContributor)
    principalId: coreId.properties.principalId
    principalType: 'ServicePrincipal'
  }
}

resource storageJobs 'Microsoft.Authorization/roleAssignments@2022-04-01' = {
  name: roleName(storage.id, jobsId.id, storageBlobDataContributor)
  scope: storage
  properties: {
    roleDefinitionId: subscriptionResourceId('Microsoft.Authorization/roleDefinitions', storageBlobDataContributor)
    principalId: jobsId.properties.principalId
    principalType: 'ServicePrincipal'
  }
}

// Media (in the core) signs user-delegation links.
resource delegatorCore 'Microsoft.Authorization/roleAssignments@2022-04-01' = {
  name: roleName(storage.id, coreId.id, storageBlobDelegator)
  scope: storage
  properties: {
    roleDefinitionId: subscriptionResourceId('Microsoft.Authorization/roleDefinitions', storageBlobDelegator)
    principalId: coreId.properties.principalId
    principalType: 'ServicePrincipal'
  }
}

resource budget 'Microsoft.Consumption/budgets@2023-05-01' = {
  name: '${prefix}-rg-budget'
  properties: {
    category: 'Cost'
    amount: budgetAmount
    timeGrain: 'Monthly'
    timePeriod: {
      startDate: budgetStartDate
    }
    notifications: {
      half: {
        enabled: true
        operator: 'GreaterThan'
        threshold: 50
        thresholdType: 'Actual'
        contactEmails: budgetContactEmails
      }
      full: {
        enabled: true
        operator: 'GreaterThan'
        threshold: 100
        thresholdType: 'Actual'
        contactEmails: budgetContactEmails
      }
    }
  }
}

output environmentName string = env.name
output environmentDomain string = env.properties.defaultDomain
output keyVaultName string = kv.name
output storageAccountName string = storage.name
output blobEndpoint string = data.outputs.blobEndpoint
output postgresFqdn string = data.outputs.postgresFqdn
output postgresServerName string = '${prefix}-pg'
output mailFqdn string = mail.properties.configuration.ingress.fqdn
