output "vnet_id" {
  description = "ID of the AKS Virtual Network."
  value       = azurerm_virtual_network.this.id
}

output "system_subnet_id" {
  description = "ID of the AKS system node pool subnet."
  value       = azurerm_subnet.aks_system.id
}

output "user_subnet_id" {
  description = "ID of the AKS user node pool subnet."
  value       = azurerm_subnet.aks_user.id
}

output "appgw_subnet_id" {
  description = "ID of the Application Gateway subnet."
  value       = azurerm_subnet.appgw.id
}

output "appgw_id" {
  description = "ID of the Application Gateway managed by AGIC."
  value       = azurerm_application_gateway.agic.id
}

output "appgw_public_ip" {
  description = "Public IP address of the AGIC Application Gateway."
  value       = azurerm_public_ip.appgw.ip_address
}
