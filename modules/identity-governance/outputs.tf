output "catalog_ids" {
  description = "Catalog IDs by key."
  value       = module.access_package_catalog.catalog_ids
}

output "access_package_ids" {
  description = "Access package IDs by key."
  value       = module.access_package.access_package_ids
}

output "access_review_definition_ids" {
  description = "Access review definition IDs by key."
  value       = var.enable_access_reviews ? module.access_review_definition[0].access_review_definition_ids : {}
}

output "security_group_ids" {
  description = "Security group object IDs by key."
  value       = module.security_group.security_group_ids
}

output "pam_eligibility_schedule_ids" {
  description = "PAM eligibility request IDs by key."
  value       = var.enable_pam_eligibility ? module.pam_eligibility_schedule[0].pam_eligibility_schedule_ids : {}
}

output "pam_assignment_schedule_ids" {
  description = "PAM active assignment request IDs by key."
  value       = var.enable_pam_assignment ? module.pam_assignment_schedule[0].pam_assignment_schedule_ids : {}
}

output "azuread_directory_role_assignment_ids" {
  description = "Entra directory role assignment IDs by key."
  value       = var.enable_directory_role_assignments ? module.directory_role_assignment[0].azuread_directory_role_assignment_ids : {}
}

output "azurerm_role_assignment_ids" {
  description = "Azure RBAC role assignment IDs by key."
  value       = var.enable_rbac_role_assignments ? module.azure_rbac_role_assignment[0].azurerm_role_assignment_ids : {}
}

output "assignment_policy_ids" {
  description = "Assignment policy IDs by access package key."
  value       = module.access_package_assignment_policy.assignment_policy_ids
}

output "catalog_association_ids" {
  description = "Catalog association IDs by composite key."
  value       = module.access_package_resource_catalog_association.catalog_association_ids
}

output "resource_package_association_ids" {
  description = "Package association IDs by composite key."
  value       = module.access_package_resource_package_association.resource_package_association_ids
}
