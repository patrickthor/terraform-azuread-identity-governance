locals {
  effective_assignment_policies = {
    for package_key, package in var.access_packages :
    package_key => merge(
      {
        display_name                   = "${package.display_name} Assignment Policy"
        description                    = "Default assignment policy for ${package.display_name}"
        duration_in_days               = 365
        requests_accepted              = true
        requestor_scope_type           = "AllExistingDirectoryMemberUsers"
        approver_user_principal_names  = []
        approver_group_keys            = []
      },
      try(var.assignment_policies[package_key], {})
    )
  }

  assignment_policy_approver_upn_map = {
    for upn in distinct(flatten([
      for policy in values(local.effective_assignment_policies) : policy.approver_user_principal_names
    ])) :
    lower(upn) => upn
  }
}

data "azuread_user" "assignment_policy_approver" {
  for_each            = local.assignment_policy_approver_upn_map
  user_principal_name = each.value
}

resource "azuread_access_package_assignment_policy" "this" {
  for_each          = local.effective_assignment_policies
  access_package_id = var.access_package_ids[each.key]
  display_name      = each.value.display_name
  description       = each.value.description
  duration_in_days  = each.value.duration_in_days

  requestor_settings {
    requests_accepted = each.value.requests_accepted
    scope_type        = each.value.requestor_scope_type
  }

  dynamic "approval_settings" {
    for_each = (length(each.value.approver_user_principal_names) > 0 || length(each.value.approver_group_keys) > 0) ? [1] : []

    content {
      approval_required                = true
      approval_required_for_extension  = false
      requestor_justification_required = true

      approval_stage {
        approval_timeout_in_days        = 14
        approver_justification_required = true
        alternative_approval_enabled    = false

        dynamic "primary_approver" {
          for_each = each.value.approver_user_principal_names

          content {
            object_id    = data.azuread_user.assignment_policy_approver[lower(primary_approver.value)].object_id
            subject_type = "singleUser"
            backup       = false
          }
        }

        dynamic "primary_approver" {
          for_each = each.value.approver_group_keys

          content {
            object_id    = var.security_group_ids[primary_approver.value]
            subject_type = "groupMembers"
            backup       = false
          }
        }
      }
    }
  }
}
