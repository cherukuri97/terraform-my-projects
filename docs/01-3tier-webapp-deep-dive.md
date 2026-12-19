# Project 1 Deep Dive: Production 3-Tier Web Application on Azure

Project folder: [01-production-3tier-webapp](../01-production-3tier-webapp/main.tf)

---

## 1. Architecture Overview

This project implements a classic, production-hardened **3-Tier Architecture** where only the Layer-7 load balancer (Application Gateway) is exposed to the internet, while compute (VM Scale Set) and data (PostgreSQL Flexible Server) reside inside isolated private subnets.

```mermaid
flowchart LR
    User["Internet User"] -->|HTTP 80| PIP_GW["Public IP (Static Standard)"]
    PIP_GW --> AppGW["Tier 1: Application Gateway v2\n(snet-appgw: 10.10.1.0/24)"]
    AppGW -->|NSG: Allow 80 from snet-appgw| VMSS["Tier 2: Linux VM Scale Set + Autoscale\n(snet-app: 10.10.2.0/24, No Public IPs)"]
    VMSS -->|NSG: Allow 5432 from snet-app| PG["Tier 3: PostgreSQL Flexible Server\n(snet-db: 10.10.3.0/24, Delegated)"]
    VMSS -.->|DNS Lookup| PDNS["Private DNS Zone\nprivatelink.postgres.database.azure.com"]
    VMSS -->|Outbound Internet Updates| NAT["NAT Gateway + Static Public IP"]
    TF["Terraform State"] -->|Blob Lease Lock| ST["Azure Blob Storage\n(bootstrap/)"]
```

---

## 2. Network & Security Flow (How Traffic Moves)

### Inbound Request Flow
1. A user hits the **Application Gateway Public IP** (`pip-appgw-webapp-prod`) on port `80`.
2. **Tier 1 NSG (`nsg-appgw-webapp-prod`)** permits:
   - TCP `80` and `443` from `Internet`
   - TCP `65200-65535` from `GatewayManager` (mandatory for Azure Application Gateway v2 control-plane health & management!)
   - `AzureLoadBalancer` health traffic
3. Application Gateway routes the request to its `backend_address_pool`, which is bound to the VMSS NICs (`application_gateway_backend_address_pool_ids`).
4. **Tier 2 NSG (`nsg-app-webapp-prod`)** permits TCP `80` **only from `10.10.1.0/24` (`snet-appgw`)** and denies all other VNet/Internet inbound traffic.
5. The VMSS Nginx instance responds on `/health` (for health probes) and `/` (displaying the private PostgreSQL FQDN injected via `cloud-init.yaml`).
6. If the app connects to PostgreSQL on port `5432`, **Private DNS Zone (`privatelink.postgres.database.azure.com`)** resolves the server's private IP inside `snet-db`, and **Tier 3 NSG (`nsg-db-webapp-prod`)** permits TCP `5432` **only from `10.10.2.0/24` (`snet-app`)**.

### Outbound Flow from Private VMs
- VMSS instances have **zero public IPs**.
- When `cloud-init` runs `apt-get update` and installs `nginx` and `postgresql-client`, outbound traffic leaves `snet-app` through the **Azure NAT Gateway** (`nat-webapp-prod`) using a single deterministic static IP (`pip-nat-webapp-prod`).
- Why NAT Gateway instead of Azure default outbound access? Azure is retiring default outbound internet access for VMs without explicit outbound connectivity, and NAT Gateway prevents SNAT port exhaustion at scale.

---

## 3. File-by-File Walkthrough

### A. `bootstrap/` — Remote State Foundation
- [bootstrap/main.tf](../01-production-3tier-webapp/bootstrap/main.tf)
- Creates `azurerm_resource_group`, `azurerm_storage_account` (TLS 1.2 enforced, public blob access disabled, 30-day soft delete + versioning), `azurerm_storage_container` (`private`), and `azurerm_management_lock` (`CanNotDelete`).
- Outputs a ready-to-copy `backend-config.hcl` block.

### B. `modules/network/` — VNet, Subnets, NAT Gateway & NSGs
- [modules/network/main.tf](../01-production-3tier-webapp/modules/network/main.tf)
- **3 Subnets**:
  - `snet-appgw` (`10.10.1.0/24`): Dedicated to Application Gateway v2 (Azure requires App Gateway to have its own dedicated subnet).
  - `snet-app` (`10.10.2.0/24`): Private VMSS subnet associated with NAT Gateway (`azurerm_subnet_nat_gateway_association`).
  - `snet-db` (`10.10.3.0/24`): **Delegated** to `Microsoft.DBforPostgreSQL/flexibleServers`. Subnet delegation hands control of IP/network injection on that subnet to the Azure PostgreSQL service.
- **Database NSG Intra-Subnet Rule**: Notice `Allow-DB-IntraSubnet` (priority `110`) before `Deny-Other-VNet-Inbound` (priority `4000`). If you enable Zone-Redundant HA (`postgres_enable_ha = true`), primary and standby PostgreSQL nodes inside `snet-db` must communicate with each other.

