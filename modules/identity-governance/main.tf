# ==============================================================================
# Identity Governance Module
#
# Provisions Azure AD entitlement management access packages, security groups,
# PIM/PAM schedules, directory role assignments, RBAC role assignments, and
# access reviews.
#
# External consumers should reference this module directly:
#   source = "github.com/patrickthor/terraform-azuread-identity-governance//modules/identity-governance?ref=v1.0.0"
# ==============================================================================

locals {
  auto_approver_security_groups = {
    for package_key, package in var.access_packages :
    "${package_key}_approvers" => {
      display_name                = "${package.display_name} Approvers"
      description                 = "Approver group for ${package.display_name} package requests"
      member_user_principal_names = package.approver_member_user_principal_names
      assignable_to_role          = false
      prevent_duplicate_names     = false
      package_links               = []
    }
  }

  effective_security_groups = merge(var.security_groups, local.auto_approver_security_groups)

  effective_assignment_policies = {
    for package_key in keys(var.access_packages) :
    package_key => merge(
      try(var.assignment_policies[package_key], {}),
      {
        approver_group_keys = (
          length(try(var.assignment_policies[package_key].approver_group_keys, [])) > 0 ?
          var.assignment_policies[package_key].approver_group_keys :
          ["${package_key}_approvers"]
        )
      }
    )
  }
}

module "access_package_catalog" {
  source = "./modules/resource-types/access-package-catalog"

  catalogs = var.catalogs
}

module "access_package" {
  source = "./modules/resource-types/access-package"

  access_packages = var.access_packages
  catalog_ids     = module.access_package_catalog.catalog_ids
}

module "security_group" {
  source = "./modules/resource-types/security-group"

  security_groups = local.effective_security_groups
}

module "access_package_resource_catalog_association" {
  source = "./modules/resource-types/access-package-resource-catalog-association"

  security_groups    = var.security_groups
  access_packages    = var.access_packages
  catalog_ids        = module.access_package_catalog.catalog_ids
  security_group_ids = module.security_group.security_group_ids
}

module "access_package_resource_package_association" {
  source = "./modules/resource-types/access-package-resource-package-association"

  security_groups         = var.security_groups
  access_packages         = var.access_packages
  access_package_ids      = module.access_package.access_package_ids
  catalog_association_ids = module.access_package_resource_catalog_association.catalog_association_ids
}

module "access_package_assignment_policy" {
  source = "./modules/resource-types/access-package-assignment-policy"

  access_packages     = var.access_packages
  assignment_policies = local.effective_assignment_policies
  access_package_ids  = module.access_package.access_package_ids
  security_group_ids  = module.security_group.security_group_ids
}

module "pam_eligibility_schedule" {
  source = "./modules/resource-types/pam-eligibility-schedule"
  count  = var.enable_pam_eligibility ? 1 : 0

  pam_eligibility_schedules = var.pam_eligibility_schedules
  security_group_ids        = module.security_group.security_group_ids

  depends_on = [
    module.access_package_resource_package_association
  ]
}

module "pam_assignment_schedule" {
  source = "./modules/resource-types/pam-assignment-schedule"
  count  = var.enable_pam_assignment ? 1 : 0

  pam_assignment_schedules = var.pam_assignment_schedules
  security_group_ids       = module.security_group.security_group_ids

  depends_on = [
    module.access_package_resource_package_association
  ]
}

module "directory_role_assignment" {
  source = "./modules/resource-types/directory-role-assignment"
  count  = var.enable_directory_role_assignments ? 1 : 0

  azuread_directory_role_assignments = var.azuread_directory_role_assignments
  security_group_ids                 = module.security_group.security_group_ids
}

module "azure_rbac_role_assignment" {
  source = "./modules/resource-types/azure-rbac-role-assignment"
  count  = var.enable_rbac_role_assignments ? 1 : 0

  azurerm_role_assignments = var.azurerm_role_assignments
  security_group_ids       = module.security_group.security_group_ids
}

module "access_review_definition" {
  source = "./modules/resource-types/access-review-definition"
  count  = var.enable_access_reviews ? 1 : 0

  access_reviews        = var.access_reviews
  access_packages       = var.access_packages
  access_package_ids    = module.access_package.access_package_ids
  assignment_policy_ids = module.access_package_assignment_policy.assignment_policy_ids
  catalog_ids           = module.access_package_catalog.catalog_ids
  security_group_ids    = module.security_group.security_group_ids
}
