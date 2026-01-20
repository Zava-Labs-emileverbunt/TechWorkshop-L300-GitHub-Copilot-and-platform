// ============================================================================
// ACR Role Assignment
// Grants AcrPull permission to the managed identity for pulling container images
// ============================================================================

@description('Name of the Container Registry')
param containerRegistryName string

@description('Principal ID of the managed identity to grant access')
param principalId string

// ============================================================================
// Variables
// ============================================================================

// AcrPull role definition ID
var acrPullRoleDefinitionId = subscriptionResourceId('Microsoft.Authorization/roleDefinitions', '7f951dda-4ed3-4680-a7ca-43fe172d538d')

// ============================================================================
// Resources
// ============================================================================

// Reference existing Container Registry
resource containerRegistry 'Microsoft.ContainerRegistry/registries@2023-07-01' existing = {
  name: containerRegistryName
}

// Role Assignment: AcrPull
resource acrPullRoleAssignment 'Microsoft.Authorization/roleAssignments@2022-04-01' = {
  name: guid(containerRegistry.id, principalId, acrPullRoleDefinitionId)
  scope: containerRegistry
  properties: {
    principalId: principalId
    roleDefinitionId: acrPullRoleDefinitionId
    principalType: 'ServicePrincipal'
  }
}

// ============================================================================
// Outputs
// ============================================================================

@description('The ID of the role assignment')
output roleAssignmentId string = acrPullRoleAssignment.id
