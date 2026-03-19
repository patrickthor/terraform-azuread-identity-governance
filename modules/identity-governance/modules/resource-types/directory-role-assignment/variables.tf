variable "azuread_directory_role_assignments" {
  description = "Optional Entra directory role assignments keyed by stable identifier."
  type = map(object({
    principal_group_key = string
    role_display_name   = optional(string, "Global Reader")
    directory_scope_id  = optional(string, "/")
  }))
}

variable "security_group_ids" {
  description = "Security group object IDs by key."
  type        = map(string)
}