### C. `modules/app_gateway/` — Layer-7 Load Balancer
- [modules/app_gateway/main.tf](../01-production-3tier-webapp/modules/app_gateway/main.tf)
- Uses `Standard_v2` (switchable to `WAF_v2` via `appgw_sku`) with **availability zones `["1", "2", "3"]`** and **autoscale (`min_capacity = 1`, `max_capacity = 4`)**.
- Configures a custom HTTP `probe` on `/health` every 15 seconds so unhealthy VMSS instances are automatically removed from rotation.
- Notice `priority = 100` on `request_routing_rule` — mandatory on v2 SKUs in `azurerm` 3.x.

### D. `modules/compute/` — Private VMSS + Autoscale
- [modules/compute/main.tf](../01-production-3tier-webapp/modules/compute/main.tf)
- [modules/compute/cloud-init.yaml](../01-production-3tier-webapp/modules/compute/cloud-init.yaml)
- Provisions `azurerm_linux_virtual_machine_scale_set` across zones 1, 2, and 3 with:
  - **User-Assigned Managed Identity** (`azurerm_user_assigned_identity.vmss`) for passwordless Azure authentication (e.g., future Key Vault access).
  - **SSH key authentication only** (`disable_password_authentication = true`).
  - **App Gateway backend pool binding** inside `network_interface.ip_configuration`.
  - **`azurerm_monitor_autoscale_setting`**: Scales out +1 instance when average CPU > 75% for 5 minutes; scales in -1 instance when average CPU < 25% for 10 minutes.
  - **`lifecycle { ignore_changes = [instances] }`**: Prevents Terraform from reverting autoscaled VM counts on subsequent `terraform apply` runs.

### E. `modules/database/` — Private PostgreSQL Flexible Server
- [modules/database/main.tf](../01-production-3tier-webapp/modules/database/main.tf)
- Creates `azurerm_private_dns_zone` named `privatelink.postgres.database.azure.com` and links it to the VNet (`azurerm_private_dns_zone_virtual_network_link`).
- Sets `public_network_access_enabled = false` + `delegated_subnet_id` so the database has **zero public endpoint**.
- Uses `depends_on = [azurerm_private_dns_zone_virtual_network_link.postgres]` because Azure requires the Private DNS VNet link to be active before provisioning the Flexible Server.

---

## 4. Hands-On Deployment & Verification Lab

### Step 1: Bootstrap Remote State
```powershell
cd 01-production-3tier-webapp\bootstrap
terraform init
terraform apply
terraform output -raw backend_config_hcl > ..\backend-config.hcl
```
*(Edit `..\backend-config.hcl` if you want `use_azuread_auth = true` and ensure you have Storage Blob Data Contributor on the storage account, or remove `use_azuread_auth` to use ARM access keys.)*

### Step 2: Configure Variables & Deploy the 3-Tier Stack
```powershell
cd ..
Copy-Item terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars: set your SSH public key and PostgreSQL password
# Tip: use Standard_B1s and B_Standard_B1ms for low-cost learning!

terraform init -backend-config=backend-config.hcl
terraform validate
terraform plan -out=tfplan
terraform apply tfplan
```

### Step 3: Verify Every Tier
1. **Test Tier 1 -> Tier 2**:
   ```powershell
   $APPGW_IP = terraform output -raw app_gateway_public_ip
   curl http://$APPGW_IP/health
   curl http://$APPGW_IP/
   ```
   You should see `"healthy"` and the HTML page displaying your private PostgreSQL FQDN.
2. **Verify Blob Lease State Locking**:
   Try running `terraform plan` in two terminals simultaneously — the second terminal will fail immediately with a `Error acquiring the state lock` message showing the Blob lease ID.
3. **Verify Database Isolation**:
   Look up the PostgreSQL server in the Azure Portal -> Networking -> confirm public access is disabled and only VNet integration (`snet-db`) is active.

### Step 4: Clean Up
```powershell
terraform destroy
# Optional: destroy bootstrap if you no longer need the state storage account
# Note: remove the CanNotDelete lock first in Azure Portal or via az lock delete
```

---

## 5. Self-Check Study Questions

1. **Why does `snet-appgw` NSG require TCP ports `65200-65535` from `GatewayManager`?**
   <details><summary>Answer</summary>Application Gateway v2 uses Azure's `GatewayManager` control plane on ports 65200–65535 for health status, configuration updates, and management. Blocking it causes Application Gateway provisioning or health reporting to fail.</details>

2. **Why do we put `lifecycle { ignore_changes = [instances] }` on `azurerm_linux_virtual_machine_scale_set`?**
   <details><summary>Answer</summary>Because `azurerm_monitor_autoscale_setting` dynamically changes the VMSS `instances` count based on CPU load. Without `ignore_changes`, the next `terraform apply` would detect drift and force `instances` back to the initial `var.instance_count`.</details>

3. **How do VMSS instances in `snet-app` resolve the PostgreSQL server without public DNS?**
   <details><summary>Answer</summary>The `azurerm_private_dns_zone` (`privatelink.postgres.database.azure.com`) is linked to the VNet via `azurerm_private_dns_zone_virtual_network_link`, so Azure's internal DNS (`168.63.129.16`) automatically resolves the server FQDN to its private IP in `snet-db`.</details>

4. **How does Azure Blob Storage prevent two engineers from corrupting Terraform state at once?**
   <details><summary>Answer</summary>The `azurerm` backend automatically acquires a Blob Lease lock on the `.tfstate` object during `plan`, `apply`, and `destroy`. Concurrent runs cannot acquire a second lease until the active operation releases it.</details>
