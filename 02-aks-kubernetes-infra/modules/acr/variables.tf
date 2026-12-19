variable "resource_group_name" {
  description = "Name of the target Resource Group."
  type        = string
}

variable "location" {
  description = "Azure region for Azure Container Registry."
  type        = string
}

variable "acr_name" {
  description = "Globally unique alphanumeric name for the Azure Container Registry."
  type        = string

  validation {
    condition     = can(regex("^[a-zA-Z0-9]{5,50}$", var.acr_name))
    error_message = "acr_name must be 5 to 50 alphanumeric characters."
  }
}

variable "sku" {
  description = "ACR SKU tier (Basic, Standard, or Premium)."
  type        = string
  default     = "Standard"

  validation {
    condition     = contains(["Basic", "Standard", "Premium"], var.sku)
    error_message = "sku must be Basic, Standard, or Premium."
  }
}

variable "tags" {
  description = "Tags applied to ACR."
  type        = map(string)
  default     = {}
}
