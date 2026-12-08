location       = "centralindia"
location_short = "ci"

vnet_address_space = ["10.0.0.0/16"]

subnet_prefixes = {
  firewall = "10.0.1.0/26"
  bastion  = "10.0.2.0/26"
  gateway  = "10.0.3.0/27"
  shared   = "10.0.4.0/24"
}

spoke_address_spaces = [
  "10.10.0.0/16",
  "10.20.0.0/16"
]

key_vault_suffix = "ci01lz"

common_tags = {
  Environment = "Hub-Platform"
  Owner       = "Platform-Cloud-Admin"
  CostCenter  = "CC-PLATFORM-001"
  ManagedBy   = "Terraform"
}
