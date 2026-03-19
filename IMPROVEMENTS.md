# Improvement Plan: terraform-azuread-identity-governance

Verified against HashiCorp module structure best practices and Microsoft Graph API documentation (March 2026).

---

## Remaining Improvements

*No remaining improvements at this time.*

---

## Completed ✅

### Architecture & Module Structure
- Split solution into resource-type sub-modules
- Restructured as consumable module (HashiCorp standard module structure)
- Created `modules/identity-governance/` as the consumable module entry point
- Root module is thin passthrough wrapper (matches github-runners pattern)
- `examples/complete/` with full usage example
- `examples/small-enterprise/` with realistic small org example
- `examples/github-consumption/` with GitHub Actions deploy workflow
- All variables defaulted to `{}` for optional consumption
- `versions.tf` in every sub-module
- Removed empty provider blocks (providers are caller-owned)
- Trimmed unused `approver_member_user_principal_names` from sub-module variable types
- Trimmed unused `package_links` from security-group sub-module variable type
- Added lifecycle precondition on directory role assignment for clear error messages
- Replaced hardcoded role ID map with `azuread_directory_role_templates` data source lookup
- `README.md` in consumable module (`modules/identity-governance/`)
- Removed stale `modules/resource-types/` folder (pre-restructure leftover)

### Feature Toggles
- `enable_access_reviews` — skip access review sub-module when not needed
- `enable_pam_eligibility` — skip PIM eligibility sub-module when not needed
- `enable_pam_assignment` — skip PIM assignment sub-module when not needed
- `enable_directory_role_assignments` — skip directory role sub-module when not needed
- `enable_rbac_role_assignments` — skip RBAC role sub-module when not needed

### Composite Key Refactor
- Replaced pipe `|` separator with double-dash `--` in composite keys
- Updated validation rules to reject `--` in map keys
- Cleaner separator that doesn't conflict with shell or regex metacharacters

### CI/CD & Deployment
- GitHub Actions deploy workflow with OIDC auth and self-hosted runners
- Plan/apply split with artifact passing and production environment gate
- Hybrid backend config (explicit values or naming convention fallback)
- Variable alignment with github-runners module for shared repos
- All GitHub Actions pinned to commit SHAs
- Dependabot configured for automatic GitHub Actions SHA update PRs
- Migrated from app registration to user-assigned managed identity (Microsoft recommended best practice)
- Bootstrap module ([`terraform-azurerm-workload-identity`](https://github.com/patrickthor/terraform-azurerm-workload-identity)) for managed identity + federated credential provisioning
- Companion script for Graph permission grants (separated from Terraform — requires Entra admin)

### State Management
- Configured `backend "azurerm" {}` with partial backend config
- `backend.hcl.example` pointing at runners' state storage account
- State key isolated as `identity-governance.tfstate`

---

## Not Implemented (Deliberate Decision)

### Multiple module examples (basic, minimal, etc.)

The module has `examples/complete/` (all resource types) and `examples/small-enterprise/` (realistic starting point). The README usage snippet serves as the minimal example. Additional examples would add maintenance burden without proportional value.

### Extract bootstrap into its own consumable module

The github-runners bootstrap already creates the shared state storage account. This module reuses it via `backend.hcl`. A separate bootstrap module would duplicate infrastructure and add coordination complexity.

### Automate Graph permission grants via Terraform

Graph application permission assignments require Entra admin privileges (Application Administrator or Global Admin). While technically possible via the `azuread` provider, the admin consent flow is unreliable in Terraform. The companion script (`grant-graph-permissions.sh`) is more transparent and ensures a human admin reviews what's being granted. This is a deliberate security decision — the privileged operation stays as an explicit human action.
