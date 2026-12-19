variable "resource_group_name" {
  description = "Name of the target Resource Group."
  type        = string
}

variable "location" {
  description = "Azure region for AKS networking."
  type        = string
}

variable "name_prefix" {
  description = "Naming prefix used for network resources."
  type        = string
}

variable "vnet_address_space" {
  description = "CIDR block for the AKS Virtual Network."
  type        = list(string)
}

variable "system_subnet_cidr" {
  description = "CIDR for the AKS system node pool subnet (sized for Azure CNI)."
  type        = string
}

variable "user_subnet_cidr" {
  description = "CIDR for the AKS user node pool subnet (sized for Azure CNI)."
  type        = string
}

variable "appgw_subnet_cidr" {
  description = "CIDR for the Application Gateway Ingress Controller (AGIC) subnet."
  type        = string
}

variable "tags" {
  description = "Tags applied to network resources."
  type        = map(string)
  default     = {}
}
