resource "azuread_access_package_catalog" "this" {
  for_each     = var.catalogs
  display_name = each.value.display_name
  description  = each.value.description
}
