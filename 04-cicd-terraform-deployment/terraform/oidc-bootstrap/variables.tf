variable "github_organization" {
  description = "GitHub username or organization owning the repository."
  type        = string
}

variable "github_repository" {
  description = "GitHub repository name (without owner)."
  type        = string
}

variable "location" {
  description = "Azure region for the remote state storage account."
  type        = string
  default     = "eastus2"
}

variable "application_name" {
  description = "Display name for the Entra ID Application used by CI/CD."
  type        = string
  default     = "sp-github-terraform-cicd"
}
