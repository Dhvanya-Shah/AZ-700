# Private Access to Azure Services — Cheat Sheet

## Service Endpoints

Routes traffic from a VNet subnet to Azure PaaS services over the **Azure backbone** (not public internet), but the service still uses its **public endpoint**.

### How it Works
```
VM (10.0.1.4) → [Azure Backbone] → Storage public endpoint
Source IP seen by storage: VNet's public IP (NAT'd)
```

### Enabling a Service Endpoint
```bash
az network vnet subnet update \
  --name MySubnet \
  --vnet-name MyVNet \
  --resource-group MyRG \
  --service-endpoints Microsoft.Storage Microsoft.KeyVault
```

### Then restrict the service to that subnet only
```bash
az storage account network-rule add \
  --account-name mystorageacct \
  --resource-group MyRG \
  --vnet-name MyVNet \
  --subnet MySubnet
```

### Supported Services
`Microsoft.Storage` · `Microsoft.Sql` · `Microsoft.KeyVault` · `Microsoft.ServiceBus` · `Microsoft.EventHub` · `Microsoft.ContainerRegistry` · `Microsoft.CognitiveServices` · `Microsoft.Web`

---

## Private Endpoints

Gives an Azure PaaS service a **private IP address inside your VNet**. Traffic never leaves your private network.

### How it Works
```
VM (10.0.1.4) → Private IP (10.0.1.10) → Storage account
Source IP seen by storage: 10.0.1.4 (private)
```

### Key Properties
- One Private Endpoint per resource (or sub-resource)
- Uses a **Network Interface** in your subnet
- Requires **Private DNS Zone** for FQDN resolution
- Works across peered VNets and on-premises (via VPN/ExpressRoute)

### Creating a Private Endpoint
```bash
# Get storage account resource ID
STORAGE_ID=$(az storage account show \
  --name mystorageacct \
  --resource-group MyRG \
  --query id -o tsv)

# Create private endpoint
az network private-endpoint create \
  --name mystorageacct-pe \
  --resource-group MyRG \
  --vnet-name MyVNet \
  --subnet MySubnet \
  --private-connection-resource-id $STORAGE_ID \
  --group-id blob \
  --connection-name mystorageacct-conn
```

### Private DNS Zones by Service
| Service | Sub-resource | DNS Zone |
|---|---|---|
| Blob Storage | blob | `privatelink.blob.core.windows.net` |
| File Storage | file | `privatelink.file.core.windows.net` |
| SQL Database | sqlServer | `privatelink.database.windows.net` |
| Key Vault | vault | `privatelink.vaultcore.azure.net` |
| Container Registry | registry | `privatelink.azurecr.io` |
| App Service | sites | `privatelink.azurewebsites.net` |
| Service Bus | namespace | `privatelink.servicebus.windows.net` |

### DNS Flow with Private Endpoint
```
1. VM queries: mystorageacct.blob.core.windows.net
2. Azure DNS resolves via CNAME: → mystorageacct.privatelink.blob.core.windows.net
3. Private DNS Zone returns: 10.0.1.10 (private IP)
4. Traffic goes to private IP ✅
```

Without linking the Private DNS Zone to the VNet, step 3 fails and the public IP is returned instead.

---

## Service Endpoint vs Private Endpoint

| Feature | Service Endpoint | Private Endpoint |
|---|---|---|
| Private IP in VNet | ❌ | ✅ |
| DNS change needed | ❌ | ✅ |
| Works from on-premises | ❌ | ✅ |
| Works across peered VNets | Limited | ✅ |
| Cost | Free | Per hour + per GB |
| Network security | Partial | Full isolation |
| Service still has public endpoint | ✅ (can restrict) | Can disable public |

> **Exam tip**: If a question involves on-premises access to PaaS or full network isolation → Private Endpoint. If it's simpler VNet-only restriction with no cost → Service Endpoint.

---

## Private Link Service

Expose **your own service** (behind a Standard Load Balancer) to other VNets or tenants via Private Endpoint — without VNet peering.

```
Consumer VNet → Private Endpoint → Private Link Service → Your ILB → Your VMs
```

Use cases: SaaS providers, internal shared services, cross-tenant connectivity.

---

## App Service VNet Integration

Allows **outbound** traffic from App Service to reach resources inside a VNet.

| Type | Direction | Use Case |
|---|---|---|
| Regional VNet Integration | Outbound only | App → VNet resources |
| Private Endpoint on App Service | Inbound only | Private access to App |

**Regional VNet Integration requirements:**
- Dedicated subnet (delegated to `Microsoft.Web/serverFarms`)
- Minimum /28 subnet
- Does NOT give VNet resources access to the App — only App → VNet

---

## Azure Private DNS Resolver

Enables hybrid DNS resolution — on-premises can resolve Azure private DNS zones and vice versa.

```
On-premises DNS → Inbound Endpoint (10.0.5.4) → Azure Private DNS
Azure VM → Outbound Endpoint → On-premises DNS
```

| Endpoint | Direction | Subnet requirement |
|---|---|---|
| Inbound | On-prem → Azure DNS | Dedicated /28, delegated |
| Outbound | Azure → On-prem DNS | Dedicated /28, delegated |

> **Exam tip**: Before Private DNS Resolver, the only option was a custom DNS VM acting as a forwarder. Private DNS Resolver is the managed, preferred solution.

---

## Common Exam Scenarios

| Scenario | Answer |
|---|---|
| On-prem needs to resolve `*.blob.core.windows.net` to private IPs | Azure Private DNS Resolver with inbound endpoint + Private DNS Zone |
| App Service needs to reach SQL MI in a VNet | Regional VNet Integration on App Service |
| Expose internal API to another tenant without peering | Private Link Service |
| Block all public access to Storage, allow only from VNet | Private Endpoint + disable public network access on Storage |
| PaaS access with no cost, same region, no on-prem requirement | Service Endpoint |
