variable "catalogs" {
  description = "Catalogs keyed by stable identifier."
  type = map(object({
    display_name = string
    description  = string
  }))
}
