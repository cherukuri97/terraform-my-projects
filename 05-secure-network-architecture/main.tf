resource "azurerm_resource_group" "this" {
  name     = "rg-${local.name_prefix}"
  location = var.location
  tags     = local.common_tags
}

module "secure_network" {
  source = "./modules/secure_network"

  resource_group_name          = azurerm_resource_group.this.name
  location                     = azurerm_resource_group.this.location
  name_prefix                  = local.name_prefix
  vnet_address_space           = var.vnet_address_space
  bastion_subnet_cidr          = var.bastion_subnet_cidr
  workload_subnet_cidr         = var.workload_subnet_cidr
  private_endpoint_subnet_cidr = var.private_endpoint_subnet_cidr
  bastion_sku                  = var.bastion_sku
  tags                         = local.common_tags
}

module "private_compute" {
  source = "./modules/private_compute"

  resource_group_name  = azurerm_resource_group.this.name
  location             = azurerm_resource_group.this.location
  name_prefix          = local.name_prefix
  workload_subnet_id   = module.secure_network.workload_subnet_id
  vm_size              = var.vm_size
  admin_username       = var.admin_username
  admin_ssh_public_key = var.admin_ssh_public_key
  tags                 = local.common_tags
}

module "private_paas" {
  source = "./modules/private_paas"

  resource_group_name        = azurerm_resource_group.this.name
  location                   = azurerm_resource_group.this.location
  name_prefix                = local.name_prefix
  vnet_id                    = module.secure_network.vnet_id
  private_endpoint_subnet_id = module.secure_network.private_endpoint_subnet_id
  sql_admin_login            = var.sql_admin_login
  sql_admin_password         = var.sql_admin_password
  vm_identity_principal_id   = module.private_compute.vm_identity_principal_id
  tags                       = local.common_tags
}
