output "resource_package_association_ids" {
  description = "Package association IDs by composite key group_key|access_package_key|access_type."
  value       = { for k, v in azuread_access_package_resource_package_association.group : k => v.id }
}
