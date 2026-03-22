# Hybrid Connectivity — Cheat Sheet

## VPN Gateway

### SKUs Comparison
| SKU | Max Throughput | Max S2S Tunnels | Zone Redundant |
|---|---|---|---|
| Basic | 100 Mbps | 10 | ❌ |
| VpnGw1 | 650 Mbps | 30 | ❌ |
| VpnGw2 | 1 Gbps | 30 | ❌ |
| VpnGw3 | 1.25 Gbps | 30 | ❌ |
| VpnGw1AZ | 650 Mbps | 30 | ✅ |
| VpnGw2AZ | 1 Gbps | 30 | ✅ |

> **Exam tip**: Basic SKU does NOT support BGP, active-active, or P2S IKEv2.

### VPN Types
- **Route-based**: Supports IKEv2, recommended for most scenarios, required for P2S
- **Policy-based**: Legacy, IKEv1 only, max 1 tunnel, limited use cases

### Gateway Subnet
- Must be named exactly **GatewaySubnet**
- Minimum **/27** recommended (Microsoft now recommends /27 or larger)
- No other resources should be deployed in this subnet

---

## Site-to-Site (S2S) VPN

```
On-premises ←→ VPN Device ←→ [Internet] ←→ Azure VPN Gateway ←→ VNet
```

**Requirements:**
- Public IP on on-premises VPN device
- Shared key (PSK) for IKE authentication
- Non-overlapping address spaces

### Active-Active vs Active-Passive
| Mode | Availability | Requires |
|---|---|---|
| Active-Passive | 99.9% SLA | Default, single tunnel |
| Active-Active | 99.95% SLA | Two public IPs, BGP recommended |

---

## Point-to-Site (P2S) VPN

Individual client devices connecting to Azure VNet.

### Authentication Options
| Method | Use Case |
|---|---|
| Certificate | Most common, client cert issued from root CA |
| Azure AD (Entra ID) | Modern auth, supports MFA, OpenVPN only |
| RADIUS | Integrate with existing on-prem auth |

### Tunnel Protocols
- **OpenVPN (SSL/TLS)**: Port 443, works through most firewalls
- **SSTP**: Windows only, port 443
- **IKEv2**: macOS/iOS, fast reconnect

---

## ExpressRoute

Dedicated private connection from on-premises to Azure via a connectivity provider.

```
On-premises ←→ Provider Edge ←→ Microsoft Edge ←→ Azure
```

### Circuit SKUs
| SKU | Connectivity | Global Reach |
|---|---|---|
| Local | Same metro region | ❌ |
| Standard | All regions in geo-political area | ❌ |
| Premium | All Azure regions globally | ✅ (add-on) |

### Peering Types
| Type | Purpose |
|---|---|
| **Azure Private Peering** | Access Azure VNets (VMs, internal services) |
| **Microsoft Peering** | Access Microsoft 365, Azure public services |

> **Exam tip**: Azure Public Peering has been deprecated. Only Private + Microsoft Peering exist now.

### ExpressRoute + VPN Coexistence
- Use **ExpressRoute** as primary path
- Use **VPN** as failover
- Requires **VpnGw** (not Basic) and **ExpressRoute Gateway** in same or different VNet

---

## Azure Virtual WAN

Managed hub-and-spoke network service. Replaces manual peering at scale.

| Feature | Basic vWAN | Standard vWAN |
|---|---|---|
| S2S VPN | ✅ | ✅ |
| P2S VPN | ❌ | ✅ |
| ExpressRoute | ❌ | ✅ |
| VNet-to-VNet transit | ❌ | ✅ |
| Azure Firewall in hub | ❌ | ✅ (Secured Hub) |

**Secured Virtual Hub** = Virtual WAN Hub + Azure Firewall

---

## Key Decision Matrix

| Requirement | Solution |
|---|---|
| < 100 Mbps, simple setup | S2S VPN, Basic SKU |
| High availability VPN | Active-Active VPN Gateway |
| Individual remote users | P2S VPN |
| > 1 Gbps dedicated bandwidth | ExpressRoute |
| Consistent latency to Azure | ExpressRoute |
| Multiple branches connecting to Azure | Virtual WAN |
| SLA for hybrid connectivity | ExpressRoute (99.95%) |
