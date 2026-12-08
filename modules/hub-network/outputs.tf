output "hub_rg_id" {
  description = "Resource ID of the Hub network resource group."
  value       = azurerm_resource_group.hub.id
}

output "hub_rg_name" {
  description = "Name of the Hub network resource group."
  value       = azurerm_resource_group.hub.name
}

output "hub_vnet_id" {
  description = "Resource ID of the Hub Virtual Network."
  value       = azurerm_virtual_network.hub.id
}

output "hub_vnet_name" {
  description = "Name of the Hub Virtual Network."
  value       = azurerm_virtual_network.hub.name
}

output "shared_subnet_id" {
  description = "Resource ID of the Hub shared services subnet for Private Endpoints."
  value       = azurerm_subnet.shared.id
}

output "firewall_id" {
  description = "Resource ID of the Hub Azure Firewall."
  value       = azurerm_firewall.hub.id
}

output "firewall_private_ip" {
  description = "Private IP address of the Hub Azure Firewall (used as UDR Next Hop)."
  value       = azurerm_firewall.hub.ip_configuration[0].private_ip_address
}

output "firewall_public_ip" {
  description = "Public SNAT IP address of the Hub Azure Firewall."
  value       = azurerm_public_ip.firewall.ip_address
}

output "bastion_fqdn" {
  description = "DNS hostname of the Hub Azure Bastion service."
  value       = azurerm_bastion_host.hub.dns_name
}
