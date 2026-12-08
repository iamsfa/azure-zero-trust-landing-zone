data "terraform_remote_state" "hub" {
  backend = "azurerm"

  config = {
    resource_group_name  = var.tfstate_rg_name
    storage_account_name = var.tfstate_storage_account
    container_name       = "tfstate"
    key                  = "hub/network.tfstate"
    use_oidc             = true
    use_azuread_auth     = true
  }
}

module "spoke_network" {
  source = "../../modules/spoke-network"

  environment              = var.environment
  location                 = var.location
  location_short           = var.location_short
  vnet_address_space       = var.vnet_address_space
  subnet_prefixes          = var.subnet_prefixes
  hub_rg_name              = data.terraform_remote_state.hub.outputs.hub_rg_name
  hub_vnet_id              = data.terraform_remote_state.hub.outputs.hub_vnet_id
  hub_vnet_name            = data.terraform_remote_state.hub.outputs.hub_vnet_name
  firewall_private_ip      = data.terraform_remote_state.hub.outputs.firewall_private_ip
  governance_rg_name       = data.terraform_remote_state.hub.outputs.governance_rg_name
  kv_private_dns_zone_name = data.terraform_remote_state.hub.outputs.kv_private_dns_zone_name
  tags                     = var.common_tags
}
