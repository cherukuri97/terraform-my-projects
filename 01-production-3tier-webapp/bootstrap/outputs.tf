output "resource_group_name" {
  description = "Resource group containing the Terraform state Storage Account."
  value       = azurerm_resource_group.tfstate.name
}

output "storage_account_name" {
  description = "Globally unique name of the Storage Account for remote state."
  value       = azurerm_storage_account.tfstate.name
}

output "container_name" {
  description = "Private Blob container name for Terraform state."
  value       = azurerm_storage_container.tfstate.name
}

output "backend_config_hcl" {
  description = "Ready-to-use backend-config.hcl content for the main project."
  value       = <<-EOT
    resource_group_name  = "${azurerm_resource_group.tfstate.name}"
    storage_account_name = "${azurerm_storage_account.tfstate.name}"
    container_name       = "${azurerm_storage_container.tfstate.name}"
    key                  = "prod-3tier-webapp.tfstate"
  EOT
}
