module "app_stack" {
  source = "./modules/app_stack"

  resource_group_name      = "rg-${local.name_prefix}"
  location                 = var.location
  name_prefix              = local.name_prefix
  environment              = local.effective_env
  app_service_sku          = var.app_service_sku
  app_worker_count         = var.app_worker_count
  zone_balancing_enabled   = var.zone_balancing_enabled
  storage_replication_type = var.storage_replication_type
  log_retention_days       = var.log_retention_days
  tags                     = local.common_tags
}
