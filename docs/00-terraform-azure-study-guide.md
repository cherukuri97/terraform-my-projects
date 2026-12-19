# Terraform on Azure — Core Study Guide

This guide covers the foundational Terraform and Microsoft Azure concepts used across both projects in this workspace:

- [01-production-3tier-webapp](../01-production-3tier-webapp/main.tf)
- [02-aks-kubernetes-infra](../02-aks-kubernetes-infra/main.tf)

---

## 1. How Terraform Works with Azure

Terraform is a **declarative Infrastructure-as-Code (IaC)** tool. Instead of writing imperative scripts (`az network vnet create ...`), you declare the desired end state in `.tf` files (HCL — HashiCorp Configuration Language), and Terraform figures out the dependency graph and API calls required to reach that state.

### Key Components
1. **Terraform Core (`terraform.exe`)**: Parses `.tf` files, builds the Directed Acyclic Graph (DAG) of dependencies, compares desired configuration against **State**, and computes a **Plan** (`create`, `update in-place`, `destroy`, or `replace`).
2. **Providers (`hashicorp/azurerm`, `hashicorp/random`, `hashicorp/helm`)**: Plugins downloaded during `terraform init`. The `azurerm` provider translates HCL blocks into **Azure Resource Manager (ARM)** REST API calls.
3. **State (`*.tfstate`)**: A JSON snapshot mapping your HCL resource addresses (e.g., `module.network.azurerm_virtual_network.this`) to real Azure Resource IDs (`/subscriptions/.../virtualNetworks/vnet-webapp-prod`).

---

## 2. Remote State & Container/Blob Locking in Azure

By default, Terraform stores state locally in `terraform.tfstate`. For any real or team environment, local state is dangerous because:
- Two engineers running `terraform apply` at the same time will overwrite each other's changes and corrupt infrastructure.
- State files contain sensitive metadata (and sometimes secrets).

### How Azure Blob Storage Remote State Works
In both projects, `backend.tf` uses `backend "azurerm" {}` (partial configuration) combined with `backend-config.hcl`:

```hcl
terraform {
  backend "azurerm" {}
}
```

When you run `terraform init -backend-config=backend-config.hcl`:
1. **Storage**: State is stored as a private blob inside an Azure Storage Container (`tfstate`).
2. **Native State Locking (Blob Lease)**: Every time you run `terraform plan`, `apply`, or `destroy`, Terraform automatically acquires an **Azure Storage Blob Lease** on the `.tfstate` blob. If another user or CI/CD pipeline runs Terraform concurrently, Azure rejects the second lease request until the first operation finishes and releases the lease.
3. **Versioning & Soft Delete**: Configured in `01-production-3tier-webapp/bootstrap/main.tf` so you can recover previous state versions if anything goes wrong.
4. **Management Lock (`CanNotDelete`)**: Added to the state Storage Account via `azurerm_management_lock` so nobody can accidentally delete the Resource Group or Storage Account holding your state.

> **Chicken-and-Egg Rule**: You cannot store the state of the Storage Account *inside* the Storage Account before it exists. That is why `01-production-3tier-webapp/bootstrap/` uses local state once to create the remote state Storage Account.

---

## 3. Project Structure & Module Design

Both projects follow a production-grade **Root + Child Modules** layout:

| File | Purpose |
| --- | --- |
| `versions.tf` | Pins Terraform CLI (`>= 1.6.5`) and provider version constraints (`~> 3.116`). |
| `providers.tf` | Configures the `azurerm` provider features. |
| `backend.tf` | Declares the `azurerm` remote backend. |
| `variables.tf` | Input parameters (SKUs, CIDRs, region, environment) with types and validation rules. |
| `locals.tf` | Computed values such as `name_prefix` and `common_tags` merged across all resources. |
| `main.tf` | Composes child modules (`network`, `app_gateway`, `compute`, `database`, `aks`, `acr`, `monitoring`). |
| `outputs.tf` | Exposes key endpoints, IDs, and helper commands after deployment. |
| `terraform.tfvars.example` | Template showing how to supply environment-specific values (copy to `terraform.tfvars` — never commit secrets!). |

### Important HCL Patterns Used in These Projects
1. **Implicit vs Explicit Dependencies**:
   - Implicit: `subnet_id = module.network.app_subnet_id` tells Terraform `network` must exist first.
   - Explicit (`depends_on`): Used when an Azure RBAC permission (`azurerm_role_assignment`) or Private DNS VNet link (`azurerm_private_dns_zone_virtual_network_link`) must finish propagating before a resource (`azurerm_kubernetes_cluster` or `azurerm_postgresql_flexible_server`) is created.
2. **`lifecycle { ignore_changes = [...] }`**:
   - Used on **VMSS `instances`** because Azure Monitor Autoscale changes instance counts dynamically at runtime; without `ignore_changes`, Terraform would reset instances back to `var.instance_count`.
   - Used on **AGIC `azurerm_application_gateway`** because the Kubernetes Ingress Controller manages listeners, pools, and routing rules dynamically inside the cluster.
3. **`templatefile()` + `base64encode()`**:
   - Used to inject the dynamic PostgreSQL private FQDN into `cloud-init.yaml` on VMSS instances at boot time.
4. **`random_string`**:
   - Appended to globally unique Azure names (Storage Accounts, ACR, PostgreSQL Flexible Server) to avoid naming collisions across Azure.

---

## 4. Authenticating to Azure Locally

Before running Terraform against an Azure subscription:

```powershell
# 1. Sign in interactively
az login

# 2. Verify active subscription (set if you have multiple)
az account show
az account set --subscription "<SUBSCRIPTION_ID>"
```

If using `use_azuread_auth = true` in `backend-config.hcl`, ensure your Azure user account has the **Storage Blob Data Contributor** role on the remote state Storage Account.

---

## 5. Terraform Workflow & Command Cheatsheet

```powershell
# Format all .tf files recursively
terraform fmt -recursive

# Initialize providers and remote backend
terraform init -backend-config=backend-config.hcl

# Check syntax and internal consistency (no Azure API changes)
terraform validate

# Preview planned infrastructure changes
terraform plan -out=tfplan

# Apply the exact reviewed plan
terraform apply tfplan

# Inspect resources currently tracked in state
terraform state list

# View outputs (IPs, FQDNs, helper commands)
terraform output

# Tear down all resources when finished studying (avoids ongoing Azure charges!)
terraform destroy
```

### Troubleshooting Tips
- **32-bit vs 64-bit `terraform.exe` on Windows**: Notice this workspace directory is named `terraform_1.6.5_windows_386` (32-bit). If Windows blocks or fails to launch `terraform.exe`, download the `windows_amd64` (or `arm64` on Windows on ARM) binary from HashiCorp Releases or install via `winget install HashiCorp.Terraform`.
- **Force-unlocking a stuck state lock**: If your terminal crashes mid-apply and leaves a Blob lease behind, inspect the lock ID in the error output and run `terraform force-unlock <LOCK_ID>` (only after confirming nobody else is running Terraform).
- **Cost control while studying**: Use the commented study overrides in `terraform.tfvars.example` (`Standard_B1s` / `B_Standard_B1ms` / `aks_sku_tier = "Free"`) and always run `terraform destroy` when your study session ends.
