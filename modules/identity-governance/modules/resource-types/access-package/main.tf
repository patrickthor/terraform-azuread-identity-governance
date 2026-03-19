resource "azuread_access_package" "this" {
  for_each     = var.access_packages
  catalog_id   = var.catalog_ids[each.value.catalog_key]
  display_name = each.value.display_name
  description  = each.value.description
  hidden       = each.value.hidden
}
