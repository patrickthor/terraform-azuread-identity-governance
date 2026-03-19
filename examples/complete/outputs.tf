output "catalog_ids" {
  description = "Catalog IDs by key."
  value       = module.identity_governance.catalog_ids
}

output "access_package_ids" {
  description = "Access package IDs by key."
  value       = module.identity_governance.access_package_ids
}

output "security_group_ids" {
  description = "Security group object IDs by key."
  value       = module.identity_governance.security_group_ids
}

output "access_review_definition_ids" {
  description = "Access review definition IDs by key."
  value       = module.identity_governance.access_review_definition_ids
}
