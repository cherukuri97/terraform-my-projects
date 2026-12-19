variable "project_name" {
  description = "Short project identifier used in AKS resource names."
  type        = string
  default     = "platform"
}

variable "environment" {
  description = "Deployment environment (e.g., dev, test, prod)."
  type        = string
  default     = "prod"
}

variable "location" {
  description = "Azure region for AKS and supporting services."
  type        = string
  default     = "eastus2"
}

variable "vnet_address_space" {
  description = "CIDR block for the AKS Virtual Network."
  type        = list(string)
  default     = ["10.20.0.0/16"]
}

variable "system_subnet_cidr" {
  description = "CIDR for AKS system node pool subnet."
  type        = string
  default     = "10.20.0.0/22"
}

variable "user_subnet_cidr" {
  description = "CIDR for AKS user node pool subnet."
  type        = string
  default     = "10.20.4.0/22"
}

variable "appgw_subnet_cidr" {
  description = "CIDR for the AGIC Application Gateway subnet."
  type        = string
  default     = "10.20.8.0/24"
}

variable "kubernetes_version" {
  description = "AKS Kubernetes control plane version (null selects Azure default)."
  type        = string
  default     = null
}

variable "aks_sku_tier" {
  description = "AKS SKU tier (Free or Standard)."
  type        = string
  default     = "Standard"
}

variable "system_node_vm_size" {
  description = "VM size for system node pool."
  type        = string
  default     = "Standard_D2s_v3"
}

variable "user_node_vm_size" {
  description = "VM size for user workload node pool."
  type        = string
  default     = "Standard_D4s_v3"
}

variable "admin_group_object_ids" {
  description = "Microsoft Entra ID group object IDs granted cluster-admin via Azure RBAC."
  type        = list(string)
  default     = []
}

variable "acr_sku" {
  description = "Azure Container Registry SKU (Basic, Standard, or Premium)."
  type        = string
  default     = "Standard"
}

variable "enable_agic" {
  description = "Enable Application Gateway Ingress Controller add-on."
  type        = bool
  default     = true
}

variable "tags" {
  description = "Additional resource tags."
  type        = map(string)
  default     = {}
}
