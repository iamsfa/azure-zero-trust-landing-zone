variable "location" {
  description = "Azure region for security and governance resources."
  type        = string
}

variable "location_short" {
  description = "Short location code used in resource naming."
  type        = string
  default     = "ci"
}

variable "hub_rg_id" {
  description = "Hub Resource Group ID where governance Azure Policies are assigned."
  type        = string
}

variable "hub_vnet_id" {
  description = "Hub Virtual Network ID linked to the Key Vault Private DNS Zone."
  type        = string
}

variable "shared_subnet_id" {
  description = "Hub shared subnet ID hosting the Key Vault Private Endpoint."
  type        = string
}

variable "firewall_id" {
  description = "Hub Azure Firewall ID for diagnostic log forwarding."
  type        = string
}

variable "key_vault_suffix" {
  description = "Unique lowercase alphanumeric suffix (4-8 chars) for globally unique Key Vault name."
  type        = string
}

variable "allowed_locations" {
  description = "List of approved Azure regions enforced by Azure Policy."
  type        = list(string)
  default     = ["centralindia"]
}

variable "tags" {
  description = "Common governance tags applied to all security resources."
  type        = map(string)
}
