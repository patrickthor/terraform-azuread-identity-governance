locals {
  group_package_links = flatten([
    for group_key, group in var.security_groups : [
      for link in group.package_links : {
        group_key          = group_key
        access_package_key = link.access_package_key
        access_type        = link.access_type
        catalog_key        = var.access_packages[link.access_package_key].catalog_key
      }
    ]
  ])

  group_package_link_map = {
    for link in local.group_package_links :
    "${link.group_key}--${link.access_package_key}--${link.access_type}" => link
  }
}

resource "azuread_access_package_resource_package_association" "group" {
  for_each = local.group_package_link_map

  access_package_id               = var.access_package_ids[each.value.access_package_key]
  catalog_resource_association_id = var.catalog_association_ids["${each.value.group_key}--${each.value.catalog_key}"]
  access_type                     = each.value.access_type
}
