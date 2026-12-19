# Optional Stage-2: NGINX Ingress Controller via Helm

Use this directory **only if you prefer NGINX Ingress Controller instead of AGIC** (`enable_agic = false` in the root module), or if you want both side-by-side.

## Why is this a separate Terraform root?

In Terraform, `provider "helm"` needs the AKS API endpoint and credentials **during `terraform plan`**. Keeping Kubernetes/Helm add-ons in a separate Stage-2 root (using `data.azurerm_kubernetes_cluster`) prevents the classic "cluster does not exist yet during initial plan" error.

> **Note on Azure RBAC**: If `azure_rbac_enabled = true` on AKS without local accounts disabled, `kube_config` works only when local accounts remain enabled. For pure Entra ID (`local_account_disabled = true`), use `kubelogin` / `exec` credential plugin in `provider "helm"`.
