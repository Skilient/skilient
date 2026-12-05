// The floor from docs/azure/prd.md ("Azure resources and deployment layout").
// web + core-a + core-b + realtime (Container Apps) and four jobs, on one private
// PostgreSQL server, with Key Vault, Blob Storage and Log Analytics.
// NOT YET COMPILED: run `az bicep build --file deploy/main.bicep` before any deploy.

targetScope = 'resourceGroup'

@description('Azure region. UAE North (decision 2026-11-26: Pakistani traffic enters Microsoft\'s network in the UAE; Central India measured about 200 ms round trip from Pakistan).')
param location string = 'uaenorth'

@description('Resource name prefix. Lowercase letters and digits only.')
@minLength(3)
@maxLength(12)
param prefix string = 'skilient'

@description('PostgreSQL admin login. Not a secret.')
param pgAdminLogin string = 'skilientadmin'

@secure()
@description('PostgreSQL admin password. Typed at deploy time from the password manager. Never stored in the repo or in GitHub.')
param pgAdminPassword string = ''

@secure()
param ghcrToken string = ''

param ghcrUsername string = ''

@description('Image for web. Pin to a commit tag.')
param webImage string = ''

@description('Image for the service containers (core-a, core-b, realtime). One image, the SERVICES variable picks what each container hosts.')
param serviceImage string = ''

@description('Image for the jobs (render, harvest, batch, migrate). The JOB variable picks which one runs.')
param jobImage string = ''

@description('Cloudflare IPv4 ranges allowed to reach web and realtime (https://www.cloudflare.com/ips-v4/).')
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

@description('Budget alert recipients.')
param budgetContactEmails array

@description('First day of the budget period, UTC.')
param budgetStartDate string = '2026-12-01T00:00:00Z'

@description('Batch job schedule, cron in UTC. 20:00 UTC is 01:00 in Pakistan.')
param batchCron string = '0 20 * * *'

@description('false deploys everything except the containers and jobs (network, monitoring, database, Key Vault, storage, budget), for when the images do not exist yet. The image and GHCR parameters are then ignored.')
param deployApps bool = true

@description('Availability zone of the PostgreSQL server. The server was created in zone 1 on 2026-11-27 (Azure refused B1ms with no zone chosen) and a server\'s zone cannot change, so keep 1.')
@allowed([
  ''
  '1'
  '2'
  '3'
])
param pgZone string = '1'

@description('false skips the PostgreSQL server (and its database). Use while the subscription is blocked from the size; a later deploy with true adds it. The containers need it, so deployApps=true requires it.')
param deployDatabase bool = true

@description('GitHub App ID (a number; not secret). Empty leaves GitHub off: work refuses Connect GitHub and the harvest job does nothing.')
param githubAppId string = ''

@description('GitHub App client ID (Iv1... or Iv23...; not secret). Set together with githubAppId.')
param githubClientId string = ''

@description('GitHub App slug (its URL name), for web\'s install link (W13). Empty leaves it unset.')
param githubAppSlug string = ''

@description('Google OAuth public client ID for web\'s PKCE sign-in (W13). Empty leaves Google sign-in off.')
param googleClientId string = ''

@description('Active identity signing key ID(s), comma-separated newest first (e.g. id-20261204-ea841e78). Required when deployApps=true.')
param identitySigningKids string = ''

@description('Event Grid webhook URL for ACS email delivery reports (https://<web>/api/webhooks/email?key=<secret>). Empty until web serves it.')
@secure()
param deliveryWebhookUrl string = ''

@description('Shared secret web checks on /api/webhooks/email?key=<secret>. Must match deliveryWebhookUrl query key.')
@secure()
param emailWebhookSecret string = ''

module network 'modules/network.bicep' = {
  name: 'network'
  params: {
    location: location
    prefix: prefix
  }
}

module observability 'modules/observability.bicep' = {
  name: 'observability'
  params: {
    location: location
    prefix: prefix
  }
}

module data 'modules/data.bicep' = {
  name: 'data'
  params: {
    location: location
    prefix: prefix
    vnetId: network.outputs.vnetId
    postgresSubnetId: network.outputs.postgresSubnetId
    pgAdminLogin: pgAdminLogin
    pgAdminPassword: pgAdminPassword
    pgZone: pgZone
    deployDatabase: deployDatabase
  }
}

@description('Link skilient.com to the Communication Services resource. Verified and linked on 2026-12-04 (Domain, SPF, DKIM, DKIM2 all Verified).')
param linkEmailDomain bool = true

module communication 'modules/communication.bicep' = {
  name: 'communication'
  params: {
    prefix: prefix
    linkDomain: linkEmailDomain
    deliveryWebhookUrl: deliveryWebhookUrl
  }
}

module apps 'modules/apps.bicep' = if (deployApps && deployDatabase) {
  name: 'apps'
  params: {
    location: location
    prefix: prefix
    acaSubnetId: network.outputs.acaSubnetId
    workspaceName: observability.outputs.workspaceName
    keyVaultName: data.outputs.keyVaultName
    storageAccountName: data.outputs.storageAccountName
    mediaBlobUrl: data.outputs.blobEndpoint
    communicationName: communication.outputs.communicationName
    emailEndpoint: communication.outputs.emailEndpoint
    postgresFqdn: data.outputs.postgresFqdn
    webImage: webImage
    serviceImage: serviceImage
    jobImage: jobImage
    cloudflareIpRanges: cloudflareIpRanges
    batchCron: batchCron
    githubAppId: githubAppId
    githubClientId: githubClientId
    githubAppSlug: githubAppSlug
    googleClientId: googleClientId
    identitySigningKids: identitySigningKids
    pgAdminLogin: pgAdminLogin
    emailWebhookSecret: emailWebhookSecret
    ghcrToken: ghcrToken
    ghcrUsername: ghcrUsername
  }
}

resource budget 'Microsoft.Consumption/budgets@2023-05-01' = {
  name: '${prefix}-rg-budget'
  properties: {
    category: 'Cost'
    // $55 total; the first alert fires at about 73% of it, which is $40.
    amount: 55
    timeGrain: 'Monthly'
    timePeriod: {
      startDate: budgetStartDate
    }
    notifications: {
      alert40: {
        enabled: true
        operator: 'GreaterThan'
        threshold: 73
        thresholdType: 'Actual'
        contactEmails: budgetContactEmails
      }
      alert55: {
        enabled: true
        operator: 'GreaterThan'
        threshold: 100
        thresholdType: 'Actual'
        contactEmails: budgetContactEmails
      }
    }
  }
}

output webFqdn string = deployApps && deployDatabase ? apps!.outputs.webFqdn : ''
output realtimeFqdn string = deployApps && deployDatabase ? apps!.outputs.realtimeFqdn : ''
output postgresFqdn string = data.outputs.postgresFqdn
output keyVaultName string = data.outputs.keyVaultName
