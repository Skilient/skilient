// Container Apps environment, the four always-on containers, four jobs, one managed
// identity per container, and the role assignments each one needs.
// Only web and realtime have external ingress. core-a and core-b stay internal.
// The service containers and the jobs use the same images as the services they host.

param location string
param prefix string
param acaSubnetId string
param workspaceName string
param keyVaultName string
param storageAccountName string
@description('Media\'s storage address (https://<account>.blob.core.windows.net), core-a\'s MEDIA_BLOB_URL.')
param mediaBlobUrl string
@description('The Communication Services resource notify sends email through (core-a gets a role on it).')
param communicationName string
@description('https://<name>.<geo>.communication.azure.com, core-a\'s NOTIFY_EMAIL_ENDPOINT.')
param emailEndpoint string
param postgresFqdn string
param webImage string
param serviceImage string
param jobImage string
param cloudflareIpRanges array
param batchCron string

// GitHub App identifiers (not secrets; the private key and client secret are Key Vault secrets the services read).
// Empty values are left out of the containers' environment, which keeps GitHub off.
param githubAppId string = ''
param githubClientId string = ''
param githubAppSlug string = ''

// Google sign-in's public client id for web's PKCE redirect (W13); the secret is identity's. Empty: Google off.
param googleClientId string = ''

// The server's password admin login; the migrate and batch jobs sign in as it with Key Vault's postgres-admin-password.
param pgAdminLogin string = 'skilientadmin'

// Active identity signing key ID(s), comma-separated newest first (plain env var for core-a).
param identitySigningKids string = ''

// Shared secret web checks on /api/webhooks/email?key=<secret> (W14).
@secure()
param emailWebhookSecret string = ''

// work's GitHub variables, for the container that hosts work (core-b) and the harvest job.
var workGithubEnv = empty(githubAppId) || empty(githubClientId) ? [] : [
  {
    name: 'WORK_GITHUB_APP_ID'
    value: githubAppId
  }
  {
    name: 'WORK_GITHUB_CLIENT_ID'
    value: githubClientId
  }
]
// identity's public keys (core-a's HTTP/1.1 port, internal): every service and web verify access tokens with them.
var userTokenJwksUrl = 'http://${prefix}-core-a:8081/.well-known/jwks.json'
var userTokenEnv = [
  {
    name: 'USER_TOKEN_JWKS_URL'
    value: userTokenJwksUrl
  }
]
var identityKidsEnv = empty(identitySigningKids) ? [] : [
  {
    name: 'IDENTITY_SIGNING_KIDS'
    value: identitySigningKids
  }
]
var webEmailWebhookSecretDef = empty(emailWebhookSecret) ? [] : [
  {
    name: 'email-webhook-secret'
    value: emailWebhookSecret
  }
]
var webEmailWebhookEnv = empty(emailWebhookSecret) ? [] : [
  {
    name: 'EMAIL_WEBHOOK_SECRET'
    secretRef: 'email-webhook-secret'
  }
]
var webGoogleEnv = empty(googleClientId) ? [] : [
  {
    name: 'GOOGLE_CLIENT_ID'
    value: googleClientId
  }
]
var webGithubEnv = empty(githubAppSlug) || empty(githubClientId) ? [] : [
  {
    name: 'GITHUB_APP_SLUG'
    value: githubAppSlug
  }
  {
    name: 'GITHUB_APP_CLIENT_ID'
    value: githubClientId
  }
  {
    name: 'GITHUB_WEBHOOK_SECRET'
    secretRef: 'github-webhook-secret'
  }
]
// The App's webhook secret: web checks each delivery's signature with it (/api/github/webhook answers 503 without it).
var webGithubSecretDef = empty(githubAppSlug) || empty(githubClientId) ? [] : [
  {
    name: 'github-webhook-secret'
    keyVaultUrl: '${kv.properties.vaultUri}secrets/github-webhook-secret'
    identity: webId.id
  }
]

