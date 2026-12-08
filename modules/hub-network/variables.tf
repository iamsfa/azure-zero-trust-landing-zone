variable "location" {
  description = "Azure region for the Hub Landing Zone resources."
  type        = string
}

variable "location_short" {
  description = "Short location code used in resource naming (e.g., ci for centralindia)."
  type        = string
  default     = "ci"
}

variable "vnet_address_space" {
  description = "Address space CIDR for the Hub Virtual Network."
  type        = list(string)
  default     = ["10.0.0.0/16"]
}

variable "subnet_prefixes" {
  description = "CIDR blocks for the four dedicated Hub subnets."
  type = object({
    firewall = string
    bastion  = string
    gateway  = string
    shared   = string
  })
  default = {
    firewall = "10.0.1.0/26"
    bastion  = "10.0.2.0/26"
    gateway  = "10.0.3.0/27"
    shared   = "10.0.4.0/24"
  }
}

variable "spoke_address_spaces" {
  description = "Spoke VNet CIDRs allowed to route through the Hub Azure Firewall."
  type        = list(string)
  default     = ["10.10.0.0/16", "10.20.0.0/16"]
}

variable "tags" {
  description = "Common governance tags applied to all Hub resources."
  type        = map(string)
}
