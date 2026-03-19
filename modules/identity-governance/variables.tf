variable "enable_access_reviews" {
  description = "Whether to provision access review definitions. Set to false to skip entirely."
  type        = bool
  default     = true
}

variable "enable_pam_eligibility" {
  description = "Whether to provision PIM eligibility schedules. Set to false to skip entirely."
  type        = bool
  default     = true
}

variable "enable_pam_assignment" {
  description = "Whether to provision PIM active assignment schedules. Set to false to skip entirely."
  type        = bool
  default     = true
}

variable "enable_directory_role_assignments" {
  description = "Whether to provision Entra directory role assignments. Set to false to skip entirely."
  type        = bool
  default     = true
}

variable "enable_rbac_role_assignments" {
  description = "Whether to provision Azure RBAC role assignments. Set to false to skip entirely."
  type        = bool
  default     = true
}

variable "catalogs" {
  description = "Catalogs keyed by stable identifier."
  type = map(object({
    display_name = string
    description  = string
  }))
  default = {}

  validation {
    condition     = alltrue([for k in keys(var.catalogs) : !can(regex("--", k))])
    error_message = "Catalog keys must not contain the double-dash '--' (reserved as composite key separator)."
  }
}

variable "access_packages" {
  description = "Access packages keyed by stable identifier."
  type = map(object({
    catalog_key  = string
    display_name = string
    description  = string
    hidden       = optional(bool, false)
    approver_member_user_principal_names = optional(list(string))
  }))
  default = {}

  validation {
    condition     = alltrue([for k in keys(var.access_packages) : !can(regex("--", k))])
    error_message = "Access package keys must not contain the double-dash '--' (reserved as composite key separator)."
  }

  validation {
    condition = length(var.access_packages) == 0 || alltrue([
      for package in values(var.access_packages) :
      try(length(package.approver_member_user_principal_names), 0) > 0
    ])
    error_message = "Each access package must set approver_member_user_principal_names with at least one member UPN."
  }
}

variable "assignment_policies" {
  description = "Optional per-access-package assignment policy overrides keyed by access package key."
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
  description = "Optional security groups keyed by stable identifier, with optional links to access packages."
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

  validation {
    condition     = alltrue([for k in keys(var.security_groups) : !can(regex("--", k))])
    error_message = "Security group keys must not contain the double-dash '--' (reserved as composite key separator)."
  }
}

variable "pam_eligibility_schedules" {
  description = "Optional PIM eligibility schedules keyed by stable identifier."
  type = map(object({
    group_key            = string
    principal_group_key  = string
    assignment_type      = string
    start_date           = optional(string)
    expiration_date      = optional(string)
    duration             = optional(string)
    permanent_assignment = optional(bool, false)
    justification        = optional(string)
    ticket_number        = optional(string)
    ticket_system        = optional(string)
  }))
  default = {}
}

variable "pam_assignment_schedules" {
  description = "Optional PIM active assignment schedules keyed by stable identifier."
  type = map(object({
    group_key            = string
    principal_group_key  = string
    assignment_type      = string
    start_date           = optional(string)
    expiration_date      = optional(string)
    duration             = optional(string)
    permanent_assignment = optional(bool, false)
    justification        = optional(string)
    ticket_number        = optional(string)
    ticket_system        = optional(string)
  }))
  default = {}
}

variable "azuread_directory_role_assignments" {
  description = "Optional Entra directory role assignments keyed by stable identifier."
  type = map(object({
    principal_group_key  = string
    role_display_name    = optional(string, "Global Reader")
    directory_scope_id   = optional(string, "/")
  }))
  default = {}
}

variable "azurerm_role_assignments" {
  description = "Optional Azure RBAC role assignments keyed by stable identifier."
  type = map(object({
    principal_group_key  = string
    role_definition_name = string
    scope                = string
  }))
  default = {}
}

variable "access_reviews" {
  description = "Access review definitions keyed by stable identifier."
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
