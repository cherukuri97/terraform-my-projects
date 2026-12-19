output "vnet_id" {
  description = "ID of the Virtual Network."
  value       = azurerm_virtual_network.this.id
}

output "vnet_name" {
  description = "Name of the Virtual Network."
  value       = azurerm_virtual_network.this.name
}

output "appgw_subnet_id" {
  description = "ID of the Application Gateway subnet."
  value       = azurerm_subnet.appgw.id
}

output "app_subnet_id" {
  description = "ID of the private application VMSS subnet."
  value       = azurerm_subnet.app.id
}

output "db_subnet_id" {
  description = "ID of the private delegated PostgreSQL subnet."
  value       = azurerm_subnet.db.id
}

output "nat_gateway_public_ip" {
  description = "Outbound static public IP of the NAT Gateway."
  value       = azurerm_public_ip.nat.ip_address
}
