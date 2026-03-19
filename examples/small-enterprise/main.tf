# ==============================================================================
# Small Enterprise example — realistic starting point for ~50-200 person org
#
# See terraform.tfvars for the configuration.
# ==============================================================================

module "identity_governance" {
  # For external consumption, use git source:
  source = "github.com/patrickthor/terraform-azuread-identity-governance//modules/identity-governance?ref=v1.0.0"

  catalogs                           = var.catalogs
  access_packages                    = var.access_packages
  assignment_policies                = var.assignment_policies
  security_groups                    = var.security_groups
  azuread_directory_role_assignments = var.azuread_directory_role_assignments
  azurerm_role_assignments           = var.azurerm_role_assignments
  access_reviews                     = var.access_reviews
}
