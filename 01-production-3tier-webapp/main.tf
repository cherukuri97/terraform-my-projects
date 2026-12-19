resource "random_string" "unique" {
  length  = 6
  upper   = false
  special = false
}

resource "azurerm_resource_group" "this" {
  name     = "rg-${local.name_prefix}"
  location = var.location
  tags     = local.common_tags
}

module "network" {
  source = "./modules/network"

  resource_group_name = azurerm_resource_group.this.name
  location            = azurerm_resource_group.this.location
  name_prefix         = local.name_prefix
  vnet_address_space  = var.vnet_address_space
  appgw_subnet_cidr   = var.appgw_subnet_cidr
  app_subnet_cidr     = var.app_subnet_cidr
  db_subnet_cidr      = var.db_subnet_cidr
  tags                = local.common_tags
}

module "app_gateway" {
  source = "./modules/app_gateway"

  resource_group_name = azurerm_resource_group.this.name
  location            = azurerm_resource_group.this.location
  name_prefix         = local.name_prefix
  subnet_id           = module.network.appgw_subnet_id
  sku_name            = var.appgw_sku
  tags                = local.common_tags
}

module "database" {
  source = "./modules/database"

  resource_group_name      = azurerm_resource_group.this.name
  location                 = azurerm_resource_group.this.location
  name_prefix              = "${local.name_prefix}-${random_string.unique.result}"
  vnet_id                  = module.network.vnet_id
  db_subnet_id             = module.network.db_subnet_id
  sku_name                 = var.postgres_sku
  administrator_login      = var.postgres_admin_login
  administrator_password   = var.postgres_admin_password
  enable_high_availability = var.postgres_enable_ha
  tags                     = local.common_tags
}

module "compute" {
  source = "./modules/compute"

  resource_group_name   = azurerm_resource_group.this.name
  location              = azurerm_resource_group.this.location
  name_prefix           = local.name_prefix
  subnet_id             = module.network.app_subnet_id
  appgw_backend_pool_id = module.app_gateway.backend_address_pool_id
  vm_sku                = var.vmss_sku
  instance_count        = var.vmss_instance_count
  min_instances         = var.vmss_min_instances
  max_instances         = var.vmss_max_instances
  admin_username        = var.admin_username
  admin_ssh_public_key  = var.admin_ssh_public_key
  db_fqdn               = module.database.postgres_fqdn
  tags                  = local.common_tags
}
