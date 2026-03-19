# ==============================================================================
# Small Enterprise Identity Governance Setup
#
# Realistic starting point for a small organisation (~50-200 people).
# Provisions:
#   - 1 catalog (IT department)
#   - 2 access packages (Azure platform read, Azure platform contribute)
#   - 2 security groups (linked to packages, role-assignable)
#   - 1 assignment policy override (shorter duration for contribute)
#   - 1 directory role (Global Reader for the read group)
#   - 1 RBAC assignment (Reader at subscription scope for the read group)
#   - 1 quarterly access review on the contribute package
#
# Replace all [placeholder] values with your tenant-specific data.
# ==============================================================================

catalogs = {
  it = {
    display_name = "IT Department"
    description  = "Access packages managed by the IT team"
  }
}

access_packages = {
  azure_read = {
    catalog_key  = "it"
    display_name = "Azure Platform - Read"
    description  = "Read-only access to Azure resources and Entra directory"
    approver_member_user_principal_names = ["[approver-upn]"]
  }
  azure_contribute = {
    catalog_key  = "it"
    display_name = "Azure Platform - Contribute"
    description  = "Contributor access to Azure resources"
    approver_member_user_principal_names = ["[approver-upn]"]
  }
}

assignment_policies = {
  azure_contribute = {
    display_name         = "Contribute - 90 Day Policy"
    description          = "Short-lived contributor access with manager approval"
    duration_in_days     = 90
    requests_accepted    = true
    requestor_scope_type = "AllExistingDirectoryMemberUsers"
    approver_user_principal_names = ["[manager-upn]"]
  }
}

security_groups = {
  azure_readers = {
    display_name       = "SG - Azure Platform Readers"
    description        = "Members get read-only Azure and Entra access"
    assignable_to_role = true
    package_links = [
      {
        access_package_key = "azure_read"
        access_type        = "Member"
      }
    ]
  }
  azure_contributors = {
    display_name       = "SG - Azure Platform Contributors"
    description        = "Members get contributor Azure access"
    assignable_to_role = false
    package_links = [
      {
        access_package_key = "azure_contribute"
        access_type        = "Member"
      }
    ]
  }
}

azuread_directory_role_assignments = {
  readers_global_reader = {
    principal_group_key = "azure_readers"
    role_display_name   = "Global Reader"
    directory_scope_id  = "/"
  }
}

azurerm_role_assignments = {
  readers_subscription_reader = {
    principal_group_key  = "azure_readers"
    role_definition_name = "Reader"
    scope                = "/subscriptions/[subscription-id]"
  }
  contributors_subscription_contributor = {
    principal_group_key  = "azure_contributors"
    role_definition_name = "Contributor"
    scope                = "/subscriptions/[subscription-id]"
  }
}

access_reviews = {
  contribute_quarterly = {
    access_package_key        = "azure_contribute"
    display_name              = "Azure Contribute - Quarterly Review"
    description_for_admins    = "Quarterly review of contributor access"
    description_for_reviewers = "Confirm this user still needs contributor access"
    instance_duration_in_days = 14
    recurrence_pattern_type   = "absoluteMonthly"
    recurrence_interval       = 3
    recurrence_range_type     = "noEnd"
    recurrence_start_date     = "2026-04-01"

    reviewer_user_principal_names = ["[reviewer-upn]"]

    settings = {
      justification_required       = true
      recommendations_enabled      = true
      auto_apply_decisions_enabled = false
      default_decision             = "None"
    }
  }
}
