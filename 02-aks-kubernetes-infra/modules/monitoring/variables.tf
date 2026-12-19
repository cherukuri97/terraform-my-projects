variable "resource_group_name" {
  description = "Name of the target Resource Group."
  type        = string
}

variable "location" {
  description = "Azure region for Log Analytics Workspace."
  type        = string
}

variable "name_prefix" {
  description = "Naming prefix used for monitoring resources."
  type        = string
}

variable "retention_in_days" {
  description = "Log Analytics retention period in days (30-730)."
  type        = number
  default     = 30
}

variable "tags" {
  description = "Tags applied to monitoring resources."
  type        = map(string)
  default     = {}
}
