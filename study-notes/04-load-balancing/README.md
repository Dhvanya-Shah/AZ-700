# Load Balancing — Cheat Sheet

## Azure Load Balancer (Layer 4)

Distributes TCP/UDP traffic across backend pool instances.

### SKUs
| Feature | Basic | Standard |
|---|---|---|
| SLA | None | 99.99% |
| Backend pool | Up to 300 | Up to 1000 |
| HTTPS health probes | ❌ | ✅ |
| Availability Zones | ❌ | ✅ |
| Outbound rules | ❌ | ✅ |
| Multiple frontends | ❌ | ✅ |
| Secure by default | ❌ | ✅ (closed to inbound) |

> **Exam tip**: Basic SKU is being retired. Always use Standard for new deployments.

### Components
- **Frontend IP**: Public or private IP that receives traffic
- **Backend Pool**: VMs or scale set instances
- **Health Probe**: HTTP, HTTPS, or TCP check to detect unhealthy instances
- **Load Balancing Rule**: Maps frontend port → backend port
- **Outbound Rule**: Controls SNAT for outbound internet traffic (Standard only)

### Session Persistence (Affinity)
| Mode | Hash Input |
|---|---|
| None (default) | 5-tuple: source IP, source port, dest IP, dest port, protocol |
| Client IP | 2-tuple: source IP + dest IP |
| Client IP + Protocol | 3-tuple: source IP + dest IP + protocol |

---

## Application Gateway (Layer 7)

Web traffic load balancer with URL-based routing, SSL termination, WAF.

### SKUs
| Feature | Standard v2 | WAF v2 |
|---|---|---|
| URL routing | ✅ | ✅ |
| SSL termination | ✅ | ✅ |
| Autoscaling | ✅ | ✅ |
| Zone redundancy | ✅ | ✅ |
| WAF | ❌ | ✅ |

### Routing Rules
- **Basic**: All requests → single backend pool
- **Path-based**: `/images/*` → image pool, `/api/*` → API pool
- **Multi-site**: `app1.contoso.com` → pool1, `app2.contoso.com` → pool2

### WAF Modes
- **Detection**: Logs threats, doesn't block
- **Prevention**: Blocks threats based on OWASP rule sets (3.0, 3.1, 3.2)

---

## Azure Front Door (Global Layer 7)

Global HTTP/HTTPS load balancer with CDN, WAF, and acceleration.

### Tiers
| Feature | Standard | Premium |
|---|---|---|
| CDN | ✅ | ✅ |
| WAF | ✅ (custom rules) | ✅ (managed rulesets) |
| Private Link origins | ❌ | ✅ |
| Bot protection | ❌ | ✅ |
| Security reports | ❌ | ✅ |

### Routing Methods
- **Latency**: Route to lowest latency origin
- **Priority**: Primary/failover
- **Weighted**: Distribute percentage of traffic
- **Session affinity**: Stick user to same origin

---

## Traffic Manager (DNS-based Global LB)

DNS-level traffic routing — NOT a proxy, clients connect directly to endpoints.

### Routing Methods
| Method | Use Case |
|---|---|
| Priority | Primary/failover endpoints |
| Weighted | A/B testing, gradual rollout |
| Performance | Route to lowest latency region |
| Geographic | Route based on user's geography (compliance) |
| Multivalue | Return multiple healthy endpoints (UDP/TCP apps) |
| Subnet | Map source IP ranges to specific endpoints |

> **Exam tip**: Traffic Manager works at DNS level — there's no proxy. If an endpoint goes down after DNS resolution, users see the failure. TTL affects failover speed.

---

## Choosing the Right Load Balancer

| Requirement | Solution |
|---|---|
| Balance TCP/UDP traffic within a region | Azure Load Balancer |
| HTTP/HTTPS routing within a region | Application Gateway |
| SSL termination + WAF | Application Gateway WAF v2 |
| Global HTTP routing + CDN | Azure Front Door |
| Global routing for non-HTTP (TCP/UDP) | Traffic Manager |
| Route based on URL path | Application Gateway |
| Route based on geography | Traffic Manager (Geographic) |
| Backend is private (no public IP) | Application Gateway or Front Door Premium (Private Link) |
