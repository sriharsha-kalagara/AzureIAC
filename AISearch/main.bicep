metadata name = 'Azure AI Search Service'
metadata description = 'This module creates a new Search Service resource.'
metadata owner = 'HealthPlan CT Microservices team'

@sys.description('Service name must only contain lowercase letters, digits or dashes, cannot use dash as the first two or last one characters, cannot contain consecutive dashes, and is limited between 2 and 60 characters in length.')
@minLength(2)
@maxLength(60)
param name string

@allowed([
  'basic'
  'standard'
  'standard2'
])

@sys.description('The pricing tier of the search service you want to create (for example, basic or standard).')
param sku string = 'standard'

@sys.description('Replicas distribute search workloads across the service. You need at least two replicas to support high availability of query workloads (not applicable to the free tier).')
@minValue(1)
@maxValue(12)
param replicaCount int = 1

@sys.description('Partitions allow for scaling of document count as well as faster indexing by sharding your index over multiple search units.')
@allowed([
  1
  2
  3
  4
  6
  12
])
param partitionCount int = 1

@sys.description('Applicable only for SKUs set to standard3. You can set this property to enable a single, high density partition that allows up to 1000 indexes, which is much higher than the maximum indexes allowed for any other SKU.')
@allowed([
  'default'
  'highDensity'
])
param hostingMode string = 'default'

@sys.description('Location for all resources.')
param location string = resourceGroup().location

@sys.description('Array of strings to create in the ResourceGroup.')
param managedIdentityNames array

var managedIdentityResourceIds = [for identityName in managedIdentityNames: resourceId('Microsoft.ManagedIdentity/userAssignedIdentities', identityName)]
var formattedUserAssignedIdentities = reduce(map(managedIdentityResourceIds, (id) => { '${id}': {} }), {}, (cur, next) => union(cur, next)) // Converts the flat array to an object like { '${id1}': {}, '${id2}': {} }

resource search 'Microsoft.Search/searchServices@2025-05-01' = {
  name: name
  location: location
  sku: {
    name: sku
  }
  identity: {
    type: 'SystemAssigned,UserAssigned'
    userAssignedIdentities: !empty(formattedUserAssignedIdentities) ? formattedUserAssignedIdentities : null
  }
  properties: {
    replicaCount: replicaCount
    partitionCount: partitionCount
    hostingMode: hostingMode
    disableLocalAuth: true
    publicNetworkAccess: 'Disabled'
  }
}
