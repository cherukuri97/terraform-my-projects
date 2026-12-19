variable "resource_group_name" {
  description = "Name of the target Resource Group."
  type        = string
}

variable "location" {
  description = "Azure region for VMSS resources."
  type        = string
}

variable "name_prefix" {
  description = "Naming prefix used for compute resources."
  type        = string
}

variable "subnet_id" {
  description = "ID of the private application subnet for VMSS NICs."
  type        = string
}

variable "appgw_backend_pool_id" {
  description = "ID of the Application Gateway backend address pool."
  type        = string
}

variable "vm_sku" {
  description = "Azure VM size for each VMSS instance."
  type        = string
  default     = "Standard_B2s"
}

variable "instance_count" {
  description = "Initial / default number of VMSS instances."
  type        = number
  default     = 2
}

variable "min_instances" {
  description = "Minimum VMSS instance count for autoscale."
  type        = number
  default     = 2
}

variable "max_instances" {
  description = "Maximum VMSS instance count for autoscale."
  type        = number
  default     = 6
}

variable "admin_username" {
  description = "Admin SSH username for VMSS Linux instances."
  type        = string
  default     = "azureuser"
}

variable "admin_ssh_public_key" {
  description = "SSH public key installed on VMSS instances."
  type        = string
}

variable "db_fqdn" {
  description = "Private FQDN of the PostgreSQL Flexible Server passed to the app tier."
  type        = string
}

variable "tags" {
  description = "Tags applied to compute resources."
  type        = map(string)
  default     = {}
}
