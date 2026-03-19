---
inclusion: auto
---

# Project Structure

## Root Module (Thin Wrapper)

The root directory is a passthrough wrapper used by this repo's CI/CD pipeline. External consumers reference `modules/identity-governance` directly.

```
main.tf                          # Calls modules/identity-governance with all variables
variables.tf                     # Root variables forwarded to module
outputs.tf                       # Root outputs passed through from module
versions.tf                      # Backend (azurerm) + version constraints
backend.hcl.example              # Template for backend configuration
```

## Bootstrap

One-time setup for the CI/CD managed identity. Uses local state by design.

```
bootstrap/
  main.tf                        # Calls modules/bootstrap
  variables.tf                   # Bootstrap-specific variables
  outputs.tf                     # Client ID, principal ID, tenant ID
  versions.tf                    # No backend (local state)
  terraform.tfvars.example       # Variable template
  grant-graph-permissions.sh     # Companion script for Graph permission grants
```

## Reusable Bootstrap Module

Lightweight module that creates a managed identity + federated credential. Can be reused by other workload modules.

```
modules/bootstrap/
  main.tf                        # Managed identity, federated credential, optional RBAC
  variables.tf                   # Identity name, RG, GitHub org/repo
  outputs.tf                     # Client ID, principal ID, tenant ID
  versions.tf                    # Required providers (azurerm)
  README.md                      # Usage documentation
```

## Consumable Module

The reusable module that consumers reference via git source URL.

```
modules/identity-governance/
  main.tf                        # Orchestration: calls all resource-type sub-modules
  variables.tf                   # Module inputs (all defaulted to {})
  outputs.tf                     # Module outputs (IDs by key for each resource type)
  versions.tf                    # Required providers (azapi, azuread, msgraph)
  README.md                      # Module documentation
```

## Resource-Type Sub-Modules

Each resource type is isolated in its own sub-module. All live under `modules/identity-governance/modules/resource-types/`.

```
modules/identity-governance/modules/resource-types/
  access-package/
  access-package-assignment-policy/
  access-package-catalog/
  access-package-resource-catalog-association/
  access-package-resource-package-association/
  access-review-definition/
  azure-rbac-role-assignment/
  directory-role-assignment/
  pam-assignment-schedule/
  pam-eligibility-schedule/
  security-group/
```

Each sub-module contains: `main.tf`, `variables.tf`, `outputs.tf`, `versions.tf` (HashiCorp standard module structure).

## Examples

```
examples/complete/               # Full usage example with all resource types
examples/small-enterprise/       # Realistic small org example
examples/github-consumption/     # GitHub Actions consumption example with deploy workflow
  .github/workflows/deploy.yml   # OIDC auth, plan/apply split, production gate
  README.md                      # Setup guide for consumers
```

## Key Design Patterns

### Module Consumption

- Root module is for this repo's own CI/CD only
- External consumers use: `source = "github.com/patrickthor/terraform-azuread-identity-governance//modules/identity-governance?ref=v1.0.0"`
- All variables default to `{}` — consumers pass only what they need

### State Management

- Remote state via `backend "azurerm" {}` with partial config
- Backend values supplied via `-backend-config=backend.hcl` at init time
- State storage is shared with github-runners (created by runners bootstrap)
- State key: `identity-governance.tfstate`

### Authentication

- CI/CD: OIDC federated credentials on user-assigned managed identity (secretless)
- Microsoft Graph application permissions for Entra ID operations
- Managed identity created by bootstrap module (no extractable credentials)
