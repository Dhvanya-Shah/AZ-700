# AZ-700: Azure Network Engineer Associate — Study Repo

A hands-on study repository for the **AZ-700** certification exam covering Azure networking concepts, infrastructure-as-code examples, and lab exercises.

---

## 📋 Exam Overview

| Detail | Info |
|---|---|
| **Exam** | AZ-700: Designing and Implementing Microsoft Azure Networking Solutions |
| **Passing Score** | 700 / 1000 |
| **Duration** | 100 minutes |
| **Format** | Multiple choice, case studies, drag-and-drop |
| **Official Docs** | [Microsoft Learn AZ-700](https://learn.microsoft.com/en-us/certifications/exams/az-700/) |

---

## 📚 Exam Domain Breakdown

| Domain | Weight |
|---|---|
| Design, implement, and manage hybrid networking | ~20% |
| Design and implement core networking infrastructure | ~20% |
| Design and implement routing | ~15% |
| Secure and monitor networks | ~15% |
| Design and implement private access to Azure services | ~15% |
| Design and implement Azure load balancing solutions | ~15% |

---

## 📁 Repo Structure

```
az-700-repo/
├── study-notes/               # Markdown cheat sheets per topic
│   ├── 01-virtual-networks/
│   ├── 02-hybrid-connectivity/
│   ├── 03-routing/
│   ├── 04-load-balancing/
│   ├── 05-network-security/
│   ├── 06-private-access/
│   └── 07-monitoring/
├── labs/                      # Step-by-step hands-on labs
│   ├── 01-vnet-setup/
│   ├── 02-vpn-gateway/
│   ├── 03-expressroute/
│   ├── 04-load-balancer/
│   ├── 05-firewall/
│   └── 06-private-endpoint/
├── iac/                       # Infrastructure as Code
│   ├── terraform/
│   │   ├── modules/
│   │   └── examples/
│   └── bicep/
│       ├── modules/
│       └── examples/
└── quizzes/                   # Practice questions per domain
```

---

## 🚀 Getting Started

### Prerequisites
- [Azure Free Account](https://azure.microsoft.com/free/) (required for labs)
- [Azure CLI](https://learn.microsoft.com/en-us/cli/azure/install-azure-cli)
- [Terraform](https://developer.hashicorp.com/terraform/install) >= 1.5
- [Bicep CLI](https://learn.microsoft.com/en-us/azure/azure-resource-manager/bicep/install)

### Setup
```bash
# Login to Azure
az login

# Set your subscription
az account set --subscription "<your-subscription-id>"

# Verify
az account show
```

---

## 📖 Study Resources

| Resource | Type | Cost |
|---|---|---|
| [Microsoft Learn AZ-700 Path](https://learn.microsoft.com/en-us/training/paths/design-implement-microsoft-azure-networking-solutions-az-700/) | Course | Free |
| [John Savill AZ-700 Study Cram](https://www.youtube.com/watch?v=nVZYDhB_M64) | Video | Free |
| [Microsoft Practice Assessment](https://learn.microsoft.com/en-us/certifications/practice-assessments-for-microsoft-certifications) | Quiz | Free |
| Whizlabs AZ-700 | Practice Exams | Paid |
| Scott Duffy - Udemy AZ-700 | Video + Labs | Paid |

---

## ⚠️ Cost Warning

Always run `terraform destroy` or delete resource groups after labs to avoid unexpected Azure charges. Labs are designed to use free-tier or low-cost resources wherever possible.
