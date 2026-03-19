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

variable "access_package_ids" {
  description = "Access package IDs by key."
  type        = map(string)
}

variable "catalog_association_ids" {
  description = "Catalog association IDs by composite key (group_key--catalog_key)."
  type        = map(string)
}
