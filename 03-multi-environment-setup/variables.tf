variable "project_name" {
  description = "Short project identifier."
  type        = string
  default     = "orders"
}

variable "environment" {
  description = "Environment identifier (overridden automatically if using a non-default Terraform workspace)."
  type        = string
  default     = "dev"

  validation {
    condition     = contains(["dev", "test", "prod"], var.environment)
    error_message = "environment must be dev, test, or prod."
  }
}

variable "location" {
  description = "Azure region for this environment."
  type        = string
  default     = "eastus2"
}

variable "app_service_sku" {
  description = "App Service Plan SKU driving compute tier and cost."
  type        = string
}

variable "app_worker_count" {
  description = "Number of App Service worker instances."
  type        = number
}

variable "zone_balancing_enabled" {
  description = "Distribute App Service workers across Availability Zones."
  type        = bool
  default     = false
}

variable "storage_replication_type" {
  description = "Storage Account redundancy (LRS, ZRS, or GRS)."
  type        = string
}

variable "log_retention_days" {
  description = "Log Analytics retention period in days."
  type        = number
}

variable "tags" {
  description = "Additional environment tags."
  type        = map(string)
  default     = {}
}
