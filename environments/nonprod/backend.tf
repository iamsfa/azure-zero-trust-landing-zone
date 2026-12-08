terraform {
  backend "azurerm" {
    resource_group_name  = "rg-tfstate-lz-ci"
    storage_account_name = "sttfstatelzci01"
    container_name       = "tfstate"
    key                  = "nonprod/spoke.tfstate"
    use_oidc             = true
    use_azuread_auth     = true
  }
}
