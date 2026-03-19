output "pam_assignment_schedule_ids" {
  description = "PAM active assignment request IDs by key."
  value       = { for k, v in azuread_privileged_access_group_assignment_schedule.this : k => v.id }
}
