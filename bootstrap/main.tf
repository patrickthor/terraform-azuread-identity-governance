# ==============================================================================
# Identity Governance Bootstrap
#
# One-time setup: creates the managed identity and federated credential
# for the identity governance deploy workflow. Uses local state by design.
#
# Run by an admin with `az login`:
#   terraform init
#   terraform apply -var-file=terraform.tfvars
#
# After apply, run the companion script to grant Graph permissions:
#   ./grant-graph-permissions.sh
# ==============================================================================

module "bootstrap" {
  source = "github.com/patrickthor/terraform-azurerm-workload-identity?ref=main"

  identity_name        = var.identity_name
  resource_group_name  = var.resource_group_name
  location             = var.location
  create_resource_group = var.create_resource_group
  github_org           = var.github_org
  github_repo          = var.github_repo
  github_branch        = var.github_branch

  state_storage_account_id = var.state_storage_account_id
}
