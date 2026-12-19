output "resource_group_name" {
  description = "Resource group containing the AKS infrastructure."
  value       = azurerm_resource_group.this.name
}

output "aks_cluster_name" {
  description = "Name of the AKS cluster."
  value       = module.aks.aks_name
}

output "acr_login_server" {
  description = "Login server for pushing container images to ACR."
  value       = module.acr.acr_login_server
}

output "agic_public_ip" {
  description = "Public IP address of the Application Gateway Ingress Controller."
  value       = module.network.appgw_public_ip
}

output "log_analytics_workspace_id" {
  description = "Resource ID of the Container Insights Log Analytics Workspace."
  value       = module.monitoring.log_analytics_workspace_id
}

output "oidc_issuer_url" {
  description = "AKS OIDC Issuer URL for Workload Identity federation."
  value       = module.aks.oidc_issuer_url
}

output "get_credentials_command" {
  description = "Azure CLI command to configure kubectl for this AKS cluster."
  value       = "az aks get-credentials --resource-group ${azurerm_resource_group.this.name} --name ${module.aks.aks_name}"
}
