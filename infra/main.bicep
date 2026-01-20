// ============================================================================
// ZavaStorefront Infrastructure
// Deployed with Azure Developer CLI (AZD)
// ============================================================================

targetScope = 'subscription'

// ============================================================================
// Parameters
// ============================================================================

@minLength(1)
@maxLength(64)
@description('Name of the environment (e.g., dev, staging, prod)')
param environmentName string

@minLength(1)
@description('Primary location for all resources')
param location string

@description('Name of the resource group')
param resourceGroupName string = 'rg-${environmentName}'

// Optional parameters with defaults
@description('SKU for App Service Plan')
param appServicePlanSku string = 'B1'

@description('SKU for Container Registry')
param containerRegistrySku string = 'Basic'

// ============================================================================
// Variables
// ============================================================================

// Generate unique token for resource naming (max 32 chars total)
var resourceToken = uniqueString(subscription().id, location, environmentName)

// Resource naming following Azure conventions: az{prefix}{token}
var names = {
  appServicePlan: 'azasp${resourceToken}'
  webApp: 'azapp${resourceToken}'
  containerRegistry: 'azacr${resourceToken}'
  logAnalytics: 'azlog${resourceToken}'
  appInsights: 'azai${resourceToken}'
  managedIdentity: 'azid${resourceToken}'
}

// Common tags for all resources
var tags = {
  'azd-env-name': environmentName
  application: 'ZavaStorefront'
  environment: environmentName
}

// ============================================================================
// Resource Group
// ============================================================================

resource rg 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: resourceGroupName
  location: location
  tags: {
    'azd-env-name': environmentName  // Required tag for AZD
  }
}

// ============================================================================
// Module Deployments
// ============================================================================

// User-Assigned Managed Identity (required by AZD rules)
module managedIdentity 'modules/managedIdentity.bicep' = {
  name: 'managedIdentity'
  scope: rg
  params: {
    name: names.managedIdentity
    location: location
    tags: tags
  }
}

// Log Analytics Workspace (required for Application Insights)
module logAnalytics 'modules/logAnalytics.bicep' = {
  name: 'logAnalytics'
  scope: rg
  params: {
    name: names.logAnalytics
    location: location
    tags: tags
  }
}

// Application Insights for monitoring
module appInsights 'modules/appInsights.bicep' = {
  name: 'appInsights'
  scope: rg
  params: {
    name: names.appInsights
    location: location
    tags: tags
    workspaceResourceId: logAnalytics.outputs.resourceId
  }
}

// Azure Container Registry
module containerRegistry 'modules/containerRegistry.bicep' = {
  name: 'containerRegistry'
  scope: rg
  params: {
    name: names.containerRegistry
    location: location
    tags: tags
    sku: containerRegistrySku
  }
}

// App Service Plan (Linux)
module appServicePlan 'modules/appServicePlan.bicep' = {
  name: 'appServicePlan'
  scope: rg
  params: {
    name: names.appServicePlan
    location: location
    tags: tags
    sku: appServicePlanSku
  }
}

// Web App for Containers
module webApp 'modules/webApp.bicep' = {
  name: 'webApp'
  scope: rg
  params: {
    name: names.webApp
    location: location
    tags: union(tags, {
      'azd-service-name': 'web'  // Required tag for AZD - matches service name in azure.yaml
    })
    appServicePlanId: appServicePlan.outputs.resourceId
    containerRegistryName: containerRegistry.outputs.name
    containerRegistryLoginServer: containerRegistry.outputs.loginServer
    managedIdentityId: managedIdentity.outputs.resourceId
    managedIdentityClientId: managedIdentity.outputs.clientId
    appInsightsConnectionString: appInsights.outputs.connectionString
    appInsightsInstrumentationKey: appInsights.outputs.instrumentationKey
  }
}

// Role Assignment: AcrPull for Managed Identity
module acrPullRole 'modules/acrRoleAssignment.bicep' = {
  name: 'acrPullRole'
  scope: rg
  params: {
    containerRegistryName: containerRegistry.outputs.name
    principalId: managedIdentity.outputs.principalId
  }
}

// ============================================================================
// Outputs (Required by AZD)
// ============================================================================

@description('The resource group ID')
output RESOURCE_GROUP_ID string = rg.id

@description('The resource group name')
output AZURE_RESOURCE_GROUP string = rg.name

@description('The Container Registry login server')
output AZURE_CONTAINER_REGISTRY_ENDPOINT string = containerRegistry.outputs.loginServer

@description('The Container Registry name')
output AZURE_CONTAINER_REGISTRY_NAME string = containerRegistry.outputs.name

@description('The Web App default hostname')
output AZURE_WEB_APP_URL string = 'https://${webApp.outputs.defaultHostname}'

@description('The Application Insights connection string')
output APPLICATIONINSIGHTS_CONNECTION_STRING string = appInsights.outputs.connectionString

@description('The Log Analytics Workspace ID')
output AZURE_LOG_ANALYTICS_WORKSPACE_ID string = logAnalytics.outputs.resourceId
