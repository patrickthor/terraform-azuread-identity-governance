locals {
  member_upn_map = {
    for upn in distinct(flatten([
      for group in values(var.security_groups) : group.member_user_principal_names
    ])) :
    lower(upn) => upn
  }

  resolved_member_object_ids = {
    for group_key, group in var.security_groups :
    group_key => distinct(concat(
      coalesce(group.members, []),
      [for upn in coalesce(group.member_user_principal_names, []) : data.azuread_user.group_member[lower(upn)].object_id]
    ))
  }
}

data "azuread_user" "group_member" {
  for_each            = local.member_upn_map
  user_principal_name = each.value
}

resource "azuread_group" "this" {
  for_each = var.security_groups

  display_name            = each.value.display_name
  description             = each.value.description
  security_enabled        = true
  mail_enabled            = false
  mail_nickname           = try(each.value.mail_nickname, substr(replace(replace(lower(each.value.display_name), " ", "-"), "_", "-"), 0, 64))
  owners                  = try(each.value.owners, null)
  members                 = length(local.resolved_member_object_ids[each.key]) > 0 ? local.resolved_member_object_ids[each.key] : null
  assignable_to_role      = each.value.assignable_to_role
  prevent_duplicate_names = each.value.prevent_duplicate_names
}
