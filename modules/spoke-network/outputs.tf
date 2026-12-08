output "spoke_rg_name" {
  description = "Name of the Spoke resource group."
  value       = azurerm_resource_group.spoke.name
}

output "spoke_vnet_id" {
  description = "Resource ID of the Spoke Virtual Network."
  value       = azurerm_virtual_network.spoke.id
}

output "spoke_vnet_name" {
  description = "Name of the Spoke Virtual Network."
  value       = azurerm_virtual_network.spoke.name
}

output "subnet_ids" {
  description = "Map of tier names (web, app, data, pe) to their Subnet Resource IDs."
  value       = { for k, s in azurerm_subnet.tiers : k => s.id }
}

output "route_table_id" {
  description = "Resource ID of the Spoke Forced Tunneling Route Table."
  value       = azurerm_route_table.forced_tunnel.id
}
