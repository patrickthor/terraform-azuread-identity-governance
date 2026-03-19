# ==============================================================================
# Complete example — full module usage with all resource types
#
# Copy this directory and update terraform.tfvars for your tenant.
# ==============================================================================

module "identity_governance" {
  # For testing with a local clone, use relative path:
  source = "../.."

  # For external consumption, use git source:
  # source = "github.com/patrickthor/terraform-azuread-identity-governance//modules/identity-governance?ref=v1.0.0"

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