// GHCR pull credentials. The token is a deviation from the Key Vault-only rule; see docs/decisions.md.
@secure()
param ghcrToken string
param ghcrUsername string

// Built-in role definition IDs.
var keyVaultSecretsUser = '4633458b-17de-408a-b874-0445c86b69e6'
var storageBlobDataContributor = 'ba92f5b4-2d11-453d-a403-e96b0029c9fe'
var storageBlobDelegator = 'db58b8e5-c6ad-4a2a-8342-4190687cbf4a'
var commsEmailOwner = '09976791-48a7-449e-bb21-39d1a415f350'

var cfRestrictions = [for (range, i) in cloudflareIpRanges: {
  name: 'cloudflare-${i}'
  ipAddressRange: range
  action: 'Allow'
}]

resource logs 'Microsoft.OperationalInsights/workspaces@2023-09-01' existing = {
  name: workspaceName
}

resource kv 'Microsoft.KeyVault/vaults@2023-07-01' existing = {
  name: keyVaultName
}

resource storage 'Microsoft.Storage/storageAccounts@2023-05-01' existing = {
  name: storageAccountName
}

resource webId 'Microsoft.ManagedIdentity/userAssignedIdentities@2023-01-31' = {
  name: '${prefix}-web-id'
  location: location
}

resource coreAId 'Microsoft.ManagedIdentity/userAssignedIdentities@2023-01-31' = {
  name: '${prefix}-core-a-id'
  location: location
}

