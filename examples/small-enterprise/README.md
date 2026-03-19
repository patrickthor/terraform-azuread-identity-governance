# Small Enterprise Example

Realistic identity governance setup for a small organisation (~50-200 people). Good starting point for testing the module end-to-end.

## What it provisions

- 1 catalog (IT Department)
- 2 access packages (Azure read, Azure contribute)
- 2 security groups linked to the packages
- 1 custom assignment policy (90-day contribute with manager approval)
- 1 Entra directory role (Global Reader for the readers group)
- 2 Azure RBAC assignments (Reader + Contributor at subscription scope)
- 1 quarterly access review on the contribute package

## Setup

1. Update the `source` in `main.tf` to your repo URL and tag.
2. Replace all `[placeholder]` values in `terraform.tfvars` with your tenant-specific data.
3. Run `terraform init && terraform plan`.
