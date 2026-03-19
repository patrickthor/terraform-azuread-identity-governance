---
inclusion: auto
---

# Technology Stack

## Infrastructure as Code

- Terraform >= 1.5
- AzureRM backend on Azure Storage (shared with github-runners)
- Three providers:
  - `azuread` ~> 3.7 — access packages, catalogs, security groups, PIM/PAM, directory roles
  - `msgraph` ~> 0.3 — access review definitions
  - `azapi` ~> 2.0 — Azure RBAC role assignments (deterministic UUID)

## Entra ID / Microsoft Graph Resources

- Access package catalogs and access packages
- Access package assignment policies
- Catalog and package resource associations
- Access review definitions (via Microsoft Graph)
- Security groups (optionally role-assignable)
- PIM eligibility and assignment schedules
- Directory role assignments
- Azure RBAC role assignments

## Authentication

- OIDC federation for GitHub Actions CI/CD via user-assigned managed identity (no secrets, no extractable credentials)
- Managed identity created by bootstrap module (`bootstrap/` using [`terraform-azurerm-workload-identity`](https://github.com/patrickthor/terraform-azurerm-workload-identity))
- Microsoft Graph application permissions assigned via companion script:
  - `EntitlementManagement.ReadWrite.All`
  - `AccessReview.ReadWrite.All`
  - `PrivilegedEligibilitySchedule.ReadWrite.AzureADGroup` (if PAM used)
  - `PrivilegedAssignmentSchedule.ReadWrite.AzureADGroup` (if PAM used)

## Common Commands

### Terraform Operations

```bash
# Initialize with remote backend
terraform init -backend-config=backend.hcl

# Plan changes
terraform plan -var-file=terraform.tfvars

# Apply infrastructure
terraform apply -var-file=terraform.tfvars

# View outputs
terraform output
```



## CI/CD

GitHub Actions workflow:
- `deploy.yml`: Plan → Apply with production environment gate (OIDC auth, self-hosted runners)

## Naming Conventions

No Azure CAF naming applies — all resources are Entra ID / Microsoft Graph objects using `display_name` fields. Map keys in `terraform.tfvars` serve as stable Terraform state identifiers. The double-dash `--` is reserved as an internal composite key separator.
