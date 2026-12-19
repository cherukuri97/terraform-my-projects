output "application_gateway_id" {
  description = "ID of the Application Gateway."
  value       = azurerm_application_gateway.this.id
}

output "application_gateway_name" {
  description = "Name of the Application Gateway."
  value       = azurerm_application_gateway.this.name
}

output "backend_address_pool_id" {
  description = "ID of the Application Gateway backend pool bound to the VMSS."
  value       = one(azurerm_application_gateway.this.backend_address_pool).id
}

output "public_ip_address" {
  description = "Public IP address of the Application Gateway."
  value       = azurerm_public_ip.appgw.ip_address
}
