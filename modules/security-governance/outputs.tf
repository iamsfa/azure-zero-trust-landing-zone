output "governance_rg_name" {
  description = "Name of the Hub governance resource group."
  value       = azurerm_resource_group.governance.name
}

output "log_analytics_workspace_id" {
  description = "Resource ID of the central Log Analytics Workspace."
  value       = azurerm_log_analytics_workspace.central.id
}

output "key_vault_id" {
  description = "Resource ID of the Zero-Trust Hub Key Vault."
  value       = azurerm_key_vault.hub.id
}

output "key_vault_uri" {
  description = "Vault URI for private endpoint resolution."
  value       = azurerm_key_vault.hub.vault_uri
}

output "kv_private_dns_zone_name" {
  description = "Private DNS Zone name for Azure Key Vault."
  value       = azurerm_private_dns_zone.key_vault.name
}
