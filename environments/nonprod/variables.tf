variable "environment" {
  description = "Spoke environment name."
  type        = string
}

variable "location" {
  description = "Primary Azure deployment region."
  type        = string
}

variable "location_short" {
  description = "Short region code for naming."
  type        = string
}

variable "vnet_address_space" {
  description = "Non-overlapping CIDR address space for this spoke."
  type        = list(string)
}

variable "subnet_prefixes" {
  description = "Tiered subnet CIDRs."
  type = object({
    web  = string
    app  = string
    data = string
    pe   = string
  })
}

variable "tfstate_rg_name" {
  description = "Resource group hosting Terraform remote state."
  type        = string
  default     = "rg-tfstate-lz-ci"
}

variable "tfstate_storage_account" {
  description = "Storage account hosting Terraform remote state."
  type        = string
  default     = "sttfstatelzci01"
}

variable "common_tags" {
  description = "Mandatory governance tags."
  type        = map(string)
}
