variable "location" {
  description = "Azure region for the Terraform remote state storage resources."
  type        = string
  default     = "eastus2"
}

variable "resource_group_name" {
  description = "Name of the Resource Group that holds the remote state Storage Account."
  type        = string
  default     = "rg-tfstate-prod"
}

variable "storage_account_prefix" {
  description = "Lowercase alphanumeric prefix (3-16 chars) for the globally unique Storage Account name."
  type        = string
  default     = "sttfstate"

  validation {
    condition     = can(regex("^[a-z0-9]{3,16}$", var.storage_account_prefix))
    error_message = "storage_account_prefix must be 3 to 16 lowercase alphanumeric characters."
  }
}

variable "container_name" {
  description = "Blob container name used to store Terraform state files."
  type        = string
  default     = "tfstate"
}

variable "tags" {
  description = "Resource tags applied to all remote-state bootstrap resources."
  type        = map(string)
  default = {
    ManagedBy = "Terraform"
    Purpose   = "RemoteState"
  }
}
