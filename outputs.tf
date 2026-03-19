# ==============================================================================
# Root outputs — pass through from module
# ==============================================================================

output "catalog_ids" {
  description = "Catalog IDs by key."
  value       = module.identity_governance.catalog_ids
}

output "access_package_ids" {
  description = "Access package IDs by key."
  value       = module.identity_governance.access_package_ids
}

output "access_review_definition_ids" {
  description = "Access review definition IDs by key."
  value       = module.identity_governance.access_review_definition_ids
}

output "security_group_ids" {
  description = "Security group object IDs by key."
  value       = module.identity_governance.security_group_ids
}

output "pam_eligibility_schedule_ids" {
  description = "PAM eligibility request IDs by key."
  value       = module.identity_governance.pam_eligibility_schedule_ids
}

output "pam_assignment_schedule_ids" {
  description = "PAM active assignment request IDs by key."
  value       = module.identity_governance.pam_assignment_schedule_ids
}

output "azuread_directory_role_assignment_ids" {
  description = "Entra directory role assignment IDs by key."
  value       = module.identity_governance.azuread_directory_role_assignment_ids
}

output "azurerm_role_assignment_ids" {
  description = "Azure RBAC role assignment IDs by key."
  value       = module.identity_governance.azurerm_role_assignment_ids
}

output "assignment_policy_ids" {
  description = "Assignment policy IDs by access package key."
  value       = module.identity_governance.assignment_policy_ids
}
