// ============================================================================
// App Service Plan (Linux)
// Compute resources for hosting the containerized web application
// ============================================================================

@description('Name of the App Service Plan')
param name string

@description('Location for the resource')
param location string

@description('Tags for the resource')
param tags object = {}

@description('SKU for the App Service Plan')
@allowed(['B1', 'B2', 'B3', 'S1', 'S2', 'S3', 'P1v2', 'P2v2', 'P3v2', 'P1v3', 'P2v3', 'P3v3'])
param sku string = 'B1'

// ============================================================================
// Resources
// ============================================================================

resource appServicePlan 'Microsoft.Web/serverfarms@2024-04-01' = {
  name: name
  location: location
  tags: tags
  kind: 'linux'
  sku: {
    name: sku
  }
  properties: {
    reserved: true  // Required for Linux
    zoneRedundant: false  // Not available for Basic tier
  }
}

// ============================================================================
// Outputs
// ============================================================================

@description('The resource ID of the App Service Plan')
output resourceId string = appServicePlan.id

@description('The name of the App Service Plan')
output name string = appServicePlan.name
