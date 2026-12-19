resource "random_string" "acr_suffix" {
  length  = 6
  upper   = false
  special = false
}

resource "azurerm_resource_group" "this" {
  name     = "rg-aks-${local.name_prefix}"
  location = var.location
  tags     = local.common_tags
}

module "network" {
  source = "./modules/network"

  resource_group_name = azurerm_resource_group.this.name
  location            = azurerm_resource_group.this.location
  name_prefix         = local.name_prefix
  vnet_address_space  = var.vnet_address_space
  system_subnet_cidr  = var.system_subnet_cidr
  user_subnet_cidr    = var.user_subnet_cidr
  appgw_subnet_cidr   = var.appgw_subnet_cidr
  tags                = local.common_tags
}

module "acr" {
  source = "./modules/acr"

  resource_group_name = azurerm_resource_group.this.name
  location            = azurerm_resource_group.this.location
  acr_name            = replace("acr${var.project_name}${var.environment}${random_string.acr_suffix.result}", "/[^a-zA-Z0-9]/", "")
  sku                 = var.acr_sku
  tags                = local.common_tags
}

module "monitoring" {
  source = "./modules/monitoring"

  resource_group_name = azurerm_resource_group.this.name
  location            = azurerm_resource_group.this.location
  name_prefix         = local.name_prefix
  tags                = local.common_tags
}

module "aks" {
  source = "./modules/aks"

  resource_group_id          = azurerm_resource_group.this.id
  resource_group_name        = azurerm_resource_group.this.name
  location                   = azurerm_resource_group.this.location
  name_prefix                = local.name_prefix
  kubernetes_version         = var.kubernetes_version
  sku_tier                   = var.aks_sku_tier
  vnet_id                    = module.network.vnet_id
  system_subnet_id           = module.network.system_subnet_id
  user_subnet_id             = module.network.user_subnet_id
  system_node_vm_size        = var.system_node_vm_size
  user_node_vm_size          = var.user_node_vm_size
  admin_group_object_ids     = var.admin_group_object_ids
  acr_id                     = module.acr.acr_id
  log_analytics_workspace_id = module.monitoring.log_analytics_workspace_id
  enable_agic                = var.enable_agic
  appgw_id                   = module.network.appgw_id
  tags                       = local.common_tags
}
