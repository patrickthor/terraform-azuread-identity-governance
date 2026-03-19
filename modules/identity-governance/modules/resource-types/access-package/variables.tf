variable "access_packages" {
  description = "Access packages keyed by stable identifier."
  type = map(object({
    catalog_key  = string
    display_name = string
    description  = string
    hidden       = optional(bool, false)
  }))
}

variable "catalog_ids" {
  description = "Catalog IDs by catalog key."
  type        = map(string)
}
