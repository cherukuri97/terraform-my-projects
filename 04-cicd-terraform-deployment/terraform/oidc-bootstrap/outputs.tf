output "azure_client_id" {
  description = "Store as GitHub Actions variable/secret AZURE_CLIENT_ID."
  value       = azuread_application.github_cicd.client_id
}

output "azure_tenant_id" {
  description = "Store as GitHub Actions variable/secret AZURE_TENANT_ID."
  value       = data.azurerm_subscription.current.tenant_id
}

output "azure_subscription_id" {
  description = "Store as GitHub Actions variable/secret AZURE_SUBSCRIPTION_ID."
  value       = data.azurerm_subscription.current.subscription_id
}

output "tfstate_storage_account" {
  description = "Storage Account name for remote state and blob locking."
  value       = azurerm_storage_account.tfstate.name
}
