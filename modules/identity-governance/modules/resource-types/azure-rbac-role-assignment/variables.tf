variable "azurerm_role_assignments" {
  description = "Optional Azure RBAC role assignments keyed by stable identifier."
  type = map(object({
    principal_group_key = string
    role_definition_name = string
    scope               = string
  }))
}

variable "security_group_ids" {
  description = "Security group object IDs by key."
  type        = map(string)
}