resource coreBId 'Microsoft.ManagedIdentity/userAssignedIdentities@2023-01-31' = {
  name: '${prefix}-core-b-id'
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

// The jobs identity is the server's Entra admin (W14): only an Entra admin can create the Postgres users the
// containers' managed identities sign in as. The migrate job creates them by object id from DB_GRANTS.
module pgEntraAdmin 'pg-entra-admin.bicep' = {
  name: 'pg-entra-admin'
  params: {
    serverName: '${prefix}-pg'
    principalId: jobsId.properties.principalId
    principalName: jobsId.name
  }
}

// What each container hosts: its SERVICES variable and the svc_<name> roles its identity may SET ROLE to.
var coreAServices = 'identity,people,content,notify,trust,media'
var coreBServices = 'messaging,community,work,ranking,credentials,market,billing'
var dbGrants = string([
  {
    principal: coreAId.name
    oid: coreAId.properties.principalId
    services: split(coreAServices, ',')
  }
  {
    principal: coreBId.name
    oid: coreBId.properties.principalId
    services: split(coreBServices, ',')
  }
  {
    principal: realtimeId.name
    oid: realtimeId.properties.principalId
    services: [
      'realtime'
    ]
  }
])
var jobsClientEnv = [
  {
    name: 'AZURE_CLIENT_ID'
    value: jobsId.properties.clientId
  }
]
// The migrate and batch jobs run DDL and the platform purge as the password admin.
var adminDbEnv = [
  {
    name: 'DB_ADMIN_USER'
    value: pgAdminLogin
  }
  {
    name: 'DB_ADMIN_PASSWORD'
    secretRef: 'postgres-admin-password'
  }
]
var adminDbSecret = {
  name: 'postgres-admin-password'
  keyVaultUrl: '${kv.properties.vaultUri}secrets/postgres-admin-password'
  identity: jobsId.id
}

resource env 'Microsoft.App/managedEnvironments@2024-03-01' = {
  name: '${prefix}-env'
  location: location
  properties: {
    appLogsConfiguration: {
      destination: 'log-analytics'
      logAnalyticsConfiguration: {
        customerId: logs.properties.customerId
        sharedKey: logs.listKeys().primarySharedKey
      }
    }
    vnetConfiguration: {
      infrastructureSubnetId: acaSubnetId
      internal: false
    }
  }
}

resource web 'Microsoft.App/containerApps@2024-03-01' = {
  name: '${prefix}-web'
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
      secrets: concat([
        {
          name: 'ghcr-pat'
          value: ghcrToken
        }
        {
          // W13: web signs its calls to the services as caller "web" (prd.md "Typed calls").
          name: 'service-token-key'
          keyVaultUrl: '${kv.properties.vaultUri}secrets/service-token-key'
          identity: webId.id
        }
        {
          // W13: web stamps CV and Record PDF exports with the MAC credentials checks.
          name: 'credentials-export-secret'
          keyVaultUrl: '${kv.properties.vaultUri}secrets/credentials-export-secret'
          identity: webId.id
        }
      ], webEmailWebhookSecretDef, webGithubSecretDef)
      registries: [
        {
          server: 'ghcr.io'
          username: ghcrUsername
          passwordSecretRef: 'ghcr-pat'
        }
      ]
      activeRevisionsMode: 'Multiple'
      ingress: {
        external: true
        targetPort: 3000
        transport: 'auto'
        allowInsecure: false
        ipSecurityRestrictions: cfRestrictions
        customDomains: [
          {
            name: 'skilient.com'
            bindingType: 'SniEnabled'
            certificateId: resourceId('Microsoft.App/managedEnvironments/managedCertificates', env.name, 'mc-skilient-env-skilient-com-1933')
          }
          {
            name: 'www.skilient.com'
            bindingType: 'SniEnabled'
            certificateId: resourceId('Microsoft.App/managedEnvironments/managedCertificates', env.name, 'mc-skilient-env-www-skilient-com-9357')
          }
        ]
      }
    }
    template: {
      containers: [
        {
          name: 'web'
          image: webImage
          resources: {
            cpu: json('0.5')
            memory: '1Gi'
          }
          env: concat([
            {
              name: 'CORE_A_URL'
              value: 'https://${coreA.properties.configuration.ingress.fqdn}'
            }
            {
              name: 'CORE_B_URL'
              value: 'https://${coreB.properties.configuration.ingress.fqdn}'
            }
            {
              name: 'REALTIME_URL'
              value: 'https://realtime.skilient.com'
            }
            {
              name: 'SERVICE_TOKEN_KEY'
              secretRef: 'service-token-key'
            }
            {
              name: 'CV_EXPORT_SECRET'
              secretRef: 'credentials-export-secret'
            }
          ], userTokenEnv, webGoogleEnv, webGithubEnv, webEmailWebhookEnv)
        }
      ]
      scale: {
        minReplicas: 1
        maxReplicas: 3
        rules: [
          {
            name: 'concurrent-requests'
            http: {
              metadata: {
                concurrentRequests: '20'
              }
            }
          }
        ]
      }
    }
  }
}

