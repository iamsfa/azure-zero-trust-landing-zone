output "spoke_rg_name" {
  description = "Spoke resource group name."
  value       = module.spoke_network.spoke_rg_name
}

output "spoke_vnet_id" {
  description = "Spoke VNet resource ID."
  value       = module.spoke_network.spoke_vnet_id
}

output "subnet_ids" {
  description = "Spoke tier subnet IDs."
  value       = module.spoke_network.subnet_ids
}

output "route_table_id" {
  description = "Spoke forced-tunneling Route Table ID."
  value       = module.spoke_network.route_table_id
}
