// Makes one managed identity the PostgreSQL server's Microsoft Entra admin (W14).
// A module because the administrator's resource name is the identity's object id, which is only known
// once the identity exists; a module parameter may take that runtime value.

param serverName string
param principalId string
param principalName string

resource pg 'Microsoft.DBforPostgreSQL/flexibleServers@2024-08-01' existing = {
  name: serverName
}

resource admin 'Microsoft.DBforPostgreSQL/flexibleServers/administrators@2024-08-01' = {
  parent: pg
  name: principalId
  properties: {
    principalType: 'ServicePrincipal'
    principalName: principalName
    tenantId: subscription().tenantId
  }
}
