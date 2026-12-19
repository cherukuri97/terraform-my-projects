variable "resource_group_name" {
  description = "Name of the Resource Group for this environment."
  type        = string
}

variable "location" {
  description = "Azure region for deployment."
  type        = string
}

variable "name_prefix" {
  description = "Environment-scoped naming prefix."
  type        = string
}

variable "environment" {
  description = "Target environment name (dev, test, prod)."
  type        = string
}

variable "app_service_sku" {
  description = "App Service Plan SKU (e.g., B1 for dev, S1 for test, P1v3 for prod)."
  type        = string
}

variable "app_worker_count" {
  description = "Number of App Service Plan worker instances."
  type        = number
}

variable "zone_balancing_enabled" {
  description = "Enable availability zone balancing (recommended true for prod)."
  type        = bool
  default     = false
}

variable "storage_replication_type" {
  description = "Storage Account replication type (LRS, ZRS, GRS)."
  type        = string
}

variable "log_retention_days" {
  description = "Log Analytics retention period in days."
  type        = number
}

variable "tags" {
  description = "Resource tags."
  type        = map(string)
  default     = {}
}
