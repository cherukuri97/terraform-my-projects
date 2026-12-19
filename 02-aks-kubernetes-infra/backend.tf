# Remote state stored in Azure Blob Storage.
# Initialize with:
#   terraform init -backend-config=backend-config.hcl
terraform {
  backend "azurerm" {}
}