resource coreA 'Microsoft.App/containerApps@2024-03-01' = {
  name: '${prefix}-core-a'
  location: location
  identity: {
    type: 'UserAssigned'
    userAssignedIdentities: {
      '${coreAId.id}': {}
    }
  }
  properties: {
    environmentId: env.id
    configuration: {
      secrets: [
        {
          name: 'ghcr-pat'
          value: ghcrToken
        }
      ]
      registries: [
        {
          server: 'ghcr.io'
          username: ghcrUsername
          passwordSecretRef: 'ghcr-pat'
        }
      ]
      activeRevisionsMode: 'Multiple'
      ingress: {
        external: false
        targetPort: 8080
        transport: 'http2'
        // identity's public keys on the HTTP/1.1 port (USER_TOKEN_JWKS_URL), inside the environment only.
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
          name: 'core-a'
          image: serviceImage
          resources: {
            cpu: json('0.25')
            memory: '0.5Gi'
          }
          env: concat([
            {
              name: 'SERVICES'
              value: coreAServices
            }
            {
              name: 'CORE_B_URL'
              value: 'https://skilient-core-b.internal.${env.properties.defaultDomain}'
            }
            {
              // Which user-assigned identity Azure's token endpoint signs in as (Key Vault, Blob Storage, email).
              name: 'AZURE_CLIENT_ID'
              value: coreAId.properties.clientId
            }
            {
              name: 'MEDIA_BLOB_URL'
              value: mediaBlobUrl
            }
            {
              name: 'NOTIFY_EMAIL_ENDPOINT'
              value: emailEndpoint
            }
            {
              name: 'APP_URL'
              value: 'https://skilient.com'
            }
            {
              name: 'IDENTITY_APP_URL'
              value: 'https://skilient.com'
            }
            {
              name: 'DB_HOST'
              value: postgresFqdn
            }
            {
              name: 'DB_NAME'
              value: 'skilient'
            }
            {
              name: 'KEY_VAULT_URL'
              value: kv.properties.vaultUri
            }
            {
              name: 'STORAGE_ACCOUNT'
              value: storage.name
            }
            {
              // The Entra role this identity signs in as; each service then SET ROLEs to svc_<name>.
              name: 'DB_ENTRA_USER'
              value: coreAId.name
            }
          ], userTokenEnv, identityKidsEnv, webGoogleEnv)
        }
      ]
      scale: {
        minReplicas: 1
        maxReplicas: 3
        rules: [
          {
            name: 'concurrent-requests'
            http: {
              metadata: {
                concurrentRequests: '50'
              }
            }
          }
        ]
      }
    }
  }
}

resource coreB 'Microsoft.App/containerApps@2024-03-01' = {
  name: '${prefix}-core-b'
  location: location
  identity: {
    type: 'UserAssigned'
    userAssignedIdentities: {
      '${coreBId.id}': {}
    }
  }
  properties: {
    environmentId: env.id
    configuration: {
      secrets: [
        {
          name: 'ghcr-pat'
          value: ghcrToken
        }
      ]
      registries: [
        {
          server: 'ghcr.io'
          username: ghcrUsername
          passwordSecretRef: 'ghcr-pat'
        }
      ]
      activeRevisionsMode: 'Multiple'
      ingress: {
        external: false
        targetPort: 8080
        transport: 'http2'
      }
    }
    template: {
      containers: [
        {
          name: 'core-b'
          image: serviceImage
          resources: {
            cpu: json('0.25')
            memory: '0.5Gi'
          }
          env: concat([
            {
              name: 'SERVICES'
              value: coreBServices
            }
            {
              name: 'CORE_A_URL'
              value: 'https://skilient-core-a.internal.${env.properties.defaultDomain}'
            }
            {
              // Billing's simulated checkout page and the gateways' return links.
              name: 'APP_URL'
              value: 'https://skilient.com'
            }
            {
              name: 'DB_HOST'
              value: postgresFqdn
            }
            {
              name: 'DB_NAME'
              value: 'skilient'
            }
            {
              name: 'KEY_VAULT_URL'
              value: kv.properties.vaultUri
            }
            {
              name: 'STORAGE_ACCOUNT'
              value: storage.name
            }
            {
              name: 'DB_ENTRA_USER'
              value: coreBId.name
            }
            {
              name: 'AZURE_CLIENT_ID'
              value: coreBId.properties.clientId
            }
          ], workGithubEnv, userTokenEnv)
        }
      ]
      scale: {
        minReplicas: 1
        maxReplicas: 3
        rules: [
          {
            name: 'concurrent-requests'
            http: {
              metadata: {
                concurrentRequests: '50'
              }
            }
          }
        ]
      }
    }
  }
}

