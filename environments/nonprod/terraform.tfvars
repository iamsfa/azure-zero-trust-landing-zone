environment    = "nonprod"
location       = "centralindia"
location_short = "ci"

vnet_address_space = ["10.20.0.0/16"]

subnet_prefixes = {
  web  = "10.20.1.0/24"
  app  = "10.20.2.0/24"
  data = "10.20.3.0/24"
  pe   = "10.20.4.0/24"
}

common_tags = {
  Environment = "NonProd"
  Owner       = "Application-Cloud-Team"
  CostCenter  = "CC-NONPROD-002"
  ManagedBy   = "Terraform"
}
