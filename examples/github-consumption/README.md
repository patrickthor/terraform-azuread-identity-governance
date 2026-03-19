# GitHub Consumption Example

Shows how to consume the `terraform-azuread-identity-governance` module from a separate GitHub repository, deployed via self-hosted runners with OIDC authentication.

## Setup

1. Copy this directory as the starting point for your consuming repo.
2. Update the `source` in `main.tf` to point at your actual repo URL and tag.
3. Create `terraform.tfvars` with your tenant-specific values (see `../../terraform.tfvars.example`).
4. Configure GitHub repo settings (see below).
5. Create a GitHub environment called `production` with required reviewers for the apply gate.
6. Push and let the workflow run.

## Secrets

| Secret | Description |
|---|---|
| `AZURE_CLIENT_ID_IDGOV` | Managed identity client ID (from bootstrap output) |
| `AZURE_TENANT_ID` | Azure AD tenant ID (shared with runners) |

## Variables — hybrid backend config

The workflow supports two modes for backend configuration. Use whichever fits your setup.

### Shared repo with github-runners (naming convention)

If the repo already has the runners naming variables set, the backend config is derived automatically. No new variables needed beyond `IDGOV_STATE_KEY`.

| Variable | Description | Example |
|---|---|---|
| `WORKLOAD` | Short workload identifier | `runner` |
| `ENVIRONMENT` | Environment identifier | `poc` |
| `INSTANCE` | Instance identifier | `bvt` |

Derives: `rg-runner-poc-bvt` and `strunnerpocbvt`.

### Standalone repo (explicit)

Set the backend values directly. The naming convention variables are ignored when these are set.

| Variable | Description | Example |
|---|---|---|
| `STATE_RESOURCE_GROUP` | Resource group containing state storage | `rg-terraform-state` |
| `STATE_STORAGE_ACCOUNT_NAME` | State storage account name | `stterraformstate` |

### Common (both modes)

| Variable | Description | Default |
|---|---|---|
| `STATE_CONTAINER_NAME` | Blob container name | `tfstate` |
| `IDGOV_STATE_KEY` | State file key for this module | `identity-governance.tfstate` |

## Pipeline flow

- `plan` — runs on every push to main and workflow_dispatch, produces a plan artifact
- `apply` — runs only on main, requires `production` environment approval, applies the saved plan

## Authentication

The workflow uses OIDC with a user-assigned managed identity. The managed identity is created by the bootstrap module and has no extractable credentials — authentication only works via GitHub Actions OIDC token exchange.

See the main [README](../../README.md#1-bootstrap--provision-managed-identity) for the bootstrap setup.

The managed identity's client ID is stored as `AZURE_CLIENT_ID_IDGOV` in GitHub secrets. The `azure/login` action exchanges GitHub's OIDC token for an Azure access token using the federated credential configured on the managed identity.
