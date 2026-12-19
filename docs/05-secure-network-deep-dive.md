# Project 5 Deep Dive: Secure Zero-Public-Access Network Architecture

Project folder: [05-secure-network-architecture](../05-secure-network-architecture/main.tf)

---

## 1. How These Scripts Were Created (Design Walkthrough)

In regulated enterprise Azure environments (finance, healthcare, SaaS), compute nodes and databases must **never** have public IP addresses or public endpoints. At the same time, engineers still need SSH access, VMs still need outbound OS package updates, and workloads still need to talk to Azure SQL and Storage.

This architecture solves all three requirements across **3 specialized modules**:
1. **`modules/secure_network/` ([main.tf](../05-secure-network-architecture/modules/secure_network/main.tf))**:
   - Segments the VNet (`10.40.0.0/16`) into `AzureBastionSubnet`, `snet-workload`, and `snet-private-endpoints`.
   - Adds **Azure Bastion (`Standard`)** with its exact mandatory NSG rules (`GatewayManager`, `AzureLoadBalancer`, `8080/5701` control plane, outbound `22/3389` to VNet).
   - Attaches a **NAT Gateway** to `snet-workload` for controlled egress.
   - Attaches a **Custom Route Table (UDR)** (`bgp_route_propagation_enabled = false`) to `snet-workload` explicitly dropping unused RFC1918 lateral ranges (`172.16.0.0/12`, `192.168.0.0/16`).
   - Enforces `private_endpoint_network_policies = "Enabled"` on `snet-private-endpoints` so NSG rules protect the Private Endpoints!
2. **`modules/private_compute/` ([main.tf](../05-secure-network-architecture/modules/private_compute/main.tf))**:
   - Provisions a Linux VM whose NIC has **only a private IP** (`private_ip_address_allocation = "Dynamic"`, zero `public_ip_address_id`) and a User-Assigned Managed Identity.
3. **`modules/private_paas/` ([main.tf](../05-secure-network-architecture/modules/private_paas/main.tf))**:
   - Deploys **Azure SQL Server** and **Azure Storage Account** with `public_network_access_enabled = false`.
   - Projects both into `snet-private-endpoints` using `azurerm_private_endpoint` + **Private DNS Zones** (`privatelink.database.windows.net` and `privatelink.blob.core.windows.net`).

---

## 2. Architecture & Traffic Diagram

```mermaid
flowchart TB
    Admin["Engineer (TLS 443)"] --> Bastion["Azure Bastion Host\n(AzureBastionSubnet: 10.40.0.0/26)"]
    Bastion -->|Private SSH TCP 22| VM["Private Linux VM (No Public IP)\n(snet-workload: 10.40.1.0/24)"]
    VM -->|Outbound OS Updates| NAT["NAT Gateway + Static IP"]
    VM -.->|UDR: bgp_route_propagation=false| UDR["Custom Route Table (UDR)\nDrops unused RFC1918 ranges"]
    VM -->|Private IP via Private DNS| PE_SQL["Private Endpoint: Azure SQL (1433)\n(snet-private-endpoints: 10.40.2.0/24)"]
    VM -->|Private IP via Private DNS| PE_BLOB["Private Endpoint: Blob Storage (443)\n(snet-private-endpoints: 10.40.2.0/24)"]
    PE_SQL --> SQL["Azure SQL Server\npublic_network_access_enabled = false"]
    PE_BLOB --> ST["Storage Account\npublic_network_access_enabled = false"]
```

---

## 3. Key Security Controls Explained

### 1. Why Azure Bastion Instead of a Jumpbox VM with a Public IP?
- A traditional jumpbox VM exposes port `22` to the entire internet (attracting constant brute-force scans) and requires OS patching.
- **Azure Bastion** is a managed PaaS service sitting inside `AzureBastionSubnet` that proxies SSH/RDP over **TLS 443** directly from the Azure Portal or `az network bastion ssh` (`tunneling_enabled = true` on `Standard` SKU).

### 2. How Private Endpoints + Private DNS Zones Work Together
If you disable public access on Azure SQL (`public_network_access_enabled = false`), how does your private VM still reach `sql-secnet-prod-xxxxxx.database.windows.net`?
1. `azurerm_private_endpoint` creates a virtual NIC inside `snet-private-endpoints` with a private IP (e.g., `10.40.2.4`).
2. `private_dns_zone_group` automatically inserts an `A` record inside `privatelink.database.windows.net` pointing `sql-secnet-prod-xxxxxx` -> `10.40.2.4`.
3. Because `azurerm_private_dns_zone_virtual_network_link` links that DNS zone to your VNet, Azure DNS (`168.63.129.16`) returns `10.40.2.4` instead of a public Azure IP — traffic **never leaves the Microsoft private backbone**.

### 3. Why `private_endpoint_network_policies = "Enabled"` Matters
Historically, Azure Private Endpoints bypassed subnet NSGs by default. Setting `private_endpoint_network_policies = "Enabled"` on `snet-private-endpoints` allows `nsg-pe-secnet-prod` to enforce that **only `snet-workload`** can hit TCP `1433` (SQL) and TCP `443` (Blob Storage).

### 4. Custom Route Tables (UDRs)
- `bgp_route_propagation_enabled = false` prevents external VPN/ExpressRoute BGP advertisements from overriding carefully controlled subnet routing.
- Explicit `next_hop_type = "None"` routes blackhole traffic to unused RFC1918 ranges, demonstrating how Azure evaluates longest-prefix match UDRs before system routes.

---

## 4. Resume & Interview Talking Points

- *"Engineered a zero-public-access Azure network using Terraform with Azure Bastion, private-only VMs, NAT Gateway egress, custom UDRs, and Private Link endpoints for Azure SQL and Blob Storage."*
- *"Implemented Private DNS Zone Groups (`privatelink.database.windows.net`, `privatelink.blob.core.windows.net`) and Private Endpoint NSG enforcement to guarantee PaaS/DB traffic remains strictly on private VNet IPs."*
