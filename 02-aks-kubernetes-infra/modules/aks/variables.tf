variable "resource_group_id" {
  description = "Resource ID of the target Resource Group (for AGIC Reader role)."
  type        = string
}

variable "resource_group_name" {
  description = "Name of the target Resource Group."
  type        = string
}

variable "location" {
  description = "Azure region for the AKS cluster."
  type        = string
}

variable "name_prefix" {
  description = "Naming prefix used for AKS resources."
  type        = string
}

variable "kubernetes_version" {
  description = "Kubernetes control plane version (null uses Azure default supported version)."
  type        = string
  default     = null
}

variable "sku_tier" {
  description = "AKS SKU tier (Free or Standard for Uptime SLA)."
  type        = string
  default     = "Standard"
}

variable "vnet_id" {
  description = "ID of the Virtual Network for Network Contributor RBAC."
  type        = string
}

variable "system_subnet_id" {
  description = "Subnet ID for the AKS system node pool."
  type        = string
}

variable "user_subnet_id" {
  description = "Subnet ID for the AKS user node pool."
  type        = string
}

variable "service_cidr" {
  description = "CIDR used for Kubernetes ClusterIP services (must not overlap VNet)."
  type        = string
  default     = "10.240.0.0/16"
}

variable "dns_service_ip" {
  description = "IP address within service_cidr for CoreDNS."
  type        = string
  default     = "10.240.0.10"
}

variable "system_node_vm_size" {
  description = "VM size for system node pool."
  type        = string
  default     = "Standard_D2s_v3"
}

variable "system_node_min_count" {
  description = "Minimum nodes in the system pool."
  type        = number
  default     = 2
}

variable "system_node_max_count" {
  description = "Maximum nodes in the system pool."
  type        = number
  default     = 4
}

variable "user_node_vm_size" {
  description = "VM size for user workload node pool."
  type        = string
  default     = "Standard_D4s_v3"
}

variable "user_node_min_count" {
  description = "Minimum nodes in the user pool."
  type        = number
  default     = 2
}

variable "user_node_max_count" {
  description = "Maximum nodes in the user pool."
  type        = number
  default     = 8
}

variable "admin_group_object_ids" {
  description = "Entra ID (Azure AD) Group Object IDs granted AKS cluster admin privileges."
  type        = list(string)
  default     = []
}

variable "acr_id" {
  description = "Resource ID of the Azure Container Registry for AcrPull RBAC."
  type        = string
}

variable "log_analytics_workspace_id" {
  description = "Resource ID of the Log Analytics Workspace for Container Insights."
  type        = string
}

variable "enable_agic" {
  description = "Enable Application Gateway Ingress Controller (AGIC) add-on."
  type        = bool
  default     = true
}

variable "appgw_id" {
  description = "Resource ID of the Application Gateway used by AGIC."
  type        = string
  default     = null
}

variable "tags" {
  description = "Tags applied to AKS resources."
  type        = map(string)
  default     = {}
}
