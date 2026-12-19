variable "resource_group_name" {
  description = "Name of the target Resource Group."
  type        = string
}

variable "location" {
  description = "Azure region for Private Endpoints and PaaS services."
  type        = string
}

variable "name_prefix" {
  description = "Naming prefix used for PaaS and Private Endpoint resources."
  type        = string
}

variable "vnet_id" {
  description = "ID of the VNet linked to Private DNS Zones."
  type        = string
}

variable "private_endpoint_subnet_id" {
  description = "ID of the Private Endpoints subnet."
  type        = string
}

variable "sql_admin_login" {
  description = "Azure SQL Server administrator username."
  type        = string
  default     = "sqladminuser"
}

variable "sql_admin_password" {
  description = "Azure SQL Server administrator password."
  type        = string
  sensitive   = true
}

variable "vm_identity_principal_id" {
  description = "Principal ID of the private VM managed identity granted Storage Blob access."
  type        = string
}

variable "tags" {
  description = "Tags applied to PaaS and Private Endpoint resources."
  type        = map(string)
  default     = {}
}
