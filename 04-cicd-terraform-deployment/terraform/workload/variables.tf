variable "environment" {
  description = "Target deployment environment."
  type        = string
  default     = "prod"
}

variable "location" {
  description = "Azure region for workload resources."
  type        = string
  default     = "eastus2"
}
