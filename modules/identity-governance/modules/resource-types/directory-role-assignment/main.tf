data "azuread_directory_role_templates" "this" {}

resource "azuread_directory_role_assignment" "this" {
  for_each = var.azuread_directory_role_assignments

  role_id = one([
    for role_template in data.azuread_directory_role_templates.this.role_templates :
    role_template.object_id if lower(role_template.display_name) == lower(each.value.role_display_name)
  ])
  principal_object_id = var.security_group_ids[each.value.principal_group_key]
  directory_scope_id  = each.value.directory_scope_id

  lifecycle {
    precondition {
      condition = length([
        for rt in data.azuread_directory_role_templates.this.role_templates :
        rt.object_id if lower(rt.display_name) == lower(each.value.role_display_name)
      ]) == 1
      error_message = "Directory role '${each.value.role_display_name}' not found in tenant role templates for assignment '${each.key}'."
    }
  }
}
