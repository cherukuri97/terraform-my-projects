output "resource_group_name" {
  description = "Resource group created for this environment."
  value       = azurerm_resource_group.this.name
}

output "web_app_url" {
  description = "Default HTTPS URL of the Linux Web App."
  value       = "https://${azurerm_linux_web_app.this.default_hostname}"
}

output "storage_account_name" {
  description = "Storage account created for this environment."
  value       = azurerm_storage_account.app.name
}

output "service_plan_sku" {
  description = "Deployed App Service Plan SKU."
  value       = azurerm_service_plan.this.sku_name
}
