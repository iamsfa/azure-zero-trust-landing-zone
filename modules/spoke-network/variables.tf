variable "environment" {
  description = "Spoke workload environment identifier (e.g., nonprod, prod)."
  type        = string
}

variable "location" {
  description = "Azure region for the Spoke Landing Zone."
  type        = string
}

variable "location_short" {
  description = "Short location code used in resource naming."
  type        = string
  default     = "ci"
}

variable "vnet_address_space" {
  description = "Non-overlapping CIDR address space for this Spoke VNet."
  type        = list(string)
}

variable "subnet_prefixes" {
  description = "CIDR blocks for the four isolated Spoke tiers."
  type = object({
    web  = string
    app  = string
    data = string
    pe   = string
  })
}

variable "hub_rg_name" {
  description = "Hub Resource Group name (from Hub remote state)."
  type        = string
}

variable "hub_vnet_id" {
  description = "Hub Virtual Network ID (from Hub remote state)."
  type        = string
}

variable "hub_vnet_name" {
  description = "Hub Virtual Network name (from Hub remote state)."
  type        = string
}

variable "firewall_private_ip" {
  description = "Private IP of Hub Azure Firewall used as Forced Tunneling Next Hop."
  type        = string
}

variable "governance_rg_name" {
  description = "Hub governance Resource Group name owning shared Private DNS Zones."
  type        = string
}

variable "kv_private_dns_zone_name" {
  description = "Private DNS Zone name for Key Vault resolution from this Spoke."
  type        = string
}

variable "tags" {
  description = "Common governance tags applied to all Spoke resources."
  type        = map(string)
}
