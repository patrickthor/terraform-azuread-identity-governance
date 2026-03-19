output "security_group_ids" {
  description = "Security group object IDs by key."
  value       = { for k, v in azuread_group.this : k => v.object_id }
}
