variable "resource_group_name" {
  description = "Name of the target Resource Group."
  type        = string
}

variable "location" {
  description = "Azure region for the Application Gateway."
  type        = string
}

variable "name_prefix" {
  description = "Naming prefix used for Application Gateway resources."
  type        = string
}

variable "subnet_id" {
  description = "ID of the dedicated Application Gateway subnet."
  type        = string
}

variable "sku_name" {
  description = "SKU name for Application Gateway v2 (Standard_v2 or WAF_v2)."
  type        = string
  default     = "Standard_v2"

  validation {
    condition     = contains(["Standard_v2", "WAF_v2"], var.sku_name)
    error_message = "sku_name must be Standard_v2 or WAF_v2."
  }
}

variable "min_capacity" {
  description = "Minimum autoscale capacity units for Application Gateway v2."
  type        = number
  default     = 1
}

variable "max_capacity" {
  description = "Maximum autoscale capacity units for Application Gateway v2."
  type        = number
  default     = 4
}

variable "backend_port" {
  description = "Port on which the backend VMSS instances serve traffic."
  type        = number
  default     = 80
}

variable "health_probe_path" {
  description = "HTTP path probed by Application Gateway to check VMSS health."
  type        = string
  default     = "/health"
}

variable "tags" {
  description = "Tags applied to Application Gateway resources."
  type        = map(string)
  default     = {}
}
