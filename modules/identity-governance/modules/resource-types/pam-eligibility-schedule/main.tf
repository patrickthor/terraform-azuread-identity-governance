resource "azuread_privileged_access_group_eligibility_schedule" "this" {
  for_each = var.pam_eligibility_schedules

  group_id             = var.security_group_ids[each.value.group_key]
  principal_id         = var.security_group_ids[each.value.principal_group_key]
  assignment_type      = lower(each.value.assignment_type)
  start_date           = each.value.start_date
  expiration_date      = each.value.expiration_date
  duration             = each.value.duration
  permanent_assignment = each.value.permanent_assignment
  justification        = each.value.justification
  ticket_number        = each.value.ticket_number
  ticket_system        = each.value.ticket_system
}
