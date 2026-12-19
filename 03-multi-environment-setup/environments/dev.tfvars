project_name             = "orders"
environment              = "dev"
location                 = "eastus2"
app_service_sku          = "B1"
app_worker_count         = 1
zone_balancing_enabled   = false
storage_replication_type = "LRS"
log_retention_days       = 30

tags = {
  CostCenter = "Engineering-Dev"
  Tier       = "NonProd"
}
