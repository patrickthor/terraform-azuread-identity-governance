locals {
  builtin_role_definition_ids = {
    Reader = "acdd72a7-3385-48ef-bd42-f606fba81ae7"
  }

  resolved_role_definition_ids = {
    for key, assignment in var.azurerm_role_assignments :
    key => (
      startswith(assignment.role_definition_name, "/providers/Microsoft.Authorization/roleDefinitions/")
      ? assignment.role_definition_name
      : (
        can(regex("^[0-9a-fA-F-]{36}$", assignment.role_definition_name))
        ? "/providers/Microsoft.Authorization/roleDefinitions/${assignment.role_definition_name}"
        : "/providers/Microsoft.Authorization/roleDefinitions/${lookup(local.builtin_role_definition_ids, assignment.role_definition_name, assignment.role_definition_name)}"
      )
    )
  }

  request_role_definition_ids = {
    for key, assignment in var.azurerm_role_assignments :
    key => (
      startswith(local.resolved_role_definition_ids[key], "/providers/Microsoft.Authorization/roleDefinitions/")
      ? (
        startswith(assignment.scope, "/providers/Microsoft.Management/managementGroups/")
        ? local.resolved_role_definition_ids[key]
        : "${assignment.scope}${local.resolved_role_definition_ids[key]}"
      )
      : local.resolved_role_definition_ids[key]
    )
  }
}

resource "azapi_resource" "this" {
  for_each = var.azurerm_role_assignments

  type      = "Microsoft.Authorization/roleAssignments@2022-04-01"
  name      = uuidv5("url", "${each.value.scope}|${local.resolved_role_definition_ids[each.key]}|${var.security_group_ids[each.value.principal_group_key]}")
  parent_id = each.value.scope

  body = {
    properties = {
      roleDefinitionId = local.request_role_definition_ids[each.key]
      principalId      = var.security_group_ids[each.value.principal_group_key]
      principalType    = "Group"
    }
  }
}
