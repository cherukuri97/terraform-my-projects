variable "resource_group_name" {
  description = "Name of the target Resource Group."
  type        = string
}

variable "location" {
  description = "Azure region for secure network resources."
  type        = string
}

variable "name_prefix" {
  description = "Naming prefix used for network resources."
  type        = string
}

variable "vnet_address_space" {
  description = "CIDR block for the secure VNet."
  type        = list(string)
}

variable "bastion_subnet_cidr" {
  description = "CIDR for AzureBastionSubnet (minimum /26)."
  type        = string
}

variable "workload_subnet_cidr" {
  description = "CIDR for private VMs with no public IPs."
  type        = string
}

variable "private_endpoint_subnet_cidr" {
  description = "CIDR for Private Endpoints (SQL and Storage)."
  type        = string
}

variable "bastion_sku" {
  description = "Azure Bastion SKU (Basic or Standard)."
  type        = string
  default     = "Standard"
}

variable "tags" {
  description = "Tags applied to network resources."
  type        = map(string)
  default     = {}
}
