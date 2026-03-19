variable "access_packages" {
  description = "Access packages keyed by stable identifier."
  type = map(object({
    display_name = string
  }))
}

variable "assignment_policies" {
  description = "Optional per-access-package assignment policy overrides keyed by access package key."
  type = map(object({
    display_name                   = optional(string)
    description                    = optional(string)
    duration_in_days               = optional(number, 365)
    requests_accepted              = optional(bool, true)
    requestor_scope_type           = optional(string, "AllExistingDirectoryMemberUsers")
    approver_user_principal_names  = optional(list(string), [])
    approver_group_keys            = optional(list(string), [])
  }))
}

variable "access_package_ids" {
  description = "Access package IDs by key."
  type        = map(string)
}

variable "security_group_ids" {
  description = "Security group object IDs by key."
  type        = map(string)
}
