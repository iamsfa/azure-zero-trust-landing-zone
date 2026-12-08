environment    = "prod"
location       = "centralindia"
location_short = "ci"

vnet_address_space = ["10.10.0.0/16"]

subnet_prefixes = {
  web  = "10.10.1.0/24"
  app  = "10.10.2.0/24"
  data = "10.10.3.0/24"
  pe   = "10.10.4.0/24"
}

common_tags = {
  Environment = "Production"
  Owner       = "Application-Cloud-Team"
  CostCenter  = "CC-PROD-003"
  ManagedBy   = "Terraform"
}
