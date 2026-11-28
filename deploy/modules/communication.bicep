// Email through Azure Communication Services (decisions.md 2026-11-28, W9: replaces Brevo). An Email Communication
// Service with the customer-managed domain skilient.com and its two senders, linked to a Communication Services
// resource that notify calls with the core-a identity (no key). Both are global resources; their data stays in the
// UAE. The domain's DNS records (verification TXT, SPF, two DKIM CNAMEs) live in skilient.com's DNS (Vercel today),
// and linking needs the domain verified: see docs/azure/setup-checklist.md, section 4.
param prefix string
param domainName string = 'skilient.com'
param dataLocation string = 'UAE'
@description('false creates the email service and domain only; link once the domain is verified (DNS).')
param linkDomain bool = true

resource emailService 'Microsoft.Communication/emailServices@2023-04-01' = {
  name: '${prefix}-email'
  location: 'global'
  properties: {
    dataLocation: dataLocation
  }
}

resource domain 'Microsoft.Communication/emailServices/domains@2023-04-01' = {
  parent: emailService
  name: domainName
  location: 'global'
  properties: {
    domainManagement: 'CustomerManaged'
    userEngagementTracking: 'Disabled'
  }
}

resource notifySender 'Microsoft.Communication/emailServices/domains/senderUsernames@2023-04-01' = {
  parent: domain
  name: 'notify'
  properties: {
    username: 'notify'
    displayName: 'Skilient'
  }
}

resource securitySender 'Microsoft.Communication/emailServices/domains/senderUsernames@2023-04-01' = {
  parent: domain
  name: 'security'
  properties: {
    username: 'security'
    displayName: 'Skilient'
  }
}

resource comms 'Microsoft.Communication/communicationServices@2023-04-01' = {
  name: '${prefix}-comms'
  location: 'global'
  properties: {
    dataLocation: dataLocation
    linkedDomains: linkDomain ? [domain.id] : []
  }
}

output communicationName string = comms.name
output emailEndpoint string = 'https://${comms.properties.hostName}'

// Email delivery reports for trust's bounce alert (decisions.md 2026-11-28, W10): Communication Services publishes
// Microsoft.Communication.EmailDeliveryReportReceived to an Event Grid system topic; a push subscription delivers
// each report to web's webhook route (W13 builds it: it answers Event Grid's validation handshake, checks the shared
// secret in the query, and calls trust's RecordEmailSignal with a hash of the report id). Event Grid's first 100,000
// operations a month are free, which covers the floor's email volume. Empty URL: no topic (before W13 ships the route).
@description('https://<web>/api/webhooks/email?key=<secret>; empty until web serves it (W13).')
@secure()
param deliveryWebhookUrl string = ''

resource deliveryTopic 'Microsoft.EventGrid/systemTopics@2022-06-15' = if (!empty(deliveryWebhookUrl)) {
  name: '${prefix}-comms-events'
  location: 'global'
  properties: {
    source: comms.id
    topicType: 'Microsoft.Communication.CommunicationServices'
  }
}

resource deliverySubscription 'Microsoft.EventGrid/systemTopics/eventSubscriptions@2022-06-15' = if (!empty(deliveryWebhookUrl)) {
  parent: deliveryTopic
  name: 'email-delivery-to-trust'
  properties: {
    destination: {
      endpointType: 'WebHook'
      properties: {
        endpointUrl: deliveryWebhookUrl
        maxEventsPerBatch: 50
        preferredBatchSizeInKilobytes: 64
      }
    }
    filter: {
      includedEventTypes: ['Microsoft.Communication.EmailDeliveryReportReceived']
    }
    eventDeliverySchema: 'EventGridSchema'
    retryPolicy: {
      maxDeliveryAttempts: 10
      eventTimeToLiveInMinutes: 1440
    }
  }
}
