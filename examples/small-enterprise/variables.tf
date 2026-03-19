variable "catalogs" {
  type    = map(object({ display_name = string, description = string }))
  default = {}
}

variable "access_packages" {
  type = map(object({
    catalog_key  = string
    display_name = string
    description  = string
    hidden       = optional(bool, false)
    approver_member_user_principal_names = optional(list(string))
  }))
  default = {}
}

variable "assignment_policies" {
  type = map(object({
    display_name         = optional(string)
    description          = optional(string)
    duration_in_days     = optional(number, 365)
    requests_accepted    = optional(bool, true)
    requestor_scope_type = optional(string, "AllExistingDirectoryMemberUsers")
    approver_user_principal_names = optional(list(string), [])
    approver_group_keys           = optional(list(string), [])
  }))
  default = {}
}

variable "security_groups" {
  type = map(object({
    display_name            = string
    description             = optional(string)
    mail_nickname           = optional(string)
    prevent_duplicate_names = optional(bool, false)
    owners                  = optional(list(string))
    members                 = optional(list(string))
    member_user_principal_names = optional(list(string), [])
    assignable_to_role      = optional(bool, false)
    package_links = optional(list(object({
      access_package_key = string
      access_type        = optional(string, "Member")
    })), [])
  }))
  default = {}
}

variable "azuread_directory_role_assignments" {
  type = map(object({
    principal_group_key = string
    role_display_name   = optional(string, "Global Reader")
    directory_scope_id  = optional(string, "/")
  }))
  default = {}
}

variable "azurerm_role_assignments" {
  type = map(object({
    principal_group_key  = string
    role_definition_name = string
    scope                = string
  }))
  default = {}
}

variable "access_reviews" {
  type = map(object({
    access_package_key        = string
    display_name              = string
    description_for_admins    = string
    description_for_reviewers = string
    instance_duration_in_days = number
    recurrence_pattern_type   = string
    recurrence_interval       = number
    recurrence_range_type     = string
    recurrence_start_date     = string
    recurrence_end_date       = optional(string)
    recurrence_occurrences    = optional(number)
    reviewer_user_principal_names = optional(list(string), [])
    reviewer_group_keys           = optional(list(string), [])
    settings = optional(object({
      mail_notifications_enabled     = optional(bool, true)
      reminder_notifications_enabled = optional(bool, true)
      justification_required         = optional(bool, true)
      recommendations_enabled        = optional(bool, true)
      auto_apply_decisions_enabled   = optional(bool, false)
      default_decision_enabled       = optional(bool, false)
      default_decision               = optional(string, "None")
    }), {})
  }))
  default = {}
}
