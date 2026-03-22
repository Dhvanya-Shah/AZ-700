# Network Monitoring — Cheat Sheet

## Azure Network Watcher

Central hub for network diagnostics and monitoring. **Must be enabled per region.**

### Diagnostic Tools

| Tool | What it Does | Use Case |
|---|---|---|
| **IP Flow Verify** | Tests if traffic is allowed/denied by NSG | "Why can't my VM reach port 443?" |
| **Next Hop** | Shows what next hop a packet takes | "Is my UDR routing correctly?" |
| **Effective Security Rules** | Shows combined NSG rules on a NIC | "What rules actually apply to this VM?" |
| **VPN Diagnostics** | Diagnoses VPN Gateway issues | "Why is my S2S tunnel down?" |
| **Connection Troubleshoot** | Tests TCP connectivity end-to-end | "Can VM-A reach VM-B on port 22?" |
| **NSG Flow Logs** | Logs all traffic through NSGs | Traffic auditing, compliance |
| **Connection Monitor** | Continuous monitoring of connections | Proactive latency/loss alerting |
| **Packet Capture** | Captures packets from a VM NIC | Deep-dive traffic analysis |
| **Topology** | Visual map of VNet resources | Understanding network layout |

---

## NSG Flow Logs

Logs information about IP traffic flowing through NSGs. Stored in Azure Storage.

### Log Format (v2)
```
timestamp, macAddress, category, flowState, srcIP, dstIP, srcPort, dstPort, protocol, packetsSTD, bytesSTD, packetsDTS, bytesDTS
```

Flow States:
- **B** = Begin (new flow)
- **C** = Continue
- **E** = End

### Enabling NSG Flow Logs
```bash
# Create storage account for logs
az storage account create \
  --name nsgflowlogsstorage \
  --resource-group MyRG \
  --sku Standard_LRS

# Enable flow logs on NSG
az network watcher flow-log create \
  --name MyFlowLog \
  --nsg MyNSG \
  --resource-group MyRG \
  --storage-account nsgflowlogsstorage \
  --enabled true \
  --format JSON \
  --log-version 2 \
  --retention 7
```

> **Exam tip**: NSG Flow Logs v2 adds throughput data (bytes/packets). v1 only logs allow/deny. Always use v2.

---

## Traffic Analytics

Built on NSG Flow Logs + Log Analytics. Provides visual dashboards and query-able data.

**Requirements:**
- NSG Flow Logs v2 enabled
- Log Analytics workspace
- Traffic Analytics enabled on the flow log

**What you get:**
- Top talkers (source/destination IPs)
- Malicious traffic detection
- Port usage heatmaps
- Geo-traffic visualization

```bash
# Enable Traffic Analytics on existing flow log
az network watcher flow-log update \
  --name MyFlowLog \
  --nsg MyNSG \
  --resource-group MyRG \
  --workspace MyLogAnalyticsWorkspace \
  --traffic-analytics true \
  --interval 10  # 10 or 60 minutes
```

---

## Connection Monitor

Continuously monitors connectivity between source and destination endpoints.

| Feature | Classic Connection Monitor | Connection Monitor (new) |
|---|---|---|
| Azure VM sources | ✅ | ✅ |
| On-premises sources | ❌ | ✅ (with Arc or agent) |
| VMSS support | ❌ | ✅ |
| Multiple endpoints | ❌ | ✅ |
| Topology view | ❌ | ✅ |

**Metrics captured**: Latency (ms), packet loss (%), checks failed (%).

---

## Azure Monitor for Networks

Unified view in Azure Monitor → Networks blade.

| Section | What It Shows |
|---|---|
| Health | Resource health of network components |
| Metrics | Bandwidth, packet counts, connection stats |
| Alerts | Active alerts on network resources |
| Insights | Topology, flow, dependency maps |

### Key Metrics to Know

**VPN Gateway:**
- `TunnelIngressBytes` / `TunnelEgressBytes`
- `TunnelConnectionStatus` — 0 = disconnected, 1 = connected

**Azure Firewall:**
- `ApplicationRuleHit` / `NetworkRuleHit`
- `ThreatIntelHit`
- `SNATPortUtilization` — watch for SNAT exhaustion

**Application Gateway:**
- `HealthyHostCount` / `UnhealthyHostCount`
- `TotalRequests`, `FailedRequests`
- `ResponseStatus` — filter by 5xx for errors

**Load Balancer:**
- `DipAvailability` — backend health probe status
- `VipAvailability` — data path availability
- `SnatConnectionCount`

---

## Azure Monitor Alerts for Networking

```bash
# Example: Alert when VPN tunnel disconnects
az monitor metrics alert create \
  --name vpn-tunnel-down \
  --resource-group MyRG \
  --scopes /subscriptions/{sub}/resourceGroups/MyRG/providers/Microsoft.Network/virtualNetworkGateways/MyVPNGW \
  --condition "avg TunnelConnectionStatus < 1" \
  --window-size 5m \
  --evaluation-frequency 1m \
  --severity 1 \
  --action MyActionGroup
```

---

## Diagnostic Logs (Resource Logs)

Enable on individual resources → send to Log Analytics, Storage, or Event Hub.

| Resource | Key Log Categories |
|---|---|
| Azure Firewall | `AzureFirewallNetworkRule`, `AzureFirewallApplicationRule` |
| App Gateway | `ApplicationGatewayAccessLog`, `ApplicationGatewayFirewallLog` |
| VPN Gateway | `GatewayDiagnosticLog`, `TunnelDiagnosticLog` |
| NSG | `NetworkSecurityGroupEvent`, `NetworkSecurityGroupRuleCounter` |
| Load Balancer | `LoadBalancerAlertEvent`, `LoadBalancerProbeHealthStatus` |

### Useful KQL Queries

```kql
// Azure Firewall denied traffic
AzureDiagnostics
| where Category == "AzureFirewallNetworkRule"
| where msg_s contains "Deny"
| project TimeGenerated, msg_s
| order by TimeGenerated desc

// VPN tunnel status over time
AzureMetrics
| where MetricName == "TunnelConnectionStatus"
| summarize avg(Average) by bin(TimeGenerated, 5m), Resource
| render timechart

// NSG flow log denied traffic
AzureNetworkAnalytics_CL
| where FlowStatus_s == "D"
| summarize count() by SrcIP_s, DestPort_d
| order by count_ desc
```

---

## Common Exam Scenarios

| Scenario | Tool |
|---|---|
| VM can't reach a port — why? | IP Flow Verify |
| Traffic not following UDR | Next Hop |
| Which NSG rules apply to this NIC? | Effective Security Rules |
| S2S VPN tunnel keeps dropping | VPN Diagnostics |
| Monitor latency between two VMs continuously | Connection Monitor |
| Audit all traffic flows across VNet | NSG Flow Logs v2 + Traffic Analytics |
| VPN gateway disconnected alert | Azure Monitor Metrics Alert |
| Investigate firewall block | Azure Firewall Diagnostic Logs → Log Analytics |
