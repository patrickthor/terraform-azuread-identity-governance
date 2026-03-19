output "azurerm_role_assignment_ids" {
  description = "Azure RBAC role assignment IDs by key."
  value       = { for k, v in azapi_resource.this : k => v.id }
}
