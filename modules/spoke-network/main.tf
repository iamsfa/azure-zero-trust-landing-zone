locals {
  spoke_subnets = {
    web  = var.subnet_prefixes.web
    app  = var.subnet_prefixes.app
    data = var.subnet_prefixes.data
    pe   = var.subnet_prefixes.pe
  }

  # Workload tiers forced through Hub Azure Firewall (excludes Private Endpoint subnet)
  routed_tiers = toset(["web", "app", "data"])
}

resource "azurerm_resource_group" "spoke" {
  name     = "rg-spoke-${var.environment}-${var.location_short}-01"
  location = var.location
  tags     = var.tags
}

resource "azurerm_virtual_network" "spoke" {
  name                = "vnet-spoke-${var.environment}-${var.location_short}-01"
  location            = azurerm_resource_group.spoke.location
  resource_group_name = azurerm_resource_group.spoke.name
  address_space       = var.vnet_address_space
  tags                = var.tags
}

resource "azurerm_subnet" "tiers" {
  for_each = local.spoke_subnets

  name                              = "snet-${var.environment}-${each.key}-01"
  resource_group_name               = azurerm_resource_group.spoke.name
  virtual_network_name              = azurerm_virtual_network.spoke.name
  address_prefixes                  = [each.value]
  private_endpoint_network_policies = "Enabled"
}

# ---------------------------------------------------------------------------
# Tiered Zero-Trust Network Security Groups (Micro-Segmentation)
# ---------------------------------------------------------------------------
resource "azurerm_network_security_group" "web" {
  name                = "nsg-${var.environment}-web-${var.location_short}-01"
  location            = azurerm_resource_group.spoke.location
  resource_group_name = azurerm_resource_group.spoke.name
  tags                = var.tags

  security_rule {
    name                       = "AllowHttpsFromVnet"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "443"
    source_address_prefix      = "VirtualNetwork"
    destination_address_prefix = var.subnet_prefixes.web
  }

  security_rule {
    name                       = "DenyAllOtherInbound"
    priority                   = 4096
    direction                  = "Inbound"
    access                     = "Deny"
    protocol                   = "*"
    source_port_range          = "*"
    destination_port_range     = "*"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }
}

resource "azurerm_network_security_group" "app" {
  name                = "nsg-${var.environment}-app-${var.location_short}-01"
  location            = azurerm_resource_group.spoke.location
  resource_group_name = azurerm_resource_group.spoke.name
  tags                = var.tags

  security_rule {
    name                       = "AllowHttpsFromWebTierOnly"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "443"
    source_address_prefix      = var.subnet_prefixes.web
    destination_address_prefix = var.subnet_prefixes.app
  }

  security_rule {
    name                       = "DenyAllOtherInbound"
    priority                   = 4096
    direction                  = "Inbound"
    access                     = "Deny"
    protocol                   = "*"
    source_port_range          = "*"
    destination_port_range     = "*"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }
}

resource "azurerm_network_security_group" "data" {
  name                = "nsg-${var.environment}-data-${var.location_short}-01"
  location            = azurerm_resource_group.spoke.location
  resource_group_name = azurerm_resource_group.spoke.name
  tags                = var.tags

  security_rule {
    name                       = "AllowSqlFromAppTierOnly"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "1433"
    source_address_prefix      = var.subnet_prefixes.app
    destination_address_prefix = var.subnet_prefixes.data
  }

  security_rule {
    name                       = "DenyAllOtherInbound"
    priority                   = 4096
    direction                  = "Inbound"
    access                     = "Deny"
    protocol                   = "*"
    source_port_range          = "*"
    destination_port_range     = "*"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }
}

