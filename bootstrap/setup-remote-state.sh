#!/usr/bin/env bash
set -euo pipefail

# =============================================================================
# One-Time Bootstrap: Azure Remote State Storage + GitHub Actions OIDC Trust
# Run locally with Azure CLI logged in (`az login`) and Owner/User Access Admin
# permissions on the target Azure Subscription.
# =============================================================================

# --- Customize these variables before running ---
LOCATION="centralindia"
RESOURCE_GROUP="rg-tfstate-lz-ci"
STORAGE_ACCOUNT="sttfstatelzci01"     # Must be globally unique (3-24 lowercase alphanumeric)
CONTAINER_NAME="tfstate"
APP_NAME="sp-github-oidc-azure-lz"
GITHUB_OWNER="<your-github-username>" # e.g. iamsfa
GITHUB_REPO="azure-zero-trust-landing-zone"

echo "==> Fetching active Azure Subscription & Tenant details..."
SUBSCRIPTION_ID=$(az account show --query id -o tsv)
TENANT_ID=$(az account show --query tenantId -o tsv)

echo "Subscription ID : ${SUBSCRIPTION_ID}"
echo "Tenant ID       : ${TENANT_ID}"

echo "==> Creating Resource Group for Terraform Remote State..."
az group create \
  --name "${RESOURCE_GROUP}" \
  --location "${LOCATION}" \
  --tags Environment=Platform ManagedBy=Bootstrap Purpose=TerraformState

echo "==> Creating Storage Account with Entra ID RBAC Only (Shared Keys Disabled)..."
az storage account create \
  --name "${STORAGE_ACCOUNT}" \
  --resource-group "${RESOURCE_GROUP}" \
  --location "${LOCATION}" \
  --sku Standard_LRS \
  --kind StorageV2 \
  --min-tls-version TLS1_2 \
  --https-only true \
  --allow-blob-public-access false \
  --allow-shared-key-access false

echo "==> Enabling Blob Versioning & Soft Delete for State Recovery..."
az storage account blob-service-properties update \
  --account-name "${STORAGE_ACCOUNT}" \
  --resource-group "${RESOURCE_GROUP}" \
  --enable-versioning true \
  --enable-delete-retention true \
  --delete-retention-days 14

echo "==> Creating Blob Container using Entra ID Authentication..."
az storage container create \
  --name "${CONTAINER_NAME}" \
  --account-name "${STORAGE_ACCOUNT}" \
  --auth-mode login

echo "==> Creating Microsoft Entra ID App Registration & Service Principal..."
APP_ID=$(az ad app create --display-name "${APP_NAME}" --query appId -o tsv)
az ad sp create --id "${APP_ID}" >/dev/null
SP_OBJECT_ID=$(az ad sp show --id "${APP_ID}" --query id -o tsv)

echo "==> Assigning Least-Privilege Azure RBAC Roles..."
az role assignment create \
  --assignee-object-id "${SP_OBJECT_ID}" \
  --assignee-principal-type ServicePrincipal \
  --role "Contributor" \
  --scope "/subscriptions/${SUBSCRIPTION_ID}"

STORAGE_ID=$(az storage account show \
  --name "${STORAGE_ACCOUNT}" \
  --resource-group "${RESOURCE_GROUP}" \
  --query id -o tsv)

az role assignment create \
  --assignee-object-id "${SP_OBJECT_ID}" \
  --assignee-principal-type ServicePrincipal \
  --role "Storage Blob Data Contributor" \
  --scope "${STORAGE_ID}"

echo "==> Creating OIDC Federated Identity Credentials for GitHub Environments..."
ENVIRONMENTS=("hub-plan" "hub-apply" "nonprod-plan" "nonprod-apply" "prod-plan" "prod-apply")

for ENV_NAME in "${ENVIRONMENTS[@]}"; do
  echo "    Configuring OIDC trust for environment: ${ENV_NAME}"
  az ad app federated-credential create \
    --id "${APP_ID}" \
    --parameters "{
      \"name\": \"gh-env-${ENV_NAME}\",
      \"issuer\": \"https://token.actions.githubusercontent.com\",
      \"subject\": \"repo:${GITHUB_OWNER}/${GITHUB_REPO}:environment:${ENV_NAME}\",
      \"description\": \"GitHub Actions OIDC trust for ${ENV_NAME}\",
      \"audiences\": [\"api://AzureADTokenExchange\"]
    }" >/dev/null
done

echo ""
echo "============================================================================="
echo "Bootstrap Complete! Add these 3 non-secret IDs to GitHub Repository Secrets:"
echo "  AZURE_CLIENT_ID       = ${APP_ID}"
echo "  AZURE_TENANT_ID       = ${TENANT_ID}"
echo "  AZURE_SUBSCRIPTION_ID = ${SUBSCRIPTION_ID}"
echo ""
echo "Next: Create these 6 GitHub Environments in Settings -> Environments:"
echo "  hub-plan, hub-apply, nonprod-plan, nonprod-apply, prod-plan, prod-apply"
echo "  (Add yourself as a Required Reviewer on the *-apply environments!)"
echo "============================================================================="
