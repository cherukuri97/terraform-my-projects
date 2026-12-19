# Pattern A (Recommended for Prod): Separate state file/container per environment:
#   terraform init -backend-config=env-backends/dev.hcl -reconfigure
#   terraform apply -var-file=environments/dev.tfvars
#
# Pattern B (Terraform Workspaces): Single shared backend + workspace isolation:
#   terraform workspace new dev
#   terraform apply -var-file=environments/dev.tfvars
terraform {
  backend "azurerm" {}
}
