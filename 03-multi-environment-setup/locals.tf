locals {
  # Supports both dedicated state backends (-var-file) and Terraform workspaces
  effective_env = terraform.workspace != "default" ? terraform.workspace : var.environment
  name_prefix   = "${var.project_name}-${local.effective_env}"

  common_tags = merge(
    {
      Project     = var.project_name
      Environment = local.effective_env
      ManagedBy   = "Terraform"
    },
    var.tags
  )
}
