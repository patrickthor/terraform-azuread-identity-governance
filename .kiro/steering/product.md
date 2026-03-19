---
inclusion: auto
---

# Product Overview

Terraform module that provisions Microsoft Entra ID identity governance resources declaratively. All configuration is driven by `terraform.tfvars` maps — no imperative scripts or manual portal steps.

## Core Functionality

- Entitlement management: catalogs, access packages, assignment policies, resource associations
- Access reviews: periodic review definitions linked to access packages
- Security groups: Azure AD groups with optional links to access packages and role-assignable support
- PIM/PAM: eligibility and active assignment schedules for privileged access groups
- Directory role assignments: Entra built-in role assignments via security groups
- Azure RBAC: role assignments via security groups using deterministic UUIDs

## Key Design Decisions

- All resources are Entra ID / Microsoft Graph objects — no ARM resource naming conventions apply
- Map keys serve as stable identifiers for Terraform state addressing
- Double-dash `--` is reserved as internal composite key separator (validated on input)
- All variables default to `{}` — consumers pass only what they need
- Feature toggles (`enable_*`) allow skipping unused sub-modules entirely
- Providers are caller-owned (no provider blocks in the module)
- CI/CD uses user-assigned managed identity with OIDC (no extractable credentials)
- Bootstrap module provisions the managed identity; Graph permissions granted via companion script by a human admin

## Architecture Pattern

```
terraform.tfvars → root wrapper → modules/identity-governance → resource-type sub-modules
```

Each resource type is isolated in its own sub-module under `modules/identity-governance/modules/resource-types/`.
