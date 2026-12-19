output "resource_group_name" {
  description = "Resource group containing the 3-tier web application."
  value       = azurerm_resource_group.this.name
}

output "app_gateway_public_ip" {
  description = "Public IP address to access the web application."
  value       = module.app_gateway.public_ip_address
}

output "nat_gateway_public_ip" {
  description = "Outbound static public IP used by private VMSS instances."
  value       = module.network.nat_gateway_public_ip
}

output "vmss_name" {
  description = "Name of the application tier VM Scale Set."
  value       = module.compute.vmss_name
}

output "postgres_private_fqdn" {
  description = "Private DNS FQDN of the PostgreSQL Flexible Server."
  value       = module.database.postgres_fqdn
}
