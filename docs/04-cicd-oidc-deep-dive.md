# Project 4 Deep Dive: CI/CD Integrated Terraform Deployment (OIDC + Approval Gates)

Project folder: [04-cicd-terraform-deployment](../04-cicd-terraform-deployment)

---

## 1. How These Scripts Were Created (Design Walkthrough)

Traditional Terraform CI/CD pipelines store a static Azure Service Principal `ARM_CLIENT_SECRET` inside GitHub Secrets. If that secret leaks or expires, deployments break or expose the subscription.

To build a modern **passwordless (zero-secret)** CI/CD pipeline, this project was created in **3 parts**:
1. **OIDC Trust Bootstrap ([terraform/oidc-bootstrap/main.tf](../04-cicd-terraform-deployment/terraform/oidc-bootstrap/main.tf))**:
   - Uses the `azuread` provider to create an Entra ID Application & Service Principal.
   - Attaches **3 Federated Identity Credentials** trusting `https://token.actions.githubusercontent.com` for:
     - Pull requests (`repo:<org>/<repo>:pull_request`)
     - `main` branch (`repo:<org>/<repo>:ref:refs/heads/main`)
     - `production` GitHub Environment (`repo:<org>/<repo>:environment:production`)
   - Creates the remote state `azurerm_storage_account` and grants the Service Principal `Contributor` (for infra) + `Storage Blob Data Contributor` (for Blob lease state locking via OIDC!).
2. **OIDC-Enabled Workload ([terraform/workload/](../04-cicd-terraform-deployment/terraform/workload/providers.tf))**:
   - Configures `use_oidc = true` in both `provider "azurerm"` and `backend "azurerm"` (plus `use_azuread_auth = true`) so neither the provider nor the remote state backend uses storage keys or client secrets.
3. **CI/CD Pipelines ([pipelines/github-actions/terraform-cicd.yml](../04-cicd-terraform-deployment/pipelines/github-actions/terraform-cicd.yml) & [pipelines/azure-devops/azure-pipelines.yml](../04-cicd-terraform-deployment/pipelines/azure-devops/azure-pipelines.yml))**:
   - Splits **Plan** and **Apply** into separate jobs/stages separated by a **Manual Approval Gate** (`environment: production`).

---

## 2. OIDC Authentication & Approval Gate Flow

```mermaid
sequenceDiagram
    participant Dev as Developer (PR / Merge)
    participant GHA as GitHub Actions Runner
    participant Entra as Microsoft Entra ID (OIDC)
    participant Blob as Azure Blob State (Lease Lock)
    participant Gate as Human Reviewer (Prod Gate)

    Dev->>GHA: Open PR or Push to main
    GHA->>GHA: Request short-lived OIDC JWT (id-token: write)
    GHA->>Entra: Exchange JWT for Azure Access Token (No Client Secret!)
    GHA->>Blob: terraform init & plan (acquires Blob Lease Lock)
    GHA->>GHA: Upload tfplan artifact & post plan to PR
    Note over GHA,Gate: Pipeline pauses at GitHub "production" Environment
    Gate->>GHA: Reviewer inspects plan and clicks Approve
    GHA->>Entra: Exchange fresh OIDC JWT for Prod Token
    GHA->>Blob: terraform apply tfplan (re-acquires Blob Lease Lock)
```

---

## 3. Critical Details Inside the Pipeline Files

### GitHub Actions (`terraform-cicd.yml`)
1. **`permissions: id-token: write`**: Without this permission, GitHub Actions cannot mint an OIDC JWT token for `azure/login@v2`.
2. **`terraform fmt -check -recursive`**: Fails fast on PRs if code isn't formatted cleanly.
3. **Saving & Uploading `tfplan`**: The `plan` job runs `terraform plan -out=tfplan` and uploads it as an artifact. The `apply` job downloads that **exact** approved plan (`terraform apply -auto-approve tfplan`) so nothing changes between review and apply!
4. **Manual Approval Gate**: Setting `environment: production` on the `apply` job causes GitHub to pause execution until a designated reviewer in **Settings -> Environments -> production** approves the deployment.

### Azure DevOps (`azure-pipelines.yml`)
- Uses `AzureCLI@2` with a **Workload Identity Federation** service connection (`addSpnToEnvironment: true` exposes `$servicePrincipalId`, `$tenantId`, and `$idToken` directly to Terraform via `ARM_OIDC_TOKEN` and `ARM_USE_OIDC=true`).
- Uses a `deployment` job targeting `environment: "terraform-production"`, where Azure DevOps enforces **Approvals and Checks** before running `terraform apply`.

---

## 4. How to Activate on GitHub (When You Have an Azure Account Later)

1. Run `terraform apply` inside `04-cicd-terraform-deployment/terraform/oidc-bootstrap/`.
2. Copy the outputs (`azure_client_id`, `azure_tenant_id`, `azure_subscription_id`, `tfstate_storage_account`) into your GitHub repository **Secrets/Variables**.
3. Create a GitHub Environment named **`production`** with **Required reviewers** enabled.
4. Copy `04-cicd-terraform-deployment/pipelines/github-actions/terraform-cicd.yml` into `.github/workflows/terraform-cicd.yml`.

---

## 5. Resume & Interview Talking Points

- *"Eliminated static Azure Service Principal secrets in CI/CD by implementing OIDC Federated Identity Credentials between GitHub Actions / Azure DevOps and Microsoft Entra ID."*
- *"Built an automated Terraform `fmt -> validate -> plan -> manual approval -> apply` pipeline with artifacted plan files and Azure Blob Storage lease locking."*
