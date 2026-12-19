# Azure Cloud Infrastructure Portfolio (Terraform)

Production-grade **Infrastructure as Code (IaC)** implementations for Microsoft Azure built with **Terraform (`>= 1.6.5`)** and modular HCL design patterns. Each project includes reusable child modules, remote state configuration with Azure Blob lease locking, least-privilege IAM/RBAC, and complete architecture study guides.

---

## Projects Included

| # | Project | Key Azure & Terraform Capabilities | Code | Study Guide |
| --- | --- | --- | --- | --- |
| **01** | **Production 3-Tier Web Application** | VNet, public/private subnets, NAT Gateway, Application Gateway v2, Linux VMSS + CPU Autoscale, Private PostgreSQL Flexible Server + Private DNS, NSGs, Blob remote state bootstrap | [01-production-3tier-webapp](./01-production-3tier-webapp) | [Deep Dive](./docs/01-3tier-webapp-deep-dive.md) |
| **02** | **Kubernetes Infrastructure (AKS)** | AKS with separate System & User node pools, Azure CNI networking, Managed Identities, Entra ID + Azure RBAC, AGIC (+ optional Stage-2 NGINX Ingress Helm), Container Insights, passwordless ACR (`AcrPull`) | [02-aks-kubernetes-infra](./02-aks-kubernetes-infra) | [Deep Dive](./docs/02-aks-infrastructure-deep-dive.md) |
| **03** | **Multi-Environment Setup (Dev / Test / Prod)** | Reusable shared module (`app_stack`), environment-specific `.tfvars` driving SKUs/counts/redundancy, separate state containers (`env-backends/*.hcl`) + Terraform Workspace support | [03-multi-environment-setup](./03-multi-environment-setup) | [Deep Dive](./docs/03-multi-environment-deep-dive.md) |
| **04** | **CI/CD Integrated Terraform Deployment** | Zero-secret OIDC Federated Identity Credentials (`azuread`), GitHub Actions & Azure DevOps multi-stage pipelines, manual approval gates between `plan` and `apply`, Blob Storage state locking | [04-cicd-terraform-deployment](./04-cicd-terraform-deployment) | [Deep Dive](./docs/04-cicd-oidc-deep-dive.md) |
| **05** | **Secure Network Architecture** | Azure Bastion (`Standard`), zero-public-IP Linux VM, NAT Gateway, custom Route Tables (UDRs), Private Endpoints + Private DNS Zones for Azure SQL & Blob Storage (`public_network_access_enabled = false`) | [05-secure-network-architecture](./05-secure-network-architecture) | [Deep Dive](./docs/05-secure-network-deep-dive.md) |

---

## Core Study Guide & Architecture Docs

Start here if you are reviewing or studying the codebase from scratch:
- **[00 — Terraform on Azure Core Study Guide](./docs/00-terraform-azure-study-guide.md)**
- **[01 — 3-Tier Web Application Deep Dive](./docs/01-3tier-webapp-deep-dive.md)**
- **[02 — AKS Kubernetes Infrastructure Deep Dive](./docs/02-aks-infrastructure-deep-dive.md)**
- **[03 — Multi-Environment Setup Deep Dive](./docs/03-multi-environment-deep-dive.md)**
- **[04 — CI/CD with OIDC & Approval Gates Deep Dive](./docs/04-cicd-oidc-deep-dive.md)**
- **[05 — Secure Network Architecture Deep Dive](./docs/05-secure-network-deep-dive.md)**

---

## Engineering Highlights

- **Modular Structure**: Every project separates reusable `modules/` from environment composition in `main.tf`, `variables.tf`, `locals.tf`, and `outputs.tf`.
- **Zero Static Secrets**: Uses System-Assigned and User-Assigned Managed Identities (`AcrPull`, `Storage Blob Data Contributor`, `Network Contributor`) and GitHub/Azure DevOps **OIDC Federated Credentials** instead of long-lived secrets or admin keys.
- **Defense-in-Depth Networking**: Private compute tiers with zero public IPs, NAT Gateway for deterministic egress, subnet-level NSGs, UDR route isolation, and Private Link (`privatelink.*`) for databases and storage.
- **State Safety**: Remote state in Azure Blob Storage with native Blob Lease locking, versioning, and `CanNotDelete` resource locks.
