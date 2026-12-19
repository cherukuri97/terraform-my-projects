project_name             = "orders"
environment              = "prod"
location                 = "eastus2"
app_service_sku          = "P1v3"
app_worker_count         = 3
zone_balancing_enabled   = true
storage_replication_type = "GRS"
log_retention_days       = 90

tags = {
  CostCenter = "Production-Ops"
  Tier       = "Critical"
}
