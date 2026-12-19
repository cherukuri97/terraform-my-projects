variable "project_name" {
  description = "Short project identifier used in resource names."
  type        = string
  default     = "webapp"
}

variable "environment" {
  description = "Deployment environment (e.g., dev, test, prod)."
  type        = string
  default     = "prod"
}

variable "location" {
  description = "Azure region for all workload resources."
  type        = string
  default     = "eastus2"
}

variable "vnet_address_space" {
  description = "CIDR block for the 3-tier VNet."
  type        = list(string)
  default     = ["10.10.0.0/16"]
}

variable "appgw_subnet_cidr" {
  description = "CIDR for Tier 1 Application Gateway subnet."
  type        = string
  default     = "10.10.1.0/24"
}

variable "app_subnet_cidr" {
  description = "CIDR for Tier 2 private VMSS subnet."
  type        = string
  default     = "10.10.2.0/24"
}

variable "db_subnet_cidr" {
  description = "CIDR for Tier 3 private delegated PostgreSQL subnet."
  type        = string
  default     = "10.10.3.0/24"
}

variable "appgw_sku" {
  description = "Application Gateway v2 SKU (Standard_v2 or WAF_v2)."
  type        = string
  default     = "Standard_v2"
}

variable "vmss_sku" {
  description = "VM size for application tier instances."
  type        = string
  default     = "Standard_B2s"
}

variable "vmss_instance_count" {
  description = "Initial VMSS instance count."
  type        = number
  default     = 2
}

variable "vmss_min_instances" {
  description = "Minimum VMSS autoscale instance count."
  type        = number
  default     = 2
}

variable "vmss_max_instances" {
  description = "Maximum VMSS autoscale instance count."
  type        = number
  default     = 6
}

variable "admin_username" {
  description = "SSH admin username for VMSS nodes."
  type        = string
  default     = "azureuser"
}

variable "admin_ssh_public_key" {
  description = "OpenSSH public key for VMSS nodes."
  type        = string
}

variable "postgres_sku" {
  description = "PostgreSQL Flexible Server SKU."
  type        = string
  default     = "GP_Standard_D2s_v3"
}

variable "postgres_admin_login" {
  description = "PostgreSQL administrator username."
  type        = string
  default     = "pgadmin"
}

variable "postgres_admin_password" {
  description = "PostgreSQL administrator password (min 8 chars, mixed complexity)."
  type        = string
  sensitive   = true
}

variable "postgres_enable_ha" {
  description = "Enable Zone-Redundant high availability for PostgreSQL."
  type        = bool
  default     = false
}

variable "tags" {
  description = "Additional tags merged with common project tags."
  type        = map(string)
  default     = {}
}
