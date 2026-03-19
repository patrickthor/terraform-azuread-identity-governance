output "assignment_policy_ids" {
  description = "Assignment policy IDs by access package key."
  value       = { for k, v in azuread_access_package_assignment_policy.this : k => v.id }
}
