# Virtual Networks (VNet) — Cheat Sheet

## Core Concepts

### VNet Basics
- **Address Space**: CIDR block assigned at creation (e.g., `10.0.0.0/16`). Can add more later, cannot shrink.
- **Subnets**: Subdivisions of the VNet address space. First 4 IPs + last IP in each subnet are reserved by Azure.
- **Region-scoped**: VNets exist in one region. Use VNet Peering or VPN for cross-region.
- **Subscription-scoped**: VNets belong to one subscription.

### Reserved IPs per Subnet (always subtract 5 usable IPs)
| IP | Purpose |
|---|---|
| x.x.x.0 | Network address |
| x.x.x.1 | Default gateway |
| x.x.x.2 | DNS mapping |
| x.x.x.3 | DNS mapping |
| x.x.x.255 | Broadcast |

---

## VNet Peering

| Feature | VNet Peering | Global VNet Peering |
|---|---|---|
| Same region | ✅ | ❌ |
| Cross-region | ❌ | ✅ |
| Latency | Low | Higher |
| Cost | Ingress + Egress | Ingress + Egress |

**Key Facts:**
- Non-transitive by default (A↔B, B↔C does NOT mean A↔C)
- Use **hub-and-spoke** or **Azure Virtual WAN** for transitive routing
- Peering links must be created on BOTH sides
- Cannot overlap address spaces

---

## DNS in VNets

| Option | Use Case |
|---|---|
| Azure-provided DNS (168.63.129.16) | Default, resolves Azure internal names |
| Custom DNS | Point to your own DNS servers |
| Azure Private DNS Zones | Custom domain names within VNet |

### Private DNS Zone Auto-registration
- Link zone to VNet → VMs auto-register their hostname
- One zone can be linked to multiple VNets
- Zone: `privatelink.blob.core.windows.net` used for Private Endpoints

---

## Service Endpoints vs Private Endpoints

| Feature | Service Endpoint | Private Endpoint |
|---|---|---|
| Traffic path | Stays on Azure backbone | Private IP in your VNet |
| Source IP | VNet public IP | Private IP |
| DNS change needed | No | Yes |
| Cost | Free | Per hour + data |
| Network isolation | Partial | Full |

> **Exam tip**: Private Endpoints are preferred for stricter security. Service Endpoints are simpler and free.

---

## Subnet Delegation

Allows a subnet to be dedicated to a specific Azure service.

```
Common delegations:
- Microsoft.Web/serverFarms  → App Service VNet Integration
- Microsoft.Sql/managedInstances → SQL Managed Instance
- Microsoft.ContainerInstance/containerGroups → ACI
```

Only one delegation per subnet. Some services REQUIRE a delegated subnet.

---

## Key CLI Commands

```bash
# Create VNet
az network vnet create \
  --name MyVNet \
  --resource-group MyRG \
  --address-prefix 10.0.0.0/16 \
  --location eastus

# Add subnet
az network vnet subnet create \
  --name MySubnet \
  --vnet-name MyVNet \
  --resource-group MyRG \
  --address-prefix 10.0.1.0/24

# Create VNet peering
az network vnet peering create \
  --name VNet1ToVNet2 \
  --resource-group MyRG \
  --vnet-name VNet1 \
  --remote-vnet VNet2 \
  --allow-vnet-access
```

---

## Common Exam Scenarios

| Scenario | Answer |
|---|---|
| Two VNets can't communicate | Check peering is configured on BOTH sides |
| Need transitive routing between 3+ VNets | Use Azure Firewall in hub VNet or Azure Virtual WAN |
| VM resolves public DNS but not internal | Configure Azure Private DNS Zone |
| Service needs dedicated subnet | Use Subnet Delegation |
| Block all internet traffic from subnet | Route 0.0.0.0/0 to NVA or Azure Firewall |
