# User-Assigned Managed Identity for the AKS Control Plane
resource "azurerm_user_assigned_identity" "aks_cp" {
  name                = "id-aks-cp-${var.name_prefix}"
  location            = var.location
  resource_group_name = var.resource_group_name
  tags                = var.tags
}

# Allow AKS control plane identity to manage Azure CNI IPs, routes, and LBs in the VNet
resource "azurerm_role_assignment" "aks_vnet_network_contributor" {
  scope                = var.vnet_id
  role_definition_name = "Network Contributor"
  principal_id         = azurerm_user_assigned_identity.aks_cp.principal_id
}

resource "azurerm_kubernetes_cluster" "this" {
  name                              = "aks-${var.name_prefix}"
  location                          = var.location
  resource_group_name               = var.resource_group_name
  dns_prefix                        = "aks-${var.name_prefix}"
  kubernetes_version                = var.kubernetes_version
  sku_tier                          = var.sku_tier
  role_based_access_control_enabled = true
  azure_policy_enabled              = true
  oidc_issuer_enabled               = true
  workload_identity_enabled         = true
  tags                              = var.tags

  identity {
    type         = "UserAssigned"
    identity_ids = [azurerm_user_assigned_identity.aks_cp.id]
  }

  # System node pool: dedicated to CoreDNS, metrics-server, and system add-ons
  default_node_pool {
    name                         = "system"
    vm_size                      = var.system_node_vm_size
    vnet_subnet_id               = var.system_subnet_id
    only_critical_addons_enabled = true
    enable_auto_scaling          = true
    min_count                    = var.system_node_min_count
    max_count                    = var.system_node_max_count
    os_disk_size_gb              = 64
    os_disk_type                 = "Managed"
    zones                        = ["1", "2", "3"]
    temporary_name_for_rotation  = "systemtmp"
  }

  # Azure CNI networking: every pod receives a routable VNet IP address
  network_profile {
    network_plugin    = "azure"
    network_policy    = "azure"
    load_balancer_sku = "standard"
    service_cidr      = var.service_cidr
    dns_service_ip    = var.dns_service_ip
  }

  # Microsoft Entra ID + Azure RBAC for Kubernetes authorization
  azure_active_directory_role_based_access_control {
    managed                = true
    azure_rbac_enabled     = true
    admin_group_object_ids = var.admin_group_object_ids
  }

  # Azure Monitor Container Insights + Managed Prometheus
  oms_agent {
    log_analytics_workspace_id      = var.log_analytics_workspace_id
    msi_auth_for_monitoring_enabled = true
  }

  monitor_metrics {}

  # Application Gateway Ingress Controller (AGIC)
  dynamic "ingress_application_gateway" {
    for_each = var.enable_agic && var.appgw_id != null ? [1] : []
    content {
      gateway_id = var.appgw_id
    }
  }

  depends_on = [azurerm_role_assignment.aks_vnet_network_contributor]
}

# User workload node pool: runs application pods isolated from system pods
resource "azurerm_kubernetes_cluster_node_pool" "user" {
  name                  = "user"
  kubernetes_cluster_id = azurerm_kubernetes_cluster.this.id
  mode                  = "User"
  vm_size               = var.user_node_vm_size
  vnet_subnet_id        = var.user_subnet_id
  enable_auto_scaling   = true
  min_count             = var.user_node_min_count
  max_count             = var.user_node_max_count
  os_disk_size_gb       = 100
  os_disk_type          = "Managed"
  zones                 = ["1", "2", "3"]
  tags                  = var.tags

  node_labels = {
    "workload" = "general"
  }
}

# Grant AKS kubelet identity passwordless pull access to ACR
resource "azurerm_role_assignment" "acr_pull" {
  scope                = var.acr_id
  role_definition_name = "AcrPull"
  principal_id         = azurerm_kubernetes_cluster.this.kubelet_identity[0].object_id
}

# Grant AGIC managed identity Contributor on the Application Gateway and Reader on the RG
resource "azurerm_role_assignment" "agic_appgw_contributor" {
  count = var.enable_agic && var.appgw_id != null ? 1 : 0

  scope                = var.appgw_id
  role_definition_name = "Contributor"
  principal_id         = azurerm_kubernetes_cluster.this.ingress_application_gateway[0].ingress_application_gateway_identity[0].object_id
}

resource "azurerm_role_assignment" "agic_rg_reader" {
  count = var.enable_agic && var.appgw_id != null ? 1 : 0

  scope                = var.resource_group_id
  role_definition_name = "Reader"
  principal_id         = azurerm_kubernetes_cluster.this.ingress_application_gateway[0].ingress_application_gateway_identity[0].object_id
}

# Send AKS control plane logs and metrics to Log Analytics
resource "azurerm_monitor_diagnostic_setting" "aks" {
  name                       = "diag-aks-${var.name_prefix}"
  target_resource_id         = azurerm_kubernetes_cluster.this.id
  log_analytics_workspace_id = var.log_analytics_workspace_id

  enabled_log {
    category = "kube-apiserver"
  }

  enabled_log {
    category = "kube-controller-manager"
  }

  enabled_log {
    category = "kube-scheduler"
  }

  enabled_log {
    category = "kube-audit-admin"
  }

  enabled_log {
    category = "cluster-autoscaler"
  }

  metric {
    category = "AllMetrics"
  }
}