resource realtime 'Microsoft.App/containerApps@2024-03-01' = {
  name: '${prefix}-realtime'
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
        {
          name: 'ghcr-pat'
          value: ghcrToken
        }
      ]
      registries: [
        {
          server: 'ghcr.io'
          username: ghcrUsername
          passwordSecretRef: 'ghcr-pat'
        }
      ]
      activeRevisionsMode: 'Multiple'
      ingress: {
        external: true
        // HTTP/1.1 port serves /readyz and WebSocket upgrades (GET /realtime); 8080 is h2c-only.
        targetPort: 8081
        transport: 'auto'
        allowInsecure: false
        ipSecurityRestrictions: cfRestrictions
        customDomains: [
          {
            name: 'realtime.skilient.com'
            bindingType: 'SniEnabled'
            certificateId: resourceId('Microsoft.App/managedEnvironments/managedCertificates', env.name, 'mc-skilient-env-realtime-skilien-6967')
          }
        ]
      }
    }
    template: {
      containers: [
        {
          name: 'realtime'
          image: serviceImage
          resources: {
            cpu: json('0.25')
            memory: '0.5Gi'
          }
          env: concat([
            {
              name: 'SERVICES'
              value: 'realtime'
            }
            {
              name: 'CORE_A_URL'
              value: 'https://${coreA.properties.configuration.ingress.fqdn}'
            }
            {
              name: 'CORE_B_URL'
              value: 'https://${coreB.properties.configuration.ingress.fqdn}'
            }
            {
              name: 'DB_HOST'
              value: postgresFqdn
            }
            {
              name: 'DB_NAME'
              value: 'skilient'
            }
            {
              name: 'KEY_VAULT_URL'
              value: kv.properties.vaultUri
            }
            {
              name: 'DB_ENTRA_USER'
              value: realtimeId.name
            }
            {
              name: 'AZURE_CLIENT_ID'
              value: realtimeId.properties.clientId
            }
          ], userTokenEnv)
        }
      ]
      scale: {
        minReplicas: 1
        maxReplicas: 3
        rules: [
          {
            name: 'concurrent-requests'
            http: {
              metadata: {
                concurrentRequests: '50'
              }
            }
          }
        ]
      }
    }
  }
}

resource renderJob 'Microsoft.App/jobs@2024-03-01' = {
  name: '${prefix}-render'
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
      secrets: [
        {
          name: 'ghcr-pat'
          value: ghcrToken
        }
      ]
      registries: [
        {
          server: 'ghcr.io'
          username: ghcrUsername
          passwordSecretRef: 'ghcr-pat'
        }
      ]
      triggerType: 'Manual'
      replicaTimeout: 1800
      replicaRetryLimit: 0
    }
    template: {
      containers: [
        {
          name: 'render'
          image: jobImage
          resources: {
            cpu: json('0.5')
            memory: '1Gi'
          }
          env: concat([
            {
              name: 'JOB'
              value: 'render'
            }
            {
              name: 'DB_HOST'
              value: postgresFqdn
            }
            {
              name: 'DB_NAME'
              value: 'skilient'
            }
            {
              name: 'KEY_VAULT_URL'
              value: kv.properties.vaultUri
            }
            {
              name: 'STORAGE_ACCOUNT'
              value: storage.name
            }
          ], jobsClientEnv)
        }
      ]
    }
  }
}

resource harvestJob 'Microsoft.App/jobs@2024-03-01' = {
  name: '${prefix}-harvest'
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
      secrets: [
        {
          name: 'ghcr-pat'
          value: ghcrToken
        }
      ]
      registries: [
        {
          server: 'ghcr.io'
          username: ghcrUsername
          passwordSecretRef: 'ghcr-pat'
        }
      ]
      triggerType: 'Manual'
      replicaTimeout: 1800
      replicaRetryLimit: 0
    }
    template: {
      containers: [
        {
          name: 'harvest'
          image: jobImage
          resources: {
            cpu: json('0.25')
            memory: '0.5Gi'
          }
          env: concat([
            {
              name: 'JOB'
              value: 'harvest'
            }
            {
              name: 'DB_HOST'
              value: postgresFqdn
            }
            {
              name: 'DB_NAME'
              value: 'skilient'
            }
            {
              name: 'KEY_VAULT_URL'
              value: kv.properties.vaultUri
            }
          ], workGithubEnv, jobsClientEnv)
        }
      ]
    }
  }
}

