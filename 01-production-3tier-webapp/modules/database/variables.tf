variable "resource_group_name" {
  description = "Name of the target Resource Group."
  type        = string
}

variable "location" {
  description = "Azure region for PostgreSQL Flexible Server."
  type        = string
}

variable "name_prefix" {
  description = "Naming prefix used for database resources."
  type        = string
}

variable "vnet_id" {
  description = "ID of the Virtual Network linked to the Private DNS Zone."
  type        = string
}

variable "db_subnet_id" {
  description = "ID of the delegated private subnet for PostgreSQL Flexible Server."
  type        = string
}

variable "sku_name" {
  description = "PostgreSQL Flexible Server SKU (e.g., B_Standard_B1ms for dev/study, GP_Standard_D2s_v3 for prod)."
  type        = string
  default     = "GP_Standard_D2s_v3"
}

variable "postgres_version" {
  description = "PostgreSQL major engine version."
  type        = string
  default     = "16"
}

variable "storage_mb" {
  description = "Allocated storage in MB (32768 = 32 GB)."
  type        = number
  default     = 32768
}

variable "administrator_login" {
  description = "PostgreSQL administrator username."
  type        = string
  default     = "pgadmin"
}

variable "administrator_password" {
  description = "PostgreSQL administrator password."
  type        = string
  sensitive   = true
}

variable "database_name" {
  description = "Initial application database name."
  type        = string
  default     = "appdb"
}

variable "enable_high_availability" {
  description = "Enable Zone-Redundant high availability (requires General Purpose or Memory Optimized SKU)."
  type        = bool
  default     = false
}

variable "tags" {
  description = "Tags applied to database resources."
  type        = map(string)
  default     = {}
}
