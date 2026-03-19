variable "security_groups" {
  description = "Optional security groups keyed by stable identifier."
  type = map(object({
    display_name            = string
    description             = optional(string)
    mail_nickname           = optional(string)
    prevent_duplicate_names = optional(bool, false)
    owners                  = optional(list(string))
    members                 = optional(list(string))
    member_user_principal_names = optional(list(string), [])
    assignable_to_role      = optional(bool, false)
  }))
}
