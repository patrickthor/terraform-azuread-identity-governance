# ==============================================================================
# Root module — thin wrapper that calls modules/identity-governance
#
# This file is used by the deploy workflow. External consumers should reference
# the module directly:
#   source = "github.com/patrickthor/terraform-azuread-identity-governance//modules/identity-governance?ref=v1.0.0"
# ==============================================================================

module "identity_governance" {
  source = "./modules/identity-governance"

  enable_access_reviews             = var.enable_access_reviews
  enable_pam_eligibility            = var.enable_pam_eligibility
  enable_pam_assignment             = var.enable_pam_assignment
  enable_directory_role_assignments = var.enable_directory_role_assignments
  enable_rbac_role_assignments      = var.enable_rbac_role_assignments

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
