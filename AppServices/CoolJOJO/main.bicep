param resourceName string
param location string = resourceGroup().location
param tags object = resourceGroup().tags
param appServiceSkuName string = 'P0V1'
param appServicePlanSkuCapacity int = 1
param appName string
param nodeVersion string = '18.17.1'
param userAssignedManagedIdentityName string

resource newAppServicePlan 'Microsoft.Web/serverfarms@2024-11-01' = {
  name: appName
  location: location
  sku: {
    name: appServiceSkuName
    capacity: appServicePlanSkuCapacity
  }
}

resource uaMI 'Microsoft.ManagedIdentity/userAssignedIdentities@2023-01-31' existing = {
  name: userAssignedManagedIdentityName
  scope: resourceGroup()
}

resource appService 'Microsoft.Web/sites@2022-09-01' = {
  name: resourceName
  kind: 'app'
  location: location
  tags: tags
  identity: {
    type: 'SystemAssigned, UserAssigned'
     userAssignedIdentities: {
      '${uaMI.id}': {}
    }
  }
  properties: {
    serverFarmId: newAppServicePlan.id
    vnetRouteAllEnabled: true
    httpsOnly: true

    siteConfig: {
      keyVaultReferenceIdentity: 'SystemAssigned'
      publicNetworkAccess: 'Enabled'
      alwaysOn: true
      minTlsVersion: '1.2'
      use32BitWorkerProcess: true
      ftpsState: 'Disabled'
      webSocketsEnabled: true
      http20Enabled: true
      vnetRouteAllEnabled: true
      netFrameworkVersion: 'v10.0'
      windowsFxVersion: 'dotnet:10'
      cors: {
        allowedOrigins: [ '*' ]
      }
      appSettings: [
        {
          name: 'WEBSITE_NODE_DEFAULT_VERSION'
          value: nodeVersion
        }
        {
          name: 'AZURE_CLIENT_ID'
          value: uaMI.properties.clientId
        }
      ]

      managedPipelineMode: 'Integrated'
    }
  }
}


resource aspNetCore10Support 'Microsoft.Web/sites/siteextensions@2022-09-01' = {
  parent: appService
  name: 'AspNetCoreRuntime.10.0.x86'
}
