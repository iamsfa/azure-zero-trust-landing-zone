module "hub_network" {
  source = "../../modules/hub-network"

  location             = var.location
  location_short       = var.location_short
  vnet_address_space   = var.vnet_address_space
  subnet_prefixes      = var.subnet_prefixes
  spoke_address_spaces = var.spoke_address_spaces
  tags                 = var.common_tags
}

module "security_governance" {
  source = "../../modules/security-governance"

  location          = var.location
  location_short    = var.location_short
  hub_rg_id         = module.hub_network.hub_rg_id
  hub_vnet_id       = module.hub_network.hub_vnet_id
  shared_subnet_id  = module.hub_network.shared_subnet_id
  firewall_id       = module.hub_network.firewall_id
  key_vault_suffix  = var.key_vault_suffix
  allowed_locations = [var.location]
  tags              = var.common_tags
}
