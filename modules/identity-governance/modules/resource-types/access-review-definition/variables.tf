variable "access_reviews" {
  description = "Access review definitions keyed by stable identifier."
  type = map(object({
    access_package_key              = string
    display_name                    = string
    description_for_admins          = string
    description_for_reviewers       = string
    instance_duration_in_days       = number
    recurrence_pattern_type         = string
    recurrence_interval             = number
    recurrence_range_type           = string
    recurrence_start_date           = string
    recurrence_end_date             = optional(string)
    recurrence_occurrences          = optional(number)
    reviewer_user_principal_names   = optional(list(string), [])
    reviewer_group_keys             = optional(list(string), [])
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
}

variable "access_packages" {
  description = "Access packages keyed by stable identifier."
  type = map(object({
    catalog_key = string
  }))
}

variable "access_package_ids" {
  description = "Access package IDs by key."
  type        = map(string)
}

variable "assignment_policy_ids" {
  description = "Assignment policy IDs by access package key."
  type        = map(string)
}

variable "catalog_ids" {
  description = "Catalog IDs by key."
  type        = map(string)
}

variable "security_group_ids" {
  description = "Security group IDs by key."
  type        = map(string)
}
