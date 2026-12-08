# Architecture Decision Records (ADRs)

This document captures the production trade-offs behind the **Zero-Trust Hub-and-Spoke Azure Landing Zone**—designed to answer real-world cloud architecture and interview deep-dive questions.

---

## ADR-01: Directory-Based State Isolation vs. Terraform CLI Workspaces
* **Decision:** Separate root directories (`environments/hub`, `environments/nonprod`, `environments/prod`), each pointing to an isolated Azure Storage state key (`hub/network.tfstate`, `nonprod/spoke.tfstate`, `prod/spoke.tfstate`).
* **Why:** CLI workspaces share a single directory and backend config, making it easy for an operator to accidentally run `terraform apply` or `destroy` against `prod` while believing they are in `nonprod`. Directory isolation enforces explicit folder separation, independent approval gates in GitHub Environments, and smaller blast radius.

## ADR-02: Keyless GitHub Actions OIDC vs. Static Service Principal Secrets
* **Decision:** Authenticate CI/CD pipelines to Microsoft Entra ID via **Workload Identity Federation (OIDC)** (`ARM_USE_OIDC=true`) and Entra ID Blob RBAC (`use_azuread_auth=true`) with storage account shared keys disabled.
* **Why:** Static `AZURE_CLIENT_SECRET` credentials expire, require manual rotation, and create severe lateral-movement risk if leaked. OIDC issues short-lived tokens scoped specifically to repository + GitHub Environment claims (`repo:<owner>/<repo>:environment:prod-apply`).

## ADR-03: Centralized Azure Firewall + Forced Tunneling (`0.0.0.0/0` UDR)
* **Decision:** Route all spoke workload subnet egress through the Hub Azure Firewall (`10.0.1.4`) using User-Defined Routes with `bgp_route_propagation_enabled = false`, paired with `Threat Intelligence = Deny` and DNS Proxy enabled.
* **Why:** Prevents compromised workloads from silently exfiltrating data directly to the internet via Azure's default outbound access, centralizes L4/L7 inspection and logging into Log Analytics, and ensures non-transitive spoke-to-spoke traffic is explicitly audited.

## ADR-04: Shared Hub Azure Bastion vs. Public IPs on Workload VMs
* **Decision:** Deploy a single `Standard` SKU Azure Bastion (`tunneling_enabled = true`) in the Hub VNet to serve all peered spokes.
* **Why:** Eliminates public IPs and open SSH (22) / RDP (3389) ports on every spoke VM while avoiding the cost of deploying Bastion redundantly in every workload VNet.

## ADR-05: Zero-Trust Key Vault (Entra ID RBAC + Private Endpoint)
* **Decision:** Disable public network access on Key Vault, enforce `rbac_authorization_enabled = true` and `purge_protection_enabled = true`, and expose access solely through a Private Endpoint + Private DNS Zone (`privatelink.vaultcore.azure.net`) linked to Hub, Non-Prod, and Prod VNets.
* **Why:** Prevents secret exfiltration over public endpoints, aligns with Azure's modern RBAC authorization model over legacy Access Policies, and protects against accidental permanent deletion.
