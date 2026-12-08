output "hub_rg_name" {
  description = "Hub network resource group name consumed by spoke stacks."
  value       = module.hub_network.hub_rg_name
}

output "hub_vnet_id" {
  description = "Hub VNet ID consumed by spoke stacks for peering."
  value       = module.hub_network.hub_vnet_id
}

output "hub_vnet_name" {
  description = "Hub VNet name consumed by spoke stacks for bidirectional peering."
  value       = module.hub_network.hub_vnet_name
}

output "firewall_private_ip" {
  description = "Hub Azure Firewall private IP consumed by spoke Route Tables."
  value       = module.hub_network.firewall_private_ip
}

output "firewall_public_ip" {
  description = "Hub Azure Firewall egress public IP."
  value       = module.hub_network.firewall_public_ip
}

output "bastion_fqdn" {
  description = "Hub Azure Bastion DNS name."
  value       = module.hub_network.bastion_fqdn
}

output "governance_rg_name" {
  description = "Governance resource group name consumed by spokes for Private DNS linking."
  value       = module.security_governance.governance_rg_name
}

output "kv_private_dns_zone_name" {
  description = "Key Vault Private DNS Zone name consumed by spoke stacks."
  value       = module.security_governance.kv_private_dns_zone_name
}

output "log_analytics_workspace_id" {
  description = "Central Log Analytics Workspace ID."
  value       = module.security_governance.log_analytics_workspace_id
}
