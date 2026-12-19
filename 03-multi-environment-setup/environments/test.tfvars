project_name             = "orders"
environment              = "test"
location                 = "eastus2"
app_service_sku          = "S1"
app_worker_count         = 2
zone_balancing_enabled   = false
storage_replication_type = "ZRS"
log_retention_days       = 60

tags = {
  CostCenter = "QA-Testing"
  Tier       = "PreProd"
}
