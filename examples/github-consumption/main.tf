# ==============================================================================
# GitHub consumption example
#
# This is what the consuming repo's Terraform config looks like.
# The module is sourced from the Git repository directly.
# All values are driven by variables (set via terraform.tfvars, generated
# by the workflow from GitHub repo variables).
# ==============================================================================

module "identity_governance" {
  # Pin to a specific tag for stability
  source = "github.com/patrickthor/terraform-azuread-identity-governance//modules/identity-governance?ref=v1.0.0"

  catalogs                           = var.catalogs
  access_packages                    = var.access_packages
  assignment_policies                = var.assignment_policies
  security_groups                    = var.security_groups
  pam_eligibility_schedules          = var.pam_eligibility_schedules
  pam_assignment_schedules           = var.pam_assignment_schedules
  azuread_directory_role_assignments = var.azuread_directory_role_assignments
  azurerm_role_assignments           = var.azurerm_role_assignments
  access_reviews                     = var.access_reviews
}
