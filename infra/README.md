# ZavaStorefront Infrastructure

This directory contains the Azure infrastructure as code (IaC) for the ZavaStorefront application, using **Bicep** and **Azure Developer CLI (AZD)**.

## Architecture Overview

```
┌─────────────────────────────────────────────────────────────────┐
│                     Resource Group                               │
│                   (rg-{environmentName})                         │
│                                                                  │
│  ┌──────────────┐    ┌──────────────┐    ┌──────────────┐       │
│  │   Managed    │    │  Container   │    │ App Service  │       │
│  │   Identity   │───▶│   Registry   │◀───│    Plan      │       │
│  │              │    │   (Basic)    │    │   (Linux)    │       │
│  └──────────────┘    └──────────────┘    └──────┬───────┘       │
│         │                                        │               │
│         │ AcrPull Role                          │               │
│         ▼                                        ▼               │
│  ┌──────────────────────────────────────────────────────────┐   │
│  │                    Web App for Containers                 │   │
│  │                    (Linux Container App)                  │   │
│  └──────────────────────────────────────────────────────────┘   │
│         │                                                        │
│         │ Telemetry                                             │
│         ▼                                                        │
│  ┌──────────────┐    ┌──────────────┐                           │
│  │ Application  │───▶│ Log Analytics│                           │
│  │   Insights   │    │  Workspace   │                           │
│  └──────────────┘    └──────────────┘                           │
│                                                                  │
└─────────────────────────────────────────────────────────────────┘
```

## Resources Deployed

| Resource | Type | Purpose |
|----------|------|---------|
| Resource Group | `Microsoft.Resources/resourceGroups` | Container for all resources |
| User-Assigned Managed Identity | `Microsoft.ManagedIdentity/userAssignedIdentities` | Authentication to ACR |
| Log Analytics Workspace | `Microsoft.OperationalInsights/workspaces` | Monitoring data store |
| Application Insights | `Microsoft.Insights/components` | Application telemetry |
| Container Registry | `Microsoft.ContainerRegistry/registries` | Docker image storage |
| App Service Plan | `Microsoft.Web/serverfarms` | Linux compute resources |
| Web App | `Microsoft.Web/sites` | Container hosting |
| Role Assignment | `Microsoft.Authorization/roleAssignments` | AcrPull permission |

## Prerequisites

- [Azure CLI](https://docs.microsoft.com/cli/azure/install-azure-cli) (v2.50.0+)
- [Azure Developer CLI (azd)](https://learn.microsoft.com/azure/developer/azure-developer-cli/install-azd) (v1.0.0+)
- [Bicep CLI](https://docs.microsoft.com/azure/azure-resource-manager/bicep/install) (v0.20.0+)
- Azure subscription with appropriate permissions

## Quick Start

### 1. Initialize AZD Environment

```bash
# Login to Azure
azd auth login

# Initialize a new environment (e.g., 'dev')
azd init -e dev
```

### 2. Configure Environment

```bash
# Set the Azure location
azd env set AZURE_LOCATION westus3
```

### 3. Deploy Infrastructure

```bash
# Preview the deployment
azd provision --preview

# Deploy the infrastructure
azd provision
```

### 4. Deploy Application

```bash
# Build and deploy the application
azd deploy
```

### One-Command Deployment

```bash
# Do it all in one command
azd up
```

## File Structure

```
infra/
├── main.bicep              # Root orchestration template
├── main.parameters.json    # AZD parameters file
├── README.md               # This file
└── modules/
    ├── managedIdentity.bicep    # User-assigned managed identity
    ├── logAnalytics.bicep       # Log Analytics workspace
    ├── appInsights.bicep        # Application Insights
    ├── containerRegistry.bicep  # Azure Container Registry
    ├── appServicePlan.bicep     # App Service Plan (Linux)
    ├── webApp.bicep             # Web App for Containers
    └── acrRoleAssignment.bicep  # AcrPull role assignment
```

## Parameters

| Parameter | Description | Default |
|-----------|-------------|---------|
| `environmentName` | Environment name (dev, staging, prod) | Required |
| `location` | Azure region | Required |
| `resourceGroupName` | Resource group name | `rg-{environmentName}` |
| `appServicePlanSku` | App Service Plan SKU | `B1` |
| `containerRegistrySku` | Container Registry SKU | `Basic` |

## Security Best Practices

- ✅ **Managed Identity**: No passwords or keys stored
- ✅ **ACR Admin Disabled**: Uses RBAC-based authentication
- ✅ **HTTPS Only**: All traffic is encrypted
- ✅ **TLS 1.2 Minimum**: Strong encryption standards
- ✅ **FTP Disabled**: No legacy insecure protocols

## Outputs

After deployment, the following values are available:

| Output | Description |
|--------|-------------|
| `RESOURCE_GROUP_ID` | Resource group resource ID |
| `AZURE_RESOURCE_GROUP` | Resource group name |
| `AZURE_CONTAINER_REGISTRY_ENDPOINT` | ACR login server URL |
| `AZURE_CONTAINER_REGISTRY_NAME` | ACR name |
| `AZURE_WEB_APP_URL` | Web application URL |
| `APPLICATIONINSIGHTS_CONNECTION_STRING` | App Insights connection |

## Cleanup

```bash
# Delete all resources
azd down

# Force delete without confirmation
azd down --force --purge
```

## Troubleshooting

### Check Deployment Logs

```bash
# View deployment logs
azd provision --debug
```

### Validate Bicep Templates

```bash
# Validate the main template
az bicep build --file main.bicep
```

### Check Container Logs

```bash
# Stream logs from the web app
az webapp log tail --name <webapp-name> --resource-group <rg-name>
```

## Contributing

1. Create a feature branch
2. Make changes to Bicep files
3. Test with `azd provision --preview`
4. Submit a pull request
