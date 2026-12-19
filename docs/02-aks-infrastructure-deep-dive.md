# Project 2 Deep Dive: Kubernetes Infrastructure (AKS) on Azure

Project folder: [02-aks-kubernetes-infra](../02-aks-kubernetes-infra/main.tf)

---

## 1. Architecture Overview

This project builds a production-grade **Azure Kubernetes Service (AKS)** platform using **Azure CNI** networking, separated **System and User node pools**, **Microsoft Entra ID + Azure RBAC**, **Managed Identities**, **App Gateway Ingress Controller (AGIC)** (plus an optional NGINX Ingress Stage-2 add-on), **Azure Container Registry (ACR)**, and **Azure Monitor Container Insights**.

```mermaid
flowchart TB
    Internet["Internet Traffic"] --> AppGW["Application Gateway v2 (AGIC)\nsnet-appgw: 10.20.8.0/24"]
    AppGW -->|Routes directly to Pod VNet IPs| UserPool["User Node Pool (mode=User)\nsnet-aks-user: 10.20.4.0/22"]
    subgraph AKS["AKS Cluster (Azure CNI + Azure RBAC + Workload Identity)"]
        SysPool["System Node Pool (only_critical_addons_enabled=true)\nsnet-aks-system: 10.20.0.0/22\nCoreDNS, metrics-server, AGIC pod"]
        UserPool
    end
    AKS -->|Kubelet Identity: AcrPull| ACR["Azure Container Registry\n(admin_enabled = false)"]
    AKS -->|oms_agent + Diagnostic Settings| LAW["Log Analytics Workspace\nContainer Insights + Control Plane Logs"]
    Entra["Microsoft Entra ID\n(Azure RBAC Groups)"] -->|Cluster Auth| AKS
```

---

## 2. Core Design Decisions & Concepts

### A. VNet Integration with Azure CNI (`modules/network/` & `modules/aks/`)
- **What is Azure CNI?** Unlike Kubenet (where pods use an isolated NATted overlay), **Azure CNI** assigns every Kubernetes pod a **real, routable IP address directly from the VNet subnet** (`snet-aks-system` or `snet-aks-user`).
- **Why `/22` Subnets (`1,024` IPs each)?** With classic Azure CNI, each node reserves IPs up front for `max_pods` (default 30 per node). Using `/22` (`10.20.0.0/22` and `10.20.4.0/22`) prevents IP exhaustion when autoscaling.
- **Non-overlapping `service_cidr` (`10.240.0.0/16`)**: Kubernetes ClusterIP services exist only inside kube-proxy / cluster DNS (`10.240.0.10`), and must never overlap `10.20.0.0/16` or peered VNets.
- **Network Policy (`network_policy = "azure"`)**: Enables Kubernetes `NetworkPolicy` resources so teams can enforce pod-to-pod firewall rules inside the cluster.

### B. System vs. User Node Pools
1. **System Pool (`default_node_pool`, `name = "system"`)**:
   - Sets `only_critical_addons_enabled = true`, which applies the `CriticalAddonsOnly=true:NoSchedule` taint.
   - Guarantees application pods never starve critical cluster components (`CoreDNS`, `metrics-server`, `konnectivity-agent`, `oms-agent`, `ingress-appgw`).
   - Uses `temporary_name_for_rotation = "systemtmp"` so in-place immutable changes (like VM SKU or subnet changes) can rotate nodes safely without deleting the system pool first.
2. **User Pool (`azurerm_kubernetes_cluster_node_pool.user`, `mode = "User"`)**:
   - Dedicated to business/application workloads across **3 Availability Zones (`["1", "2", "3"]`)** with cluster autoscaler enabled (`min_count = 2`, `max_count = 8`).

### C. Managed Identities & Azure RBAC (Zero Static Secrets)
This project eliminates static service principal secrets and ACR admin passwords:
1. **Control Plane Identity (`azurerm_user_assigned_identity.aks_cp`)**:
   - Granted **`Network Contributor`** on the VNet (`azurerm_role_assignment.aks_vnet_network_contributor`) so AKS can allocate subnet IPs and manage load balancers/AGIC.
   - Notice `depends_on = [azurerm_role_assignment.aks_vnet_network_contributor]` on `azurerm_kubernetes_cluster.this` so RBAC propagation is present before cluster creation.