resource batchJob 'Microsoft.App/jobs@2024-03-01' = {
  name: '${prefix}-batch'
  location: location
  dependsOn: [
    kvJobs
  ]
  identity: {
    type: 'UserAssigned'
    userAssignedIdentities: {
      '${jobsId.id}': {}
    }
  }
  properties: {
    environmentId: env.id
    configuration: {
      secrets: [
        {
          name: 'ghcr-pat'
          value: ghcrToken
        }
        adminDbSecret
      ]
      registries: [
        {
          server: 'ghcr.io'
          username: ghcrUsername
          passwordSecretRef: 'ghcr-pat'
        }
      ]
      triggerType: 'Schedule'
      replicaTimeout: 1800
      replicaRetryLimit: 0
      scheduleTriggerConfig: {
        cronExpression: batchCron
        parallelism: 1
        replicaCompletionCount: 1
      }
    }
    template: {
      containers: [
        {
          name: 'batch'
          image: jobImage
          resources: {
            cpu: json('0.25')
            memory: '0.5Gi'
          }
          env: concat([
            {
              name: 'JOB'
              value: 'batch'
            }
            {
              name: 'DB_HOST'
              value: postgresFqdn
            }
            {
              name: 'DB_NAME'
              value: 'skilient'
            }
            {
              name: 'KEY_VAULT_URL'
              value: kv.properties.vaultUri
            }
          ], jobsClientEnv, adminDbEnv)
        }
      ]
    }
  }
}

resource migrateJob 'Microsoft.App/jobs@2024-03-01' = {
  name: '${prefix}-migrate'
  location: location
  dependsOn: [
    kvJobs
    pgEntraAdmin
  ]
  identity: {
    type: 'UserAssigned'
    userAssignedIdentities: {
      '${jobsId.id}': {}
    }
  }
  properties: {
    environmentId: env.id
    configuration: {
      secrets: [
        {
          name: 'ghcr-pat'
          value: ghcrToken
        }
        adminDbSecret
      ]
      registries: [
        {
          server: 'ghcr.io'
          username: ghcrUsername
          passwordSecretRef: 'ghcr-pat'
        }
      ]
      triggerType: 'Manual'
      replicaTimeout: 1800
      replicaRetryLimit: 0
    }
    template: {
      containers: [
        {
          name: 'migrate'
          image: jobImage
          resources: {
            cpu: json('0.25')
            memory: '0.5Gi'
          }
          env: concat([
            {
              name: 'JOB'
              value: 'migrate'
            }
            {
              name: 'DB_HOST'
              value: postgresFqdn
            }
            {
              name: 'DB_NAME'
              value: 'skilient'
            }
          ], jobsClientEnv, adminDbEnv, [
            {
              name: 'DB_ENTRA_ADMIN'
              value: jobsId.name
            }
            {
              name: 'DB_GRANTS'
              value: dbGrants
            }
          ])
        }
      ]
    }
  }
}

// Key Vault: the four service identities read secrets; web reads only service-token-key and credentials-export-secret (W13).
resource kvWeb 'Microsoft.Authorization/roleAssignments@2022-04-01' = {
  name: guid(kv.id, webId.id, keyVaultSecretsUser)
  scope: kv
  properties: {
    roleDefinitionId: subscriptionResourceId('Microsoft.Authorization/roleDefinitions', keyVaultSecretsUser)
    principalId: webId.properties.principalId
    principalType: 'ServicePrincipal'
  }
}

resource kvCoreA 'Microsoft.Authorization/roleAssignments@2022-04-01' = {
  name: guid(kv.id, coreAId.id, keyVaultSecretsUser)
  scope: kv
  properties: {
    roleDefinitionId: subscriptionResourceId('Microsoft.Authorization/roleDefinitions', keyVaultSecretsUser)
    principalId: coreAId.properties.principalId
    principalType: 'ServicePrincipal'
  }
}

