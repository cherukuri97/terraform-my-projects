# Project 3 Deep Dive: Multi-Environment Setup (Dev / Test / Prod)

Project folder: [03-multi-environment-setup](../03-multi-environment-setup/main.tf)

---

## 1. How These Scripts Were Created (Design Walkthrough)

When managing Dev, Test, and Prod environments in Terraform, beginners often copy-paste the entire folder 3 times (`dev/`, `test/`, `prod/`). That causes **configuration drift**—when someone patches a security rule in `dev` and forgets `prod`.

To solve this cleanly, these scripts were built in **3 layers**:
1. **Shared Module (`modules/app_stack/`)**: Built once with all Azure resources (`Resource Group`, `Log Analytics`, `Application Insights`, `Storage Account`, `Service Plan`, `Linux Web App`, and `Role Assignment`). Every SKU, count, retention period, and redundancy setting is parameterized in [modules/app_stack/variables.tf](../03-multi-environment-setup/modules/app_stack/variables.tf).
2. **Environment Variable Files (`environments/*.tfvars`)**: Created three small data-only files (`dev.tfvars`, `test.tfvars`, `prod.tfvars`) that drive SKUs and instance counts without duplicating a single line of resource code.
3. **Dual State Isolation (`env-backends/*.hcl` + `locals.tf`)**: Designed [locals.tf](../03-multi-environment-setup/locals.tf) and [env-backends/](../03-multi-environment-setup/env-backends) so you can use **either** separate Azure Storage containers (`tfstate-dev`, `tfstate-test`, `tfstate-prod`) **or** `terraform workspace` (`terraform.workspace`).

---

## 2. Architecture & Environment Matrix

```mermaid
flowchart LR
    Code["Single Root + Shared Module\n(main.tf + modules/app_stack)"] --> Dev["dev.tfvars -> tfstate-dev\nSKU: B1 | Workers: 1 | LRS"]
    Code --> Test["test.tfvars -> tfstate-test\nSKU: S1 | Workers: 2 | ZRS"]
    Code --> Prod["prod.tfvars -> tfstate-prod\nSKU: P1v3 | Workers: 3 | GRS + Zone Balanced"]
```

| Parameter | `dev.tfvars` | `test.tfvars` | `prod.tfvars` |
| --- | --- | --- | --- |
| App Service SKU | `B1` (Basic) | `S1` (Standard) | `P1v3` (Premium v3) |
| Worker Count | `1` | `2` | `3` |
| Zone Balancing | `false` | `false` | `true` |
| Storage Replication | `LRS` (Local) | `ZRS` (Zone) | `GRS` (Geo-Redundant) |
| Log Retention | `30` days | `60` days | `90` days |
| Web App `always_on` | `false` (`var.environment != "dev"`) | `true` | `true` |

---

## 3. Separate State Containers vs. Terraform Workspaces

### Pattern A: Separate Backend Configs (`env-backends/*.hcl`) — *Recommended for Production*
Each environment uses a separate Azure Storage container (`tfstate-dev`, `tfstate-test`, `tfstate-prod`):
- **Why?** Complete blast-radius isolation and RBAC separation (e.g., junior engineers can apply `dev`, only CI/CD can apply `prod`).
- **Commands**:
  ```powershell
  terraform init -backend-config=env-backends/dev.hcl -reconfigure
  terraform plan -var-file=environments/dev.tfvars
  ```

### Pattern B: Terraform Workspaces (`terraform.workspace`)
Look at [locals.tf](../03-multi-environment-setup/locals.tf):
```hcl
effective_env = terraform.workspace != "default" ? terraform.workspace : var.environment
```
- When you run `terraform workspace new prod`, `terraform.workspace` becomes `"prod"`, automatically naming resources `rg-orders-prod`, `asp-orders-prod`, etc., while storing state in separate blobs inside the same container (`orders.tfstateenv:prod`).

---

## 4. Studying Offline (No Azure Account Needed)

Even without an Azure subscription, you can study and test the logic locally once you have a compatible `terraform` binary:
- Run `terraform init -backend=false` followed by `terraform validate` to verify HCL syntax and types.
- Notice in [modules/app_stack/main.tf](../03-multi-environment-setup/modules/app_stack/main.tf):
  - `always_on = var.environment != "dev"` shows conditional expressions in HCL.
  - `replace("st${var.name_prefix}${random_string.suffix.result}", "/[^a-z0-9]/", "")` shows how Terraform sanitizes Storage Account names to strictly lowercase alphanumeric characters.
  - `azurerm_role_assignment.app_storage_blob` grants the Web App's System-Assigned Managed Identity `Storage Blob Data Contributor` so the app never needs a Storage Account connection string!

---

## 5. Resume & Interview Talking Points

- *"Designed a DRY multi-environment Terraform framework using shared child modules and environment-specific `.tfvars` to scale compute SKUs, zone redundancy, and storage replication across Dev, Test, and Prod."*
- *"Implemented strict state isolation via environment-scoped Azure Storage containers and Blob lease locking to prevent cross-environment drift."*
