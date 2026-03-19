locals {
  group_package_links = flatten([
    for group_key, group in var.security_groups : [
      for link in group.package_links : {
        group_key   = group_key
        catalog_key = var.access_packages[link.access_package_key].catalog_key
      }
    ]
  ])

  group_catalog_link_map = {
    for link in local.group_package_links :
    "${link.group_key}--${link.catalog_key}" => link
  }
}

resource "azuread_access_package_resource_catalog_association" "group" {
  for_each = local.group_catalog_link_map

  catalog_id             = var.catalog_ids[each.value.catalog_key]
  resource_origin_id     = var.security_group_ids[each.value.group_key]
  resource_origin_system = "AadGroup"
}