2. **Kubelet Identity -> ACR (`AcrPull`)**:
   - `azurerm_container_registry` sets `admin_enabled = false`.
   - `azurerm_role_assignment.acr_pull` binds `AcrPull` on the ACR to `azurerm_kubernetes_cluster.this.kubelet_identity[0].object_id`, allowing nodes to pull container images seamlessly.
3. **Azure RBAC for Kubernetes Authorization**:
   - `azure_active_directory_role_based_access_control` has `managed = true` and `azure_rbac_enabled = true`.
   - Instead of maintaining Kubernetes `RoleBinding`/`ClusterRoleBinding` YAML for every developer, access is governed by standard Azure IAM roles (e.g., *Azure Kubernetes Service RBAC Cluster Admin*, *Writer*, *Reader*) via Microsoft Entra ID groups.
4. **OIDC Issuer & Workload Identity (`oidc_issuer_enabled = true`, `workload_identity_enabled = true`)**:
   - Allows Kubernetes pods to exchange projected ServiceAccount tokens for Microsoft Entra ID tokens via federated credentials — no client secrets stored in Kubernetes `Secret` objects.

### D. Ingress Controller: AGIC vs. NGINX Ingress
- **Primary (Default): Application Gateway Ingress Controller (AGIC)**
  - Configured natively on `azurerm_kubernetes_cluster` via `ingress_application_gateway { gateway_id = var.appgw_id }`.
  - **How it works**: The AGIC pod watches Kubernetes `Ingress` objects and programs the Azure Application Gateway directly to send traffic straight to Pod VNet IPs (Azure CNI avoids an extra LoadBalancer -> NodePort hop!).
  - **Crucial Terraform Pattern**: Look at `lifecycle { ignore_changes = [backend_address_pool, http_listener, request_routing_rule, ...] }` in [modules/network/main.tf](../02-aks-kubernetes-infra/modules/network/main.tf). Because AGIC mutates the Application Gateway's routing rules dynamically, ignoring those attributes keeps Terraform and AGIC from fighting each other.
  - **AGIC RBAC**: AKS creates an AGIC managed identity (`ingress_application_gateway_identity[0].object_id`), which Terraform grants `Contributor` on the Application Gateway and `Reader` on the Resource Group.
- **Alternative (Stage-2): NGINX Ingress Controller (`addons-nginx-ingress/`)**
  - Located in [addons-nginx-ingress/](../02-aks-kubernetes-infra/addons-nginx-ingress/README.md).
  - Kept in a separate Terraform root using `provider "helm"` + `data.azurerm_kubernetes_cluster` so `terraform plan` never fails trying to query a Kubernetes API server that hasn't been built yet.

### E. Azure Monitor, Container Insights & Diagnostic Settings
- **`modules/monitoring/`**: Creates `azurerm_log_analytics_workspace` (`PerGB2018`, 30-day retention).
- **`oms_agent` block**: Deploys Container Insights (`ama-logs`) using Managed Identity auth (`msi_auth_for_monitoring_enabled = true`) to collect stdout/stderr container logs and node/pod telemetry.
- **`monitor_metrics {}`**: Enables Azure Monitor Managed Service for Prometheus scraping.
- **`azurerm_monitor_diagnostic_setting.aks`**: Streams Kubernetes control-plane logs (`kube-apiserver`, `kube-controller-manager`, `kube-scheduler`, `kube-audit-admin`, `cluster-autoscaler`) and `AllMetrics` into Log Analytics.

---

## 3. Hands-On Deployment & Verification Lab

### Step 1: Initialize & Deploy AKS
*(Assumes you completed `01-production-3tier-webapp/bootstrap` or already have an Azure Storage remote state container.)*

```powershell
cd 02-aks-kubernetes-infra
Copy-Item backend-config.hcl.example backend-config.hcl
Copy-Item terraform.tfvars.example terraform.tfvars
# Edit backend-config.hcl with your Storage Account details
# Edit terraform.tfvars (optionally set admin_group_object_ids and study SKUs)

terraform init -backend-config=backend-config.hcl
terraform validate
terraform plan -out=tfplan
terraform apply tfplan
```

