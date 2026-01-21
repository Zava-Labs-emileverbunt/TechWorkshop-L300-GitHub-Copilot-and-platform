# GitHub Actions Deployment

This workflow builds the container image and deploys it to Azure App Service using OIDC (no secrets required for Azure login).

## Required Configuration

### Variables

Create these variables in **Settings > Secrets and variables > Actions > Variables**:

| Variable | Description | Example |
|----------|-------------|---------|
| `AZURE_CLIENT_ID` | App registration client ID | `xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx` |
| `AZURE_TENANT_ID` | Azure AD tenant ID | `xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx` |
| `AZURE_SUBSCRIPTION_ID` | Azure subscription ID | `xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx` |
| `ACR_NAME` | ACR resource name | `azacr<token>` |
| `ACR_LOGIN_SERVER` | ACR login server URL | `azacr<token>.azurecr.io` |
| `AZURE_WEBAPP_NAME` | Web App resource name | `azapp<token>` |

## Setup Steps

### 1. Create App Registration with Federated Credential

```bash
# Create app registration
az ad app create --display-name "github-deploy"

# Get the app ID
APP_ID=$(az ad app list --display-name "github-deploy-techexcel" --query "[0].appId" -o tsv)

# Create service principal
az ad sp create --id $env:APP_ID

# Assign Contributor role to resource group
az role assignment create --assignee $env:APP_ID --role Contributor --scope /subscriptions/8ba6beb6-7927-4382-9424-119d6b159ec4/resourceGroups/rg-dev

# Add federated credential for GitHub Actions
az ad app federated-credential create --id $env:APP_ID --parameters '{
  "name": "github-actions",
  "issuer": "https://token.actions.githubusercontent.com",
  "subject": "repo:microsoft/TechWorkshop-L300-GitHub-Copilot-and-platform:ref:refs/heads/main",
  "audiences": ["api://AzureADTokenExchange"]
}'
```

### 2. Get Resource Names

```bash
az webapp list --resource-group rg-dev --query "[].name" -o tsv
az acr list --resource-group rg-dev --query "[].{name:name,loginServer:loginServer}" -o table
```
