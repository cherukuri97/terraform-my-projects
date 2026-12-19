output "resource_group_name" {
  description = "Deployed workload resource group name."
  value       = azurerm_resource_group.workload.name
}

output "storage_account_name" {
  description = "Deployed workload storage account name."
  value       = azurerm_storage_account.app.name
}
