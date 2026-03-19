# Bootstrap Module — Managed Identity + Federated Credential

Lightweight reusable module that creates a user-assigned managed identity with a GitHub Actions OIDC federated credential. Each workload module's `bootstrap/` folder calls this module to provision its CI/CD identity.

## What it creates

- User-assigned managed identity
- Federated identity credential (trusts GitHub Actions OIDC for a specific repo/branch)
- (Optional) Resource group
- (Optional) Storage Blob Data Contributor role on state storage account

## What it does NOT create

Graph application permissions and Azure RBAC role grants require Entra admin privileges and are handled via a companion script after `terraform apply`.

## Usage

```hcl
module "bootstrap" {
  source = "../modules/bootstrap"

  identity_name        = "id-idgov-poc-bvt"
  resource_group_name  = "rg-identity-poc-bvt"
  location             = "westeurope"
  github_org           = "your-org"
  github_repo          = "your-repo"

  state_storage_account_id = "/subscriptions/.../storageAccounts/strunnerpocbvt"
}
```