resource kvCoreB 'Microsoft.Authorization/roleAssignments@2022-04-01' = {
  name: guid(kv.id, coreBId.id, keyVaultSecretsUser)
  scope: kv
  properties: {
    roleDefinitionId: subscriptionResourceId('Microsoft.Authorization/roleDefinitions', keyVaultSecretsUser)
    principalId: coreBId.properties.principalId
    principalType: 'ServicePrincipal'
  }
}

resource kvRealtime 'Microsoft.Authorization/roleAssignments@2022-04-01' = {
  name: guid(kv.id, realtimeId.id, keyVaultSecretsUser)
  scope: kv
  properties: {
    roleDefinitionId: subscriptionResourceId('Microsoft.Authorization/roleDefinitions', keyVaultSecretsUser)
    principalId: realtimeId.properties.principalId
    principalType: 'ServicePrincipal'
  }
}

resource kvJobs 'Microsoft.Authorization/roleAssignments@2022-04-01' = {
  name: guid(kv.id, jobsId.id, keyVaultSecretsUser)
  scope: kv
  properties: {
    roleDefinitionId: subscriptionResourceId('Microsoft.Authorization/roleDefinitions', keyVaultSecretsUser)
    principalId: jobsId.properties.principalId
    principalType: 'ServicePrincipal'
  }
}

// Blob Storage: the containers that write files (core-a, core-b, the render and batch jobs).
resource storageCoreA 'Microsoft.Authorization/roleAssignments@2022-04-01' = {
  name: guid(storage.id, coreAId.id, storageBlobDataContributor)
  scope: storage
  properties: {
    roleDefinitionId: subscriptionResourceId('Microsoft.Authorization/roleDefinitions', storageBlobDataContributor)
    principalId: coreAId.properties.principalId
    principalType: 'ServicePrincipal'
  }
}

resource storageCoreB 'Microsoft.Authorization/roleAssignments@2022-04-01' = {
  name: guid(storage.id, coreBId.id, storageBlobDataContributor)
  scope: storage
  properties: {
    roleDefinitionId: subscriptionResourceId('Microsoft.Authorization/roleDefinitions', storageBlobDataContributor)
    principalId: coreBId.properties.principalId
    principalType: 'ServicePrincipal'
  }
}

resource storageJobs 'Microsoft.Authorization/roleAssignments@2022-04-01' = {
  name: guid(storage.id, jobsId.id, storageBlobDataContributor)
  scope: storage
  properties: {
    roleDefinitionId: subscriptionResourceId('Microsoft.Authorization/roleDefinitions', storageBlobDataContributor)
    principalId: jobsId.properties.principalId
    principalType: 'ServicePrincipal'
  }
}

// Media (core-a) signs user-delegation links to read and upload files: the delegation key needs this role.
resource delegatorCoreA 'Microsoft.Authorization/roleAssignments@2022-04-01' = {
  name: guid(storage.id, coreAId.id, storageBlobDelegator)
  scope: storage
  properties: {
    roleDefinitionId: subscriptionResourceId('Microsoft.Authorization/roleDefinitions', storageBlobDelegator)
    principalId: coreAId.properties.principalId
    principalType: 'ServicePrincipal'
  }
}

// Notify (core-a) sends email through Communication Services with its identity: Contributor on that one resource.
resource comms 'Microsoft.Communication/communicationServices@2023-04-01' existing = {
  name: communicationName
}

resource commsCoreA 'Microsoft.Authorization/roleAssignments@2022-04-01' = {
  name: guid(comms.id, coreAId.id, commsEmailOwner)
  scope: comms
  properties: {
    roleDefinitionId: subscriptionResourceId('Microsoft.Authorization/roleDefinitions', commsEmailOwner)
    principalId: coreAId.properties.principalId
    principalType: 'ServicePrincipal'
  }
}

output webFqdn string = web.properties.configuration.ingress.fqdn
output realtimeFqdn string = realtime.properties.configuration.ingress.fqdn
