variable "project_name" {
  description = "Short project identifier."
  type        = string
  default     = "secnet"
}

variable "environment" {
  description = "Environment name."
  type        = string
  default     = "prod"
}

variable "location" {
  description = "Azure region for secure network deployment."
  type        = string
  default     = "eastus2"
}

variable "vnet_address_space" {
  description = "CIDR block for the secure VNet."
  type        = list(string)
  default     = ["10.40.0.0/16"]
}

variable "bastion_subnet_cidr" {
  description = "CIDR for AzureBastionSubnet (minimum /26)."
  type        = string
  default     = "10.40.0.0/26"
}

variable "workload_subnet_cidr" {
  description = "CIDR for private VMs with no public IPs."
  type        = string
  default     = "10.40.1.0/24"
}

variable "private_endpoint_subnet_cidr" {
  description = "CIDR for Private Endpoints."
  type        = string
  default     = "10.40.2.0/24"
}

variable "bastion_sku" {
  description = "Azure Bastion SKU (Basic or Standard)."
  type        = string
  default     = "Standard"
}

variable "vm_size" {
  description = "SKU for the private Linux VM."
  type        = string
  default     = "Standard_B2s"
}

variable "admin_username" {
  description = "SSH admin username for the private VM."
  type        = string
  default     = "azureuser"
}

variable "admin_ssh_public_key" {
  description = "OpenSSH public key for Bastion access to the private VM."
  type        = string
}

variable "sql_admin_login" {
  description = "Azure SQL Server administrator login."
  type        = string
  default     = "sqladminuser"
}

variable "sql_admin_password" {
  description = "Azure SQL Server administrator password."
  type        = string
  sensitive   = true
}

variable "tags" {
  description = "Additional resource tags."
  type        = map(string)
  default     = {}
}
