output "effective_environment" {
  description = "Resolved environment name (from workspace or var.environment)."
  value       = local.effective_env
}

output "resource_group_name" {
  description = "Resource group name for this environment."
  value       = module.app_stack.resource_group_name
}

output "web_app_url" {
  description = "HTTPS endpoint of the deployed Web App."
  value       = module.app_stack.web_app_url
}

output "service_plan_sku" {
  description = "Active App Service Plan SKU."
  value       = module.app_stack.service_plan_sku
}

output "storage_account_name" {
  description = "Storage account created for this environment."
  value       = module.app_stack.storage_account_name
}
