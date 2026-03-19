# Identity Governance Module

Terraform module that provisions Microsoft Entra ID identity governance resources: entitlement management access packages, access reviews, security groups, PIM/PAM schedules, directory role assignments, and Azure RBAC role assignments.

## Usage

```hcl
module "identity_governance" {
  source = "github.com/patrickthor/terraform-azuread-identity-governance//modules/identity-governance?ref=v1.0.0"

  catalogs = {
    corp = {
      display_name = "Corporate Catalog"
      description  = "Corporate apps and groups"
    }
  }

  access_packages = {
    finance_read = {
      catalog_key  = "corp"
      display_name = "Finance Read Access"
      description  = "Read-only access for Finance systems"
      approver_member_user_principal_names = ["[email]"]
    }
  }

  # All other variables are optional and default to {}
}
```

## Required Providers

| Provider | Source | Version |
|---|---|---|
| `azapi` | `Azure/azapi` | `~> 2.0` |
| `azuread` | `hashicorp/azuread` | `~> 3.7` |
| `msgraph` | `microsoft/msgraph` | `~> 0.3` |

## Variables

All variables default to `{}` — pass only what you need. A useful deployment requires at minimum `catalogs` and `access_packages`.

### Feature Toggles

| Variable | Default | Description |
|---|---|---|
| `enable_access_reviews` | `true` | Skip access review sub-module when `false` |
| `enable_pam_eligibility` | `true` | Skip PIM eligibility sub-module when `false` |
| `enable_pam_assignment` | `true` | Skip PIM assignment sub-module when `false` |
| `enable_directory_role_assignments` | `true` | Skip directory role sub-module when `false` |
| `enable_rbac_role_assignments` | `true` | Skip RBAC role sub-module when `false` |

### Resource Definitions

| Variable | Description |
|---|---|
| `catalogs` | Catalog containers for access packages |
| `access_packages` | Access packages within catalogs (must include approver UPNs) |
| `assignment_policies` | Per-access-package assignment policy overrides |
| `security_groups` | Azure AD security groups with optional access package links |
| `pam_eligibility_schedules` | PIM eligibility schedules for groups |
| `pam_assignment_schedules` | PIM active assignment schedules for groups |
| `azuread_directory_role_assignments` | Entra directory role assignments |
| `azurerm_role_assignments` | Azure RBAC role assignments |
| `access_reviews` | Access review definitions linked to access packages |

> All map keys must not contain `--` (double-dash) — used internally as a composite key separator.

## Outputs

| Output | Description |
|---|---|
| `catalog_ids` | Catalog IDs by key |
| `access_package_ids` | Access package IDs by key |
| `access_review_definition_ids` | Access review definition IDs by key |
| `security_group_ids` | Security group object IDs by key |
| `pam_eligibility_schedule_ids` | PAM eligibility request IDs by key |
| `pam_assignment_schedule_ids` | PAM active assignment request IDs by key |
| `azuread_directory_role_assignment_ids` | Entra directory role assignment IDs by key |
| `azurerm_role_assignment_ids` | Azure RBAC role assignment IDs by key |
| `assignment_policy_ids` | Assignment policy IDs by access package key |
| `catalog_association_ids` | Catalog association IDs by composite key |
| `resource_package_association_ids` | Package association IDs by composite key |

## Sub-Modules

Internal sub-modules under `modules/resource-types/` — not intended for direct consumption.

| Sub-Module | Provider | Purpose |
|---|---|---|
| `access-package-catalog` | `azuread` | Catalog containers |
| `access-package` | `azuread` | Requestable access bundles |
| `access-package-assignment-policy` | `azuread` | Approval and assignment rules |
| `access-package-resource-catalog-association` | `azuread` | Links groups to catalogs |
| `access-package-resource-package-association` | `azuread` | Links groups to access packages |
| `access-review-definition` | `msgraph` | Periodic review of assignments |
| `security-group` | `azuread` | Security groups (optionally role-assignable) |
| `pam-eligibility-schedule` | `azuread` | PIM eligible assignments |
| `pam-assignment-schedule` | `azuread` | PIM active assignments |
| `directory-role-assignment` | `azuread` | Entra directory role assignments |
| `azure-rbac-role-assignment` | `azapi` | Azure RBAC role assignments (deterministic UUID) |
