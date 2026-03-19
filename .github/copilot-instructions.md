# Copilot Instructions

- Keep Terraform changes modular and minimal.
- Use map-based inputs with `for_each` for multi-instance resources.
- Prefer stable keys over index-based resource addressing.
- Validate cross-references in variables when possible.
- Do not hardcode secrets; use environment variables or secure CI variables.
- Keep root module as composition layer and business logic in reusable modules.
