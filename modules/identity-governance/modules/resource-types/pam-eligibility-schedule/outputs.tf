output "pam_eligibility_schedule_ids" {
  description = "PAM eligibility request IDs by key."
  value       = { for k, v in azuread_privileged_access_group_eligibility_schedule.this : k => v.id }
}
