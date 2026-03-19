variable "security_groups" {
  description = "Security groups keyed by stable identifier."
  type = map(object({
    package_links = optional(list(object({
      access_package_key = string
      access_type        = optional(string, "Member")
    })), [])
  }))
}

variable "access_packages" {
  description = "Access packages keyed by stable identifier."
  type = map(object({
    catalog_key = string
  }))
}

variable "catalog_ids" {
  description = "Catalog IDs by key."
  type        = map(string)
}

variable "security_group_ids" {
  description = "Security group object IDs by key."
  type        = map(string)
}
