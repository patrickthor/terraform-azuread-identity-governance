locals {
  default_review_settings = {
    mail_notifications_enabled     = true
    reminder_notifications_enabled = true
    justification_required         = true
    recommendations_enabled        = true
    auto_apply_decisions_enabled   = false
    default_decision_enabled       = false
    default_decision               = "None"
  }

  reviewer_upn_map = {
    for upn in distinct(flatten([
      for review in values(var.access_reviews) : try(review.reviewer_user_principal_names, [])
    ])) :
    lower(upn) => upn
  }

  effective_reviewer_group_keys = {
    for review_key, review in var.access_reviews :
    review_key => (
      length(try(review.reviewer_group_keys, [])) > 0 ?
      review.reviewer_group_keys :
      ["${review.access_package_key}_approvers"]
    )
  }
}

data "azuread_user" "reviewer" {
  for_each            = local.reviewer_upn_map
  user_principal_name = each.value
}

resource "terraform_data" "review_definition_signature" {
  for_each = var.access_reviews

  input = sha1(jsonencode({
    review_definition = each.value
    access_package_id = var.access_package_ids[each.value.access_package_key]
    assignment_policy_id = var.assignment_policy_ids[each.value.access_package_key]
    catalog_id = var.catalog_ids[var.access_packages[each.value.access_package_key].catalog_key]
    reviewer_group_keys = local.effective_reviewer_group_keys[each.key]
  }))
}

resource "msgraph_resource" "this" {
  for_each    = var.access_reviews
  url         = "identityGovernance/accessReviews/definitions"
  api_version = "v1.0"

  lifecycle {
    replace_triggered_by = [terraform_data.review_definition_signature[each.key]]
  }

  response_export_values = {
    id = "id"
  }

  body = {
    displayName             = each.value.display_name
    descriptionForAdmins    = each.value.description_for_admins
    descriptionForReviewers = each.value.description_for_reviewers

    scope = {
      query     = "/beta/identityGovernance/entitlementManagement/accessPackageAssignments?$filter=(accessPackageId eq '${var.access_package_ids[each.value.access_package_key]}' and assignmentPolicyId eq '${var.assignment_policy_ids[each.value.access_package_key]}' and catalogId eq '${var.catalog_ids[var.access_packages[each.value.access_package_key].catalog_key]}')"
      queryType = "MicrosoftGraph"
    }

    reviewers = concat(
      [
        for upn in try(each.value.reviewer_user_principal_names, []) : {
          query     = "/v1.0/users/${data.azuread_user.reviewer[lower(upn)].object_id}"
          queryType = "MicrosoftGraph"
        }
      ],
      [
        for group_key in local.effective_reviewer_group_keys[each.key] : {
          query     = "/v1.0/groups/${var.security_group_ids[group_key]}/transitiveMembers/microsoft.graph.user"
          queryType = "MicrosoftGraph"
        }
      ]
    )

    settings = {
      mailNotificationsEnabled        = try(each.value.settings.mail_notifications_enabled, local.default_review_settings.mail_notifications_enabled)
      reminderNotificationsEnabled    = try(each.value.settings.reminder_notifications_enabled, local.default_review_settings.reminder_notifications_enabled)
      justificationRequiredOnApproval = try(each.value.settings.justification_required, local.default_review_settings.justification_required)
      recommendationsEnabled          = try(each.value.settings.recommendations_enabled, local.default_review_settings.recommendations_enabled)
      autoApplyDecisionsEnabled       = try(each.value.settings.auto_apply_decisions_enabled, local.default_review_settings.auto_apply_decisions_enabled)
      defaultDecisionEnabled          = try(each.value.settings.default_decision_enabled, local.default_review_settings.default_decision_enabled)
      defaultDecision                 = try(each.value.settings.default_decision, local.default_review_settings.default_decision)
      instanceDurationInDays          = each.value.instance_duration_in_days
      recurrence = {
        pattern = {
          type     = each.value.recurrence_pattern_type
          interval = each.value.recurrence_interval
        }
        range = merge(
          {
            type      = each.value.recurrence_range_type
            startDate = each.value.recurrence_start_date
          },
          each.value.recurrence_end_date != null ? { endDate = each.value.recurrence_end_date } : {},
          each.value.recurrence_occurrences != null ? { numberOfOccurrences = each.value.recurrence_occurrences } : {}
        )
      }
    }
  }
}
