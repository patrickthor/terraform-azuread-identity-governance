output "azuread_directory_role_assignment_ids" {
  description = "Entra directory role assignment IDs by key."
  value       = { for k, v in azuread_directory_role_assignment.this : k => v.id }
}
