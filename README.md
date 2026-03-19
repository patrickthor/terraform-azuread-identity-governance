# terraform-azuread-identity-governance

Terraform module that provisions Microsoft Entra ID identity governance resources: entitlement management access packages, access reviews, security groups, PIM/PAM schedules, directory role assignments, and Azure RBAC role assignments.

## Architecture

```
terraform.tfvars (declarative config)
     │
     ▼
modules/identity-governance/                    ◄── consumable module entry point
     │  orchestrates sub-modules
     ▼
modules/identity-governance/modules/resource-types/
     ├── access-package-catalog
     ├── access-package
     ├── access-package-assignment-policy
     ├── access-package-resource-catalog-association
     ├── access-package-resource-package-association
     ├── access-review-definition
     ├── security-group
     ├── pam-eligibility-schedule
     ├── pam-assignment-schedule
     ├── directory-role-assignment
     └── azure-rbac-role-assignment
```

All resources are Entra ID / Microsoft Graph objects. No ARM resource names or Azure CAF naming conventions apply — resources use `display_name` fields. The only ARM resource is RBAC role assignment, which uses a deterministic UUID.

---

# For module consumers

Everything you need to use this module in your own project.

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

See `examples/complete/` for a full working example with all resource types.

## Getting started

1. Install [Terraform](https://developer.hashicorp.com/terraform/install) >= 1.5 and [Azure CLI](https://learn.microsoft.com/en-us/cli/azure/install-azure-cli)
2. Run the bootstrap to create the managed identity — see [Bootstrap — provision managed identity](#1-bootstrap--provision-managed-identity) below
3. Copy the files from [`examples/github-consumption`](examples/github-consumption/README.md) into your repo (`main.tf`, `variables.tf`, `versions.tf` at root + the workflow into `.github/workflows/`), then configure GitHub secrets and variables. The [setup guide](examples/github-consumption/README.md) walks through every step.
4. Create `terraform.tfvars` with your tenant-specific values (catalogs, access packages, groups, etc.)
5. Push to `main` and let the workflow run.

> Complex nested tfvars (catalogs, access packages, security groups, etc.) live in `terraform.tfvars` in the repo. Flat auth/backend variables are set as GitHub secrets and variables.

## Variables reference

### Required

All variables default to `{}` — pass only what you need. However, a useful deployment requires at minimum:

| Variable | Description |
|---|---|
| `catalogs` | Catalog containers for access packages (keyed by stable identifier) |
| `access_packages` | Access packages within catalogs (must reference a `catalog_key` and include at least one approver UPN) |

### Optional

| Variable | Default | Description |
|---|---|---|
| `assignment_policies` | `{}` | Per-access-package assignment policy overrides (keyed by access package key) |
| `security_groups` | `{}` | Azure AD security groups with optional links to access packages |
| `pam_eligibility_schedules` | `{}` | PIM eligibility schedules for groups |
| `pam_assignment_schedules` | `{}` | PIM active assignment schedules for groups |
| `azuread_directory_role_assignments` | `{}` | Entra directory role assignments |
| `azurerm_role_assignments` | `{}` | Azure RBAC role assignments |
| `access_reviews` | `{}` | Access review definitions linked to access packages |
| `enable_access_reviews` | `true` | Set to `false` to skip access review sub-module entirely |
| `enable_pam_eligibility` | `true` | Set to `false` to skip PIM eligibility sub-module entirely |
| `enable_pam_assignment` | `true` | Set to `false` to skip PIM assignment sub-module entirely |
| `enable_directory_role_assignments` | `true` | Set to `false` to skip directory role sub-module entirely |
| `enable_rbac_role_assignments` | `true` | Set to `false` to skip RBAC role sub-module entirely |

> All map keys must not contain `--` (double-dash) — it is used internally as a composite key separator.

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

## Provisioned resources

| Resource | Provider | Purpose |
|---|---|---|
| Access package catalog | `azuread` | Container for access packages |
| Access package | `azuread` | Defines requestable access bundles |
| Access package assignment policy | `azuread` | Approval and assignment rules per package |
| Catalog resource association | `azuread` | Links groups to catalogs |
| Package resource association | `azuread` | Links groups to access packages as roles |
| Access review definition | `msgraph` | Periodic review of access package assignments |
| Security group | `azuread` | Azure AD security groups (optionally role-assignable) |
| PAM eligibility schedule | `azuread` | PIM eligible assignment for privileged groups |
| PAM assignment schedule | `azuread` | PIM active assignment for privileged groups |
| Directory role assignment | `azuread` | Entra directory role assignment via group |
| RBAC role assignment | `azapi` | Azure RBAC role assignment via group (deterministic UUID) |

---

# For module developers

Everything below is for developing, operating, and maintaining this repository.

## Project structure

```
├── modules/identity-governance/     # Consumable Terraform module (all resources)
│   ├── main.tf                      # Orchestration logic
│   ├── variables.tf                 # Module inputs (all defaulted to {})
│   ├── outputs.tf                   # Module outputs
│   ├── versions.tf                  # Required providers
│   ├── README.md                    # Module documentation
│   └── modules/resource-types/      # Internal sub-modules (one per resource type)
├── modules/bootstrap/               # Reusable bootstrap module (managed identity + federated credential)
├── bootstrap/                       # Identity governance bootstrap (uses modules/bootstrap)
├── examples/complete/               # Full usage example with all resource types
├── examples/small-enterprise/       # Realistic small org example
├── examples/github-consumption/     # GitHub Actions consumption example with deploy workflow
├── main.tf                          # Root wrapper used by this repo's CI/CD
├── variables.tf                     # Root variables (passed through to module)
├── outputs.tf                       # Root outputs (passed through from module)
├── versions.tf                      # Backend + version constraints
└── .github/workflows/               # CI/CD pipelines (this repo only)
```

## Prerequisites

- [Terraform](https://developer.hashicorp.com/terraform/install) >= 1.5
- [Azure CLI](https://learn.microsoft.com/en-us/cli/azure/install-azure-cli) (logged in: `az login`)
- A user-assigned managed identity with Microsoft Graph application permissions (see below)

## Fresh deployment — step by step

### 1. Bootstrap — provision managed identity

The bootstrap creates a user-assigned managed identity with a GitHub Actions OIDC federated credential. It uses local state and is run once per environment by an admin with `az login`.

```bash
cd bootstrap
cp terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars with your values

az login
terraform init
terraform apply -var-file=terraform.tfvars
```

After apply, grant Microsoft Graph permissions (requires Application Administrator or Global Admin):

```bash
./grant-graph-permissions.sh
```

The script reads the principal ID from Terraform output and assigns:
- `EntitlementManagement.ReadWrite.All`
- `AccessReview.ReadWrite.All`
- `PrivilegedEligibilitySchedule.ReadWrite.AzureADGroup`
- `PrivilegedAssignmentSchedule.ReadWrite.AzureADGroup`

> If you don't use PAM schedules, you can omit the two `PrivilegedAccess*` permissions. Set `enable_pam_eligibility = false` and `enable_pam_assignment = false` in your tfvars to skip those sub-modules entirely.

> If using `azurerm_role_assignments`, also grant `Role Based Access Control Administrator` scoped as narrowly as possible:
> ```bash
> PRINCIPAL_ID=$(terraform output -raw identity_principal_id)
> az role assignment create \
>   --assignee-object-id $PRINCIPAL_ID --assignee-principal-type ServicePrincipal \
>   --role "Role Based Access Control Administrator" \
>   --scope /subscriptions/<subscription-id>
> ```

### 2. Configure GitHub Actions variables and secrets

In your repository go to **Settings → Secrets and variables → Actions**.

**Secrets** (sensitive):

| Secret | Value |
|---|---|
| `AZURE_CLIENT_ID_IDGOV` | Managed identity client ID (from bootstrap output) |
| `AZURE_TENANT_ID` | Azure AD tenant ID (shared with runners) |

**Variables** (non-sensitive) — hybrid backend config:

| Variable | Description | Required |
|---|---|---|
| `WORKLOAD` | Short workload identifier (e.g. `runner`) | If using naming convention |
| `ENVIRONMENT` | Environment identifier (e.g. `poc`) | If using naming convention |
| `INSTANCE` | Instance identifier (e.g. `bvt`) | If using naming convention |
| `STATE_RESOURCE_GROUP` | Explicit state RG (overrides naming convention) | If standalone |
| `STATE_STORAGE_ACCOUNT_NAME` | Explicit state SA (overrides naming convention) | If standalone |
| `STATE_CONTAINER_NAME` | Blob container name (default: `tfstate`) | No |
| `IDGOV_STATE_KEY` | State file key (default: `identity-governance.tfstate`) | No |

> If the repo already has `WORKLOAD`/`ENVIRONMENT`/`INSTANCE` set for the github-runners module, the backend config is derived automatically. Set `STATE_RESOURCE_GROUP` and `STATE_STORAGE_ACCOUNT_NAME` explicitly to override.

## GitHub Actions workflow

| Workflow | Trigger | Description |
|---|---|---|
| `deploy.yml` | Push to `main` or manual | Plan → Apply with production environment gate |

The workflow uses OIDC authentication with a user-assigned managed identity (no secrets stored in GitHub), self-hosted runners, and passes plan artifacts between jobs.

## Tenant migration checklist

When reusing this project in another tenant, keep code/module files unchanged and update only:

1. Run the bootstrap in the new tenant to create a managed identity
2. Run `grant-graph-permissions.sh` to assign Graph permissions
3. Update GitHub secrets with the new managed identity's client ID and tenant ID
4. Update tenant-specific values in `terraform.tfvars` (UPNs, display names, scopes)
5. Run `terraform init -reconfigure && terraform plan`
