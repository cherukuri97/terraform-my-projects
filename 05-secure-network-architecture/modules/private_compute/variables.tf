variable "resource_group_name" {
  description = "Name of the target Resource Group."
  type        = string
}

variable "location" {
  description = "Azure region for the private VM."
  type        = string
}

variable "name_prefix" {
  description = "Naming prefix used for compute resources."
  type        = string
}

variable "workload_subnet_id" {
  description = "ID of the private workload subnet."
  type        = string
}

variable "vm_size" {
  description = "Azure VM SKU."
  type        = string
  default     = "Standard_B2s"
}

variable "admin_username" {
  description = "Admin SSH username."
  type        = string
  default     = "azureuser"
}

variable "admin_ssh_public_key" {
  description = "SSH public key for Bastion access."
  type        = string
}

variable "tags" {
  description = "Tags applied to compute resources."
  type        = map(string)
  default     = {}
}
