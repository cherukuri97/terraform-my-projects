variable "resource_group_name" {
  description = "Name of the target Resource Group."
  type        = string
}

variable "location" {
  description = "Azure region for all networking resources."
  type        = string
}

variable "name_prefix" {
  description = "Naming prefix used for all network resources."
  type        = string
}

variable "vnet_address_space" {
  description = "CIDR block for the Virtual Network."
  type        = list(string)
}

variable "appgw_subnet_cidr" {
  description = "CIDR block for the public-facing Application Gateway subnet."
  type        = string
}

variable "app_subnet_cidr" {
  description = "CIDR block for the private application (VMSS) subnet."
  type        = string
}

variable "db_subnet_cidr" {
  description = "CIDR block for the private delegated PostgreSQL subnet."
  type        = string
}

variable "app_port" {
  description = "Port on which the application tier listens."
  type        = number
  default     = 80
}

variable "tags" {
  description = "Tags applied to all network resources."
  type        = map(string)
  default     = {}
}
