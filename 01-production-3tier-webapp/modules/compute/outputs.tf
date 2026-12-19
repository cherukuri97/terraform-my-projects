output "vmss_id" {
  description = "ID of the application tier Virtual Machine Scale Set."
  value       = azurerm_linux_virtual_machine_scale_set.app.id
}

output "vmss_name" {
  description = "Name of the application tier Virtual Machine Scale Set."
  value       = azurerm_linux_virtual_machine_scale_set.app.name
}

output "vmss_identity_principal_id" {
  description = "Principal ID of the VMSS user-assigned managed identity."
  value       = azurerm_user_assigned_identity.vmss.principal_id
}
