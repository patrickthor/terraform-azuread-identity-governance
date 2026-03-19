# ==============================================================================
# Bootstrap Module — Managed Identity + Federated Credential
#
# Lightweight reusable module that creates a user-assigned managed identity
# with a GitHub Actions OIDC federated credential. Used by each workload
# module's bootstrap/ folder to provision its CI/CD identity.
#
# Graph application permissions and Azure RBAC role grants are NOT handled
# here — those require Entra admin privileges and are done via a companion
# script after terraform apply.
# ==============================================================================

resource "azurerm_resource_group" "this" {
  count    = var.create_resource_group ? 1 : 0
  name     = var.resource_group_name
  location = var.location
}

data "azurerm_resource_group" "this" {
  count = var.create_resource_group ? 0 : 1
  name  = var.resource_group_name
}

locals {
  resource_group_id = var.create_resource_group ? azurerm_resource_group.this[0].id : data.azurerm_resource_group.this[0].id
}

resource "azurerm_user_assigned_identity" "this" {
  name                = var.identity_name
  location            = var.location
  resource_group_name = var.resource_group_name

  depends_on = [azurerm_resource_group.this]
}

resource "azurerm_federated_identity_credential" "github_actions" {
  name                = "github-actions-main"
  resource_group_name = var.resource_group_name
  parent_id           = azurerm_user_assigned_identity.this.id
  audience            = ["api://AzureADTokenExchange"]
  issuer              = "https://token.actions.githubusercontent.com"
  subject             = "repo:${var.github_org}/${var.github_repo}:ref:refs/heads/${var.github_branch}"

  depends_on = [azurerm_user_assigned_identity.this]
}

# Grant Storage Blob Data Contributor on state storage (for tfstate read/write)
resource "azurerm_role_assignment" "state_storage" {
  count                = var.state_storage_account_id != null ? 1 : 0
  scope                = var.state_storage_account_id
  role_definition_name = "Storage Blob Data Contributor"
  principal_id         = azurerm_user_assigned_identity.this.principal_id
}
