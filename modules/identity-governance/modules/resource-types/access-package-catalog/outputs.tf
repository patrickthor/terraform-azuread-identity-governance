output "catalog_ids" {
  description = "Catalog IDs by key."
  value       = { for k, v in azuread_access_package_catalog.this : k => v.id }
}
