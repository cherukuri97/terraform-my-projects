output "private_vm_id" {
  description = "Resource ID of the private Linux VM."
  value       = azurerm_linux_virtual_machine.private.id
}

output "private_vm_ip" {
  description = "Private IP address of the Linux VM (no public IP)."
  value       = azurerm_network_interface.vm.private_ip_address
}

output "vm_identity_principal_id" {
  description = "Principal ID of the VM user-assigned managed identity."
  value       = azurerm_user_assigned_identity.vm.principal_id
}
