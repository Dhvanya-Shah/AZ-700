# Network Security — Cheat Sheet

## Network Security Groups (NSG)

NSGs filter traffic at the **subnet** or **NIC** level using 5-tuple rules.

### Rule Properties
| Field | Description |
|---|---|
| Priority | 100–4096. Lower number = higher priority. Processed in order. |
| Source/Destination | IP, CIDR, Service Tag, or ASG |
| Protocol | TCP, UDP, ICMP, Any |
| Port | Single, range, or `*` |
| Action | Allow or Deny |

### Default Rules (cannot be deleted, only overridden)
| Priority | Name | Direction | Action |
|---|---|---|---|
| 65000 | AllowVnetInBound | Inbound | Allow |
| 65001 | AllowAzureLoadBalancerInBound | Inbound | Allow |
| 65500 | DenyAllInBound | Inbound | Deny |
| 65000 | AllowVnetOutBound | Outbound | Allow |
| 65001 | AllowInternetOutBound | Outbound | Allow |
| 65500 | DenyAllOutBound | Outbound | Deny |

### Service Tags (common ones)
| Tag | Meaning |
|---|---|
| `VirtualNetwork` | All VNet and peered VNet address spaces |
| `AzureLoadBalancer` | Azure health probe source IP (168.63.129.16) |
| `Internet` | All public IPs not part of VirtualNetwork |
| `Storage` | Azure Storage public IPs |
| `AzureMonitor` | Azure Monitor endpoints |
| `AppService` | App Service outbound IPs |

> **Exam tip**: If you block all outbound traffic, you MUST allow `AzureLoadBalancer` inbound or load balancer health probes will fail.

---

## Application Security Groups (ASG)

Group VMs logically and reference in NSG rules without managing IP lists.

```
Instead of:  Source = 10.0.1.4, 10.0.1.5, 10.0.1.6
Use:         Source = ASG-WebTier
```

- VMs can belong to multiple ASGs
- ASG must be in the same VNet as the NIC
- Simplifies NSG rules for dynamic environments

---

## Azure Firewall

Managed, stateful cloud-native firewall. Fully qualified domain name (FQDN) filtering.

### Tiers
| Feature | Standard | Premium |
|---|---|---|
| Network rules | ✅ | ✅ |
| Application rules (FQDN) | ✅ | ✅ |
| TLS Inspection | ❌ | ✅ |
| IDPS (Intrusion Detection) | ❌ | ✅ |
| URL filtering | ❌ | ✅ |
| Web categories | ❌ | ✅ |

### Rule Types (processed in order)
1. **DNAT Rules** — Inbound, translate public IP → private IP (e.g., expose internal server)
2. **Network Rules** — Layer 4, IP + port based
3. **Application Rules** — Layer 7, HTTP/HTTPS + FQDN based

> **Exam tip**: Application rules take precedence over network rules for HTTP/HTTPS traffic.

### Forced Tunneling
Route all internet-bound traffic through Azure Firewall:
- Create UDR with `0.0.0.0/0 → Azure Firewall private IP`
- Apply to all subnets (except GatewaySubnet and AzureFirewallSubnet)

---

## Azure DDoS Protection

| Plan | Coverage | Cost |
|---|---|---|
| **Basic** | Infrastructure-level, automatic | Free |
| **Standard** | Resource-level, per VNet, SLA, telemetry | ~$2,944/month per plan |
| **IP Protection** | Per public IP protection | Per-IP pricing |

DDoS Standard covers all resources in protected VNets. Includes adaptive tuning, attack analytics, and rapid response support.

---

## Azure Bastion

Browser-based SSH/RDP to VMs without public IPs or open ports.

### SKUs
| Feature | Basic | Standard |
|---|---|---|
| SSH/RDP via portal | ✅ | ✅ |
| Native client support | ❌ | ✅ |
| IP-based connection | ❌ | ✅ |
| Tunnel to custom ports | ❌ | ✅ |
| Shareable links | ❌ | ✅ |

**Subnet requirement**: Must be named **AzureBastionSubnet**, minimum **/26**

---

## Key Security Decision Matrix

| Requirement | Solution |
|---|---|
| Filter traffic between subnets | NSG |
| Group VMs for NSG rules | ASG |
| FQDN-based filtering | Azure Firewall |
| TLS inspection / IDPS | Azure Firewall Premium |
| DDoS protection with SLA | DDoS Standard |
| Secure remote access, no public IP on VM | Azure Bastion |
| Block inbound to subnet except specific ports | NSG inbound rules |
