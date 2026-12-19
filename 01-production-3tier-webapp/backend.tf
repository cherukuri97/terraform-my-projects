# Remote state stored in Azure Blob Storage.
# Initialize with:
#   terraform init -backend-config=backend-config.hcl
#
# Azure Blob Storage natively acquires a Blob Lease lock during plan/apply/destroy,
# preventing concurrent state corruption across team members or CI/CD runs.
terraform {
  backend "azurerm" {}
}
