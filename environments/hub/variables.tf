variable "location" {
  description = "Primary Azure deployment region."
  type        = string
}

variable "location_short" {
  description = "Short location code for naming conventions."
  type        = string
}

variable "vnet_address_space" {
  description = "Hub VNet CIDR address space."
  type        = list(string)
}

variable "subnet_prefixes" {
  description = "Hub subnet CIDR allocation."
  type = object({
    firewall = string
    bastion  = string
    gateway  = string
    shared   = string
  })
}

variable "spoke_address_spaces" {
  description = "Authorized spoke CIDRs permitted through Hub Firewall rules."
  type        = list(string)
}

variable "key_vault_suffix" {
  description = "Globally unique lowercase suffix for Key Vault naming."
  type        = string
}

variable "common_tags" {
  description = "Mandatory governance tags."
  type        = map(string)
}
