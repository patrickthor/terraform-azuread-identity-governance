output "catalog_association_ids" {
  description = "Catalog association IDs by composite key (group_key--catalog_key)."
  value       = { for k, v in azuread_access_package_resource_catalog_association.group : k => v.id }
}