resource "azurerm_network_security_group" "pe" {
  name                = "nsg-${var.environment}-pe-${var.location_short}-01"
  location            = azurerm_resource_group.spoke.location
  resource_group_name = azurerm_resource_group.spoke.name
  tags                = var.tags

  security_rule {
    name                       = "AllowPrivateServiceTrafficFromSpoke"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_ranges    = ["443", "1433"]
    source_address_prefix      = var.vnet_address_space[0]
    destination_address_prefix = var.subnet_prefixes.pe
  }

  security_rule {
    name                       = "DenyAllOtherInbound"
    priority                   = 4096
    direction                  = "Inbound"
    access                     = "Deny"
    protocol                   = "*"
    source_port_range          = "*"
    destination_port_range     = "*"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }
}

resource "azurerm_subnet_network_security_group_association" "web" {
  subnet_id                 = azurerm_subnet.tiers["web"].id
  network_security_group_id = azurerm_network_security_group.web.id
}

resource "azurerm_subnet_network_security_group_association" "app" {
  subnet_id                 = azurerm_subnet.tiers["app"].id
  network_security_group_id = azurerm_network_security_group.app.id
}

resource "azurerm_subnet_network_security_group_association" "data" {
  subnet_id                 = azurerm_subnet.tiers["data"].id
  network_security_group_id = azurerm_network_security_group.data.id
}

resource "azurerm_subnet_network_security_group_association" "pe" {
  subnet_id                 = azurerm_subnet.tiers["pe"].id
  network_security_group_id = azurerm_network_security_group.pe.id
}

# ---------------------------------------------------------------------------
# Forced Tunneling Route Table (0.0.0.0/0 -> Hub Azure Firewall Private IP)
# ---------------------------------------------------------------------------
resource "azurerm_route_table" "forced_tunnel" {
  name                          = "rt-spoke-${var.environment}-${var.location_short}-01"
  location                      = azurerm_resource_group.spoke.location
  resource_group_name           = azurerm_resource_group.spoke.name
  bgp_route_propagation_enabled = false
  tags                          = var.tags

  route {
    name                   = "udr-default-egress-to-hub-firewall"
    address_prefix         = "0.0.0.0/0"
    next_hop_type          = "VirtualAppliance"
    next_hop_in_ip_address = var.firewall_private_ip
  }
}

resource "azurerm_subnet_route_table_association" "workload_tiers" {
  for_each = local.routed_tiers

  subnet_id      = azurerm_subnet.tiers[each.key].id
  route_table_id = azurerm_route_table.forced_tunnel.id
}

# ---------------------------------------------------------------------------
# Bidirectional Hub-and-Spoke VNet Peering
# ---------------------------------------------------------------------------
resource "azurerm_virtual_network_peering" "spoke_to_hub" {
  name                         = "peer-${var.environment}-to-hub"
  resource_group_name          = azurerm_resource_group.spoke.name
  virtual_network_name         = azurerm_virtual_network.spoke.name
  remote_virtual_network_id    = var.hub_vnet_id
  allow_virtual_network_access = true
  allow_forwarded_traffic      = true
  allow_gateway_transit        = false
  use_remote_gateways          = false
}

resource "azurerm_virtual_network_peering" "hub_to_spoke" {
  name                         = "peer-hub-to-${var.environment}"
  resource_group_name          = var.hub_rg_name
  virtual_network_name         = var.hub_vnet_name
  remote_virtual_network_id    = azurerm_virtual_network.spoke.id
  allow_virtual_network_access = true
  allow_forwarded_traffic      = true
  allow_gateway_transit        = false
  use_remote_gateways          = false
}

# ---------------------------------------------------------------------------
# Link Spoke VNet to Hub Key Vault Private DNS Zone
# ---------------------------------------------------------------------------
resource "azurerm_private_dns_zone_virtual_network_link" "spoke_kv_dns" {
  name                  = "pdns-link-${var.environment}-kv"
  resource_group_name   = var.governance_rg_name
  private_dns_zone_name = var.kv_private_dns_zone_name
  virtual_network_id    = azurerm_virtual_network.spoke.id
  registration_enabled  = false
  tags                  = var.tags
}
