output "vnet_id" {
  description = "ID of the secure Virtual Network."
  value       = azurerm_virtual_network.this.id
}

output "workload_subnet_id" {
  description = "ID of the private VM workload subnet."
  value       = azurerm_subnet.workload.id
}

output "private_endpoint_subnet_id" {
  description = "ID of the Private Endpoints subnet."
  value       = azurerm_subnet.private_endpoints.id
}

output "bastion_name" {
  description = "Name of the Azure Bastion Host."
  value       = azurerm_bastion_host.this.name
}

output "nat_gateway_public_ip" {
  description = "Outbound static IP of the NAT Gateway."
  value       = azurerm_public_ip.nat.ip_address
}
