output "resource_group_name" {
  description = "Resource group containing the secure network architecture."
  value       = azurerm_resource_group.this.name
}

output "bastion_name" {
  description = "Azure Bastion host name for secure browser/tunnel SSH access."
  value       = module.secure_network.bastion_name
}

output "private_vm_ip" {
  description = "Private IP address of the VM (zero public IP)."
  value       = module.private_compute.private_vm_ip
}

output "nat_gateway_public_ip" {
  description = "Outbound NAT Gateway static IP."
  value       = module.secure_network.nat_gateway_public_ip
}

output "sql_server_fqdn" {
  description = "Azure SQL Server FQDN resolving to its Private Endpoint IP."
  value       = module.private_paas.sql_server_fqdn
}

output "sql_private_endpoint_ip" {
  description = "Private IP of the Azure SQL Private Endpoint."
  value       = module.private_paas.sql_private_endpoint_ip
}

output "blob_private_endpoint_ip" {
  description = "Private IP of the Blob Storage Private Endpoint."
  value       = module.private_paas.blob_private_endpoint_ip
}
