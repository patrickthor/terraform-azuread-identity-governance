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
}

variable "security_group_ids" {
  description = "Security group object IDs by key."
  type        = map(string)
}
