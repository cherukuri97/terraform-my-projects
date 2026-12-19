# Remote state with OIDC authentication and Azure Blob Lease state locking
terraform {
  backend "azurerm" {
    use_oidc         = true
    use_azuread_auth = true
  }
}
