# Routing — Cheat Sheet

## How Azure Routing Works

Every subnet has an implicit route table. Azure evaluates routes in this order:

1. **User Defined Routes (UDR)** — highest priority
2. **BGP routes** (learned from VPN/ExpressRoute gateway)
3. **System routes** — lowest priority

> **Key rule**: The most specific route (longest prefix match) always wins, regardless of source.

---

## System Routes (Auto-created, Cannot Delete)

Azure automatically creates these for every subnet:

| Address Prefix | Next Hop | Notes |
|---|---|---|
| VNet address space | VNet Local | All traffic within VNet |
| Peered VNet prefixes | VNet Local | Added when peering is created |
| 0.0.0.0/0 | Internet | Default internet egress |
| 10.0.0.0/8, 172.16.0.0/12, 192.168.0.0/16 | None | RFC 1918 dropped unless overridden |

Azure automatically creates system routes for:
- Local VNet address space
- Peered VNet address spaces
- Default route to Internet (0.0.0.0/0)
- Routes to Azure service prefixes

---

## User Defined Routes (UDR)

Override system routes to control traffic flow.

### Next Hop Types
| Type | Description |
|---|---|
| `VirtualAppliance` | Route to NVA or Azure Firewall private IP |
| `VirtualNetworkGateway` | Route to VPN or ExpressRoute gateway |
| `VnetLocal` | Stay within the VNet |
| `Internet` | Route to public internet |
| `None` | Drop traffic (black hole) |

### Common UDR Pattern (Force Tunneling via Firewall)
```
Subnet Route Table:
  0.0.0.0/0 → VirtualAppliance (Firewall IP: 10.0.2.4)
  10.0.0.0/8 → VirtualAppliance (Firewall IP)
```

> **Exam tip**: Set `Disable BGP route propagation = true` on route tables attached to spoke subnets when using forced tunneling, to prevent on-premises routes from overriding your UDRs.

---

## BGP (Border Gateway Protocol)

Dynamic routing protocol used with VPN Gateways and ExpressRoute.

| Use Case | Benefit |
|---|---|
| Multiple S2S tunnels | Auto-failover between paths |
| ExpressRoute | Required for route exchange |
| Active-active VPN | Automatic path selection |
| Complex topologies | Avoid manual route table maintenance |

**Azure BGP ASN**: 65515 (default, can be changed)  
**On-premises BGP ASN**: Must be different from Azure ASN

---

## Route Priority (Highest to Lowest)

1. UDR (User Defined Routes) — highest priority
2. BGP routes
3. System routes — lowest priority

> **Key**: More specific routes always win over less specific ones regardless of source.

---

## Private DNS and Routing

When using Private Endpoints, DNS resolution must route queries to Azure's private DNS:
- Conditional forwarder on on-prem DNS → `168.63.129.16`
- Or use Azure Private Resolver for hybrid DNS

### Azure Private DNS Resolver
| Component | Purpose |
|---|---|
| Inbound Endpoint | On-prem DNS forwards queries → Azure |
| Outbound Endpoint | Azure DNS forwards queries → On-prem |

Requires dedicated subnets with `/28` minimum delegation.

---

## BGP Route Propagation Setting

Each route table has a toggle: **Propagate gateway routes**
- `Enabled` (default): On-prem routes learned via BGP are injected into the subnet
- `Disabled`: BGP routes are NOT injected — use this on spoke subnets with forced tunneling UDRs

> **Exam tip**: Always disable BGP propagation on route tables used for forced tunneling. Otherwise on-prem BGP routes can bypass your firewall.

---

## Azure Route Server

Enables dynamic BGP route exchange between NVAs and Azure — without manual UDRs.

| Property | Detail |
|---|---|
| Subnet name | Must be `RouteServerSubnet`, minimum /27 |
| Purpose | NVA advertises routes to Azure via BGP automatically |
| Data plane | Does NOT carry data traffic — routing info only |
| Branch-to-branch | Enables transit between S2S VPN and ExpressRoute via NVA |

---

## BGP Key Facts

| Property | Value |
|---|---|
| Azure default ASN | 65515 |
| Reserved ASNs (do not use on-prem) | 65515–65520, 12076 |
| Required for ExpressRoute | Yes — mandatory |
| Required for S2S VPN | No — optional but recommended for active-active |

### VPN + ExpressRoute Coexistence Route Preference
1. ExpressRoute (preferred by default for equal or less-specific prefixes)
2. VPN (failover)

To force VPN preference for specific prefixes, override with UDRs.

---

## Viewing Effective Routes (Troubleshooting)

```bash
# Shows merged result of system + BGP + UDR routes on a NIC
az network nic show-effective-route-table \
  --name myNic \
  --resource-group myRG \
  --output table
```

Also available in Portal: VM → Networking → NIC → Effective routes

---

## Common Exam Scenarios

| Scenario | Solution |
|---|---|
| Spoke VM bypassing firewall | UDR 0.0.0.0/0 → Firewall; disable BGP propagation |
| On-prem can't resolve private endpoint FQDN | Conditional forwarder → Azure Private DNS Resolver inbound endpoint |
| Dynamic route exchange with NVA | Deploy Azure Route Server |
| Traffic between two spokes failing | UDR in each spoke routing other spoke prefix → Hub Firewall |
| Unexpected routing path on a VM | `az network nic show-effective-route-table` |
| Block traffic to a specific IP range | UDR with next-hop type `None` (black hole) |
