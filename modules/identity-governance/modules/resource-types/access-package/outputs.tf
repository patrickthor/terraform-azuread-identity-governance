output "access_package_ids" {
  description = "Access package IDs by key."
  value       = { for k, v in azuread_access_package.this : k => v.id }
}
