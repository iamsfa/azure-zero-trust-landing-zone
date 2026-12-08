# Zero-Trust Hub-and-Spoke Azure Landing Zone (Terraform + OIDC CI/CD)
![CI - Terraform Validate & Security Scan](https://github.com/iamsfa/azure-zero-trust-landing-zone/actions/workflows/ci-validate.yml/badge.svg)

An enterprise-grade **Microsoft Azure Landing Zone** built with modular **Terraform** and automated through **keyless GitHub Actions OIDC pipelines**. Designed around Microsoft's Cloud Adoption Framework (CAF), this architecture isolates platform security services in a central Hub VNet while enforcing forced-tunneling egress, micro-segmented NSGs, Private Endpoints, and Shift-Left DevSecOps validation across Production and Non-Production Spokes.

---

## Architecture Overview

```text
                           ┌──────────────────────────────────────────────────┐
                           │         GitHub Actions (Keyless OIDC)            │
                           │  CI: fmt + validate + Checkov (PR Gate)          │
                           │  CD: OIDC Plan -> Manual Approval -> Apply       │
                           └────────────────────────┬─────────────────────────┘
                                                    │ Federated JWT (No Client Secrets)
                                                    ▼
┌─────────────────────────────────────────────────────────────────────────────────────────────────┐
│                            HUB VIRTUAL NETWORK (10.0.0.0/16)                                    │
│                                                                                                 │
│  ┌──────────────────────┐  ┌──────────────────────┐  ┌──────────────────┐  ┌─────────────────┐  │
│  │ AzureFirewallSubnet  │  │  AzureBastionSubnet  │  │  GatewaySubnet   │  │ snet-hub-shared │  │
│  │     10.0.1.0/26      │  │     10.0.2.0/26      │  │   10.0.3.0/27    │  │   10.0.4.0/24   │  │
│  │  Azure Firewall      │  │   Azure Bastion      │  │  (Hybrid VPN /   │  │ Key Vault (PE)  │  │
│  │  (10.0.1.4 + Deny)   │  │  (Zero Public IPs)   │  │   ExpressRoute)  │  │ Private DNS     │  │
│  └──────────┬───────────┘  └──────────────────────┘  └──────────────────┘  └─────────────────┘  │
│             │ Diagnostics & Audit Logs ──► Log Analytics Workspace + Azure Policy Guardrails    │
└─────────────┼─────────────────────────────────────────────────────────┬─────────────────────────┘
              │ Bidirectional VNet Peering (Allow Forwarded Traffic)    │
              │ Forced Tunneling UDR: 0.0.0.0/0 -> 10.0.1.4             │
    ┌─────────▼─────────────────────────┐                 ┌─────────────▼─────────────────────────┐
    │    PROD SPOKE (10.10.0.0/16)      │                 │   NON-PROD SPOKE (10.20.0.0/16)       │
    │  • snet-prod-web-01  (10.10.1/24) │                 │  • snet-nonprod-web-01  (10.20.1/24)  │
    │  • snet-prod-app-01  (10.10.2/24) │                 │  • snet-nonprod-app-01  (10.20.2/24)  │
    │  • snet-prod-data-01 (10.10.3/24) │                 │  • snet-nonprod-data-01 (10.20.3/24)  │
    │  • snet-prod-pe-01   (10.10.4/24) │                 │  • snet-nonprod-pe-01   (10.20.4/24)  │
    └───────────────────────────────────┘                 └───────────────────────────────────────┘
```

---

## Key Security & Engineering Highlights

* **Blast-Radius State Isolation:** Three separate remote state stacks (`hub/network.tfstate`, `nonprod/spoke.tfstate`, `prod/spoke.tfstate`) backed by Azure Blob Storage with **Entra ID RBAC only** (Storage Account Shared Keys disabled) and cross-stack wiring via `terraform_remote_state`.
* **Zero-Secret CI/CD (OIDC):** Eliminates long-lived `AZURE_CLIENT_SECRET` credentials using GitHub OpenID Connect Federated Identity Credentials scoped per GitHub Environment.
* **Shift-Left DevSecOps Gate:** Every Pull Request runs `terraform fmt -check`, offline `terraform init -backend=false`, `terraform validate`, and **Checkov** IaC security scanning across all environments before merge.
* **Forced-Tunneling Egress Inspection:** Spoke workload subnets (`web`, `app`, `data`) attach a User-Defined Route (`0.0.0.0/0` -> Hub Firewall `10.0.1.4`) with BGP propagation disabled and Firewall Threat Intelligence set to `Deny`.
* **Micro-Segmented NSGs:** Explicit tier-to-tier allow rules (`Web -> App:443`, `App -> Data:1433`) with explicit `DenyAllOtherInbound` at priority `4096`.
* **Private-Only Key Vault & Governance:** Azure Key Vault enforces Entra ID RBAC, Purge Protection, 90-day Soft Delete, Private Endpoint isolation, Private DNS resolution across all VNets, centralized Log Analytics diagnostics, and Azure Policy guardrails.

---

## Non-Overlapping CIDR Plan

| VNet | Address Space | Subnets | Purpose |
| :--- | :--- | :--- | :--- |
| **Hub** | `10.0.0.0/16` | `10.0.1.0/26`, `10.0.2.0/26`, `10.0.3.0/27`, `10.0.4.0/24` | Firewall, Bastion, GatewaySubnet, Shared Private Endpoints |
| **Prod Spoke** | `10.10.0.0/16` | `10.10.1.0/24` – `10.10.4.0/24` | Isolated Web, App, Data, and Private Endpoint tiers |
| **Non-Prod Spoke** | `10.20.0.0/16` | `10.20.1.0/24` – `10.20.4.0/24` | Mirrored Dev/Test Web, App, Data, and Private Endpoint tiers |

---

## Repository Structure

```text
├── .github/workflows/
│   ├── ci-validate.yml          # PR & Push Shift-Left Gate: fmt, validate, Checkov
│   ├── cd-deploy.yml            # OIDC Plan + Artifact Upload + Approval-Gated Apply
│   └── cd-destroy.yml           # Confirmation-Gated Cost-Control Teardown
├── bootstrap/
│   └── setup-remote-state.sh    # One-time Azure CLI script for State Storage & OIDC Trust
├── modules/
│   ├── hub-network/             # Hub VNet, Firewall + Policy, Bastion, Hub NSGs
│   ├── spoke-network/           # Spoke VNet, 4 Subnets, Tier NSGs, Forced UDR, Peering
│   └── security-governance/     # Log Analytics, Private Key Vault, DNS Zone, Azure Policy
├── environments/
│   ├── hub/                     # Isolated Hub Platform State Stack
│   ├── nonprod/                 # Isolated Non-Prod Spoke Stack
│   └── prod/                    # Isolated Prod Spoke Stack
├── docs/
│   └── design-decisions.md      # Architecture Decision Records (ADRs)
├── .checkov.yaml
└── .gitignore
```

---

## Quick Start Guide

### 1. Run Shift-Left Validation Locally (Zero Azure Cost)
Verify formatting and syntax across all three stacks without needing an active Azure subscription:

```bash
terraform fmt -check -recursive

for env in hub nonprod prod; do
  (cd environments/$env && terraform init -backend=false && terraform validate)
done
```

### 2. Push to GitHub & Trigger Automated CI
Push this repository to GitHub (`main` branch). The **CI - Terraform Validate & Security Scan** workflow runs automatically across `hub`, `nonprod`, and `prod`—giving you green CI + Checkov security badges immediately without live cloud spend.

### 3. Optional Live Azure Deployment (OIDC)
1. Edit `GITHUB_OWNER`, `GITHUB_REPO`, and `STORAGE_ACCOUNT` (globally unique) inside `bootstrap/setup-remote-state.sh` and update `storage_account_name` in `environments/*/backend.tf` and `environments/{nonprod,prod}/variables.tf`.
2. Run `bash bootstrap/setup-remote-state.sh` after `az login`.
3. Add `AZURE_CLIENT_ID`, `AZURE_TENANT_ID`, and `AZURE_SUBSCRIPTION_ID` to **GitHub Repository Secrets**.
4. Create 6 GitHub Environments (`hub-plan`, `hub-apply`, `nonprod-plan`, `nonprod-apply`, `prod-plan`, `prod-apply`) and enable **Required Reviewers** on `*-apply`.
5. Run **Actions -> CD - Azure OIDC Deploy** in order: `hub` -> `nonprod` -> `prod`.
6. When finished testing, run **CD - Azure OIDC Destroy** in reverse order (`prod` -> `nonprod` -> `hub`) to avoid ongoing Azure Firewall and Bastion hourly costs.

---

## Design Trade-Offs
See [`docs/design-decisions.md`](docs/design-decisions.md) for detailed Architecture Decision Records covering state isolation, OIDC authentication, forced tunneling, and private Key Vault design.
