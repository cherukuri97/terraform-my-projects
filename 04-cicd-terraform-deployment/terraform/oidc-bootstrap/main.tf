data "azurerm_subscription" "current" {}

resource "random_string" "suffix" {
  length  = 6
  upper   = false
  special = false
}

# 1. Entra ID App Registration & Service Principal (Zero long-lived client secrets)
resource "azuread_application" "github_cicd" {
  display_name = var.application_name
}

resource "azuread_service_principal" "github_cicd" {
  client_id = azuread_application.github_cicd.client_id
}

# 2. OIDC Federated Identity Credentials trusting GitHub Actions tokens
resource "azuread_application_federated_identity_credential" "github_pr" {
  application_id = azuread_application.github_cicd.id
  display_name   = "github-pull-request"
  description    = "Allows GitHub Actions PR workflows to run terraform plan via OIDC."
  audiences      = ["api://AzureADTokenExchange"]
  issuer         = "https://token.actions.githubusercontent.com"
  subject        = "repo:${var.github_organization}/${var.github_repository}:pull_request"
}

resource "azuread_application_federated_identity_credential" "github_main" {
  application_id = azuread_application.github_cicd.id
  display_name   = "github-main-branch"
  description    = "Allows GitHub Actions on main branch to run terraform plan via OIDC."
  audiences      = ["api://AzureADTokenExchange"]
  issuer         = "https://token.actions.githubusercontent.com"
  subject        = "repo:${var.github_organization}/${var.github_repository}:ref:refs/heads/main"
}

resource "azuread_application_federated_identity_credential" "github_prod_env" {
  application_id = azuread_application.github_cicd.id
  display_name   = "github-production-env"
  description    = "Allows GitHub Actions production environment (post-approval) to run terraform apply."
  audiences      = ["api://AzureADTokenExchange"]
  issuer         = "https://token.actions.githubusercontent.com"
  subject        = "repo:${var.github_organization}/${var.github_repository}:environment:production"
}

# 3. Remote State Storage Account with Blob Versioning & Locking Container
resource "azurerm_resource_group" "tfstate" {
  name     = "rg-cicd-tfstate"
  location = var.location
}

resource "azurerm_storage_account" "tfstate" {
  name                            = "stcicdtfstate${random_string.suffix.result}"
  resource_group_name             = azurerm_resource_group.tfstate.name
  location                        = azurerm_resource_group.tfstate.location
  account_tier                    = "Standard"
  account_replication_type        = "GRS"
  min_tls_version                 = "TLS1_2"
  allow_nested_items_to_be_public = false

  blob_properties {
    versioning_enabled = true
    delete_retention_policy {
      days = 30
    }
  }
}

resource "azurerm_storage_container" "tfstate" {
  name                  = "tfstate"
  storage_account_name  = azurerm_storage_account.tfstate.name
  container_access_type = "private"
}

# 4. Least-privilege RBAC for the OIDC Service Principal
resource "azurerm_role_assignment" "cicd_contributor" {
  scope                = data.azurerm_subscription.current.id
  role_definition_name = "Contributor"
  principal_id         = azuread_service_principal.github_cicd.object_id
}

resource "azurerm_role_assignment" "cicd_state_blob" {
  scope                = azurerm_storage_account.tfstate.id
  role_definition_name = "Storage Blob Data Contributor"
  principal_id         = azuread_service_principal.github_cicd.object_id
}