### Step 2: Connect `kubectl` & Verify Node Pools
```powershell
# Run the exact command printed by Terraform output:
az aks get-credentials --resource-group rg-aks-platform-prod --name aks-platform-prod

kubectl get nodes -o wide
# Notice: system nodes have the CriticalAddonsOnly taint; user nodes do not!
kubectl describe node | Select-String -Pattern "Name:|Taints:"
```

### Step 3: Test ACR Pull + AGIC Ingress End-to-End
1. **Import an image into your private ACR** (no local Docker required!):
   ```powershell
   $ACR_NAME = (terraform output -raw acr_login_server).Split('.')[0]
   az acr import --name $ACR_NAME --source docker.io/library/nginx:alpine --image demo/hello:v1
   ```
2. **Deploy a Pod + Service + AGIC Ingress**:
   Save as `test-app.yaml` and run `kubectl apply -f test-app.yaml`:
   ```yaml
   apiVersion: apps/v1
   kind: Deployment
   metadata:
     name: hello-web
   spec:
     replicas: 2
     selector:
       matchLabels:
         app: hello-web
     template:
       metadata:
         labels:
           app: hello-web
       spec:
         containers:
           - name: nginx
             image: <YOUR_ACR_LOGIN_SERVER>/demo/hello:v1
             ports:
               - containerPort: 80
   ---
   apiVersion: v1
   kind: Service
   metadata:
     name: hello-svc
   spec:
     selector:
       app: hello-web
     ports:
       - port: 80
         targetPort: 80
   ---
   apiVersion: networking.k8s.io/v1
   kind: Ingress
   metadata:
     name: hello-ingress
     annotations:
       kubernetes.io/ingress.class: azure/application-gateway
   spec:
     rules:
       - http:
           paths:
             - path: /
               pathType: Prefix
               backend:
                 service:
                   name: hello-svc
                   port:
                     number: 80
   ```
3. **Verify External Traffic**:
   ```powershell
   $AGIC_IP = terraform output -raw agic_public_ip
   curl http://$AGIC_IP/
   ```
4. **Verify Container Insights & Control Plane Logs**:
   Open your **Log Analytics Workspace** -> **Logs** in the Azure Portal and query:
   ```kusto
   ContainerInventory | take 10
   ```
   or for API server audit logs:
   ```kusto
   AzureDiagnostics | where Category == "kube-audit-admin" | take 10
   ```

### Step 4: Clean Up
```powershell
terraform destroy
```

---

## 4. Self-Check Study Questions

1. **Why do we separate `default_node_pool` (System) from `azurerm_kubernetes_cluster_node_pool` (User)?**
   <details><summary>Answer</summary>System pools host essential Kubernetes infrastructure (`CoreDNS`, metrics, monitoring, ingress). Applying `only_critical_addons_enabled = true` prevents runaway application workloads from exhausting CPU/memory on system nodes and destabilizing the cluster.</details>

2. **Which identity pulls images from ACR, and what RBAC role does it need?**
   <details><summary>Answer</summary>The AKS **kubelet identity** (`kubelet_identity[0].object_id`) pulls container images from ACR. Granting it **`AcrPull`** removes the need for static ACR admin credentials or `imagePullSecrets`.</details>

3. **Why does `azurerm_application_gateway.agic` use `lifecycle { ignore_changes = [...] }`?**
   <details><summary>Answer</summary>AGIC dynamically updates the Application Gateway's backend pools, listeners, probes, and routing rules whenever Kubernetes `Ingress` manifests change. Without `ignore_changes`, Terraform would try to delete AGIC-managed rules on the next `terraform apply`.</details>

4. **Why is the optional NGINX Ingress Helm deployment placed in a separate `addons-nginx-ingress/` root directory?**
   <details><summary>Answer</summary>The `helm` provider requires live Kubernetes cluster connectivity during `terraform plan`. Splitting infrastructure provisioning (Stage 1) from in-cluster Helm releases (Stage 2) eliminates chicken-and-egg plan failures.</details>

5. **What is the key difference between Azure CNI and Kubenet regarding IP planning?**
   <details><summary>Answer</summary>In **Azure CNI**, every pod gets a real VNet IP from the node's subnet, requiring larger subnets (like `/22`) and careful CIDR planning, whereas Kubenet uses an internal pod CIDR with UDRs/NAT (and does not support direct pod IP routing from App Gateway without extra hops).</details>
