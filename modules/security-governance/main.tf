data "azurerm_client_config" "current" {}

data "azurerm_policy_definition" "allowed_locations" {
  display_name = "Allowed locations"
}

data "azurerm_policy_definition" "require_tag_on_rg" {
  display_name = "Require a tag on resource groups"
}

resource "azurerm_resource_group" "governance" {
  name     = "rg-hub-governance-${var.location_short}-01"
  location = var.location
  tags     = var.tags
}

# ---------------------------------------------------------------------------
# Centralized Observability (Log Analytics Workspace)
# ---------------------------------------------------------------------------
resource "azurerm_log_analytics_workspace" "central" {
  name                = "law-hub-lz-${var.location_short}-01"
  location            = azurerm_resource_group.governance.location
  resource_group_name = azurerm_resource_group.governance.name
  sku                 = "PerGB2018"
  retention_in_days   = 30
  tags                = var.tags
}

resource "azurerm_monitor_diagnostic_setting" "firewall" {
  name                       = "diag-afw-to-law"
  target_resource_id         = var.firewall_id
  log_analytics_workspace_id = azurerm_log_analytics_workspace.central.id

  enabled_log {
    category = "AZFWNetworkRule"
  }

  enabled_log {
    category = "AZFWApplicationRule"
  }

  enabled_log {
    category = "AZFWThreatIntel"
  }

  enabled_metric {
    category = "AllMetrics"
  }
}

# ---------------------------------------------------------------------------
# Zero-Trust Azure Key Vault (RBAC + Purge Protection + Private Endpoint Only)
# ---------------------------------------------------------------------------
resource "azurerm_key_vault" "hub" {
  name                          = "kv-hub-lz-${var.key_vault_suffix}"
  location                      = azurerm_resource_group.governance.location
  resource_group_name           = azurerm_resource_group.governance.name
  tenant_id                     = data.azurerm_client_config.current.tenant_id
  sku_name                      = "standard"
  rbac_authorization_enabled    = true
  purge_protection_enabled      = true
  soft_delete_retention_days    = 90
  public_network_access_enabled = false
  tags                          = var.tags

  network_acls {
    default_action = "Deny"
    bypass         = "AzureServices"
  }
}

resource "azurerm_monitor_diagnostic_setting" "key_vault" {
  name                       = "diag-kv-to-law"
  target_resource_id         = azurerm_key_vault.hub.id
  log_analytics_workspace_id = azurerm_log_analytics_workspace.central.id

  enabled_log {
    category = "AuditEvent"
  }

  enabled_metric {
    category = "AllMetrics"
  }
}

resource "azurerm_private_dns_zone" "key_vault" {
  name                = "privatelink.vaultcore.azure.net"
  resource_group_name = azurerm_resource_group.governance.name
  tags                = var.tags
}

resource "azurerm_private_dns_zone_virtual_network_link" "hub" {
  name                  = "pdns-link-hub-kv"
  resource_group_name   = azurerm_resource_group.governance.name
  private_dns_zone_name = azurerm_private_dns_zone.key_vault.name
  virtual_network_id    = var.hub_vnet_id
  registration_enabled  = false
  tags                  = var.tags
}

resource "azurerm_private_endpoint" "key_vault" {
  name                = "pe-kv-hub-${var.location_short}-01"
  location            = azurerm_resource_group.governance.location
  resource_group_name = azurerm_resource_group.governance.name
  subnet_id           = var.shared_subnet_id
  tags                = var.tags

  private_service_connection {
    name                           = "psc-kv-hub"
    private_connection_resource_id = azurerm_key_vault.hub.id
    is_manual_connection           = false
    subresource_names              = ["vault"]
  }

  private_dns_zone_group {
    name                 = "kv-dns-zone-group"
    private_dns_zone_ids = [azurerm_private_dns_zone.key_vault.id]
  }
}

# ---------------------------------------------------------------------------
# Azure Policy Guardrails (Region Restriction + Mandatory Tag Enforcement)
# ---------------------------------------------------------------------------
resource "azurerm_resource_group_policy_assignment" "allowed_locations" {
  name                 = "pol-allowed-locations-hub"
  resource_group_id    = var.hub_rg_id
  policy_definition_id = data.azurerm_policy_definition.allowed_locations.id
  display_name         = "Enforce Approved Azure Regions"

  parameters = jsonencode({
    listOfAllowedLocations = {
      value = var.allowed_locations
    }
  })
}

resource "azurerm_resource_group_policy_assignment" "require_environment_tag" {
  name                 = "pol-require-env-tag-hub"
  resource_group_id    = azurerm_resource_group.governance.id
  policy_definition_id = data.azurerm_policy_definition.require_tag_on_rg.id
  display_name         = "Require Environment Tag on Governance Resources"

  parameters = jsonencode({
    tagName = {
      value = "Environment"
    }
  })
}
