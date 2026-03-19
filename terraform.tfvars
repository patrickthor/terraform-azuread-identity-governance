# ============================================================
# Identity Governance Topology
# Relationship chain:
# catalogs -> access_packages -> (auto approver groups + assignment policies)
# and catalogs/access_packages <- security_groups.package_links for target access groups
# Then optional layers: assignment_policies, PAM schedules, directory roles, access reviews
# ============================================================

# --- 1) Catalogs (top-level containers for access packages) ---
catalogs = {
  platform = {
    display_name = "Platform Identity Catalog"
    description  = "Access packages for landing zone platform operations"
  }
  business = {
    display_name = "Business Workload Catalog"
    description  = "Access packages for business workload operations"
  }
}

# --- 2) Access Packages (each package references catalogs.<catalog_key>) ---
# Relation: access_packages.<package_key>.approver_member_user_principal_names drives
# auto-generated approver groups (<package_key>_approvers) and policy approver wiring.
# This field is required for every package.
access_packages = {
  identity_control = {
    catalog_key  = "platform"
    display_name = "Identity Control Access"
    description  = "Access package for identity governance and directory control capabilities"
    approver_member_user_principal_names = [
      "patrick.thor_bouvet.no#EXT#@t16rpocazl.onmicrosoft.com"
    ]
  }
  platform_controls = {
    catalog_key  = "platform"
    display_name = "Platform Controls Access"
    description  = "Access package for platform control-plane operations"
    approver_member_user_principal_names = [
      "patrick.thor_bouvet.no#EXT#@t16rpocazl.onmicrosoft.com"
    ]
  }
  customer_1_read = {
    catalog_key  = "business"
    display_name = "James Workshop Read Access"
    description  = "Dedicated read-only access package for James Workshop"
    approver_member_user_principal_names = [
      "patrick.thor_bouvet.no#EXT#@t16rpocazl.onmicrosoft.com"
    ]
  }
  customer_2_read = {
    catalog_key  = "business"
    display_name = "Imperial Janitorial Services Read Access"
    description  = "Dedicated read-only access package for Imperial Janitorial Services"
    approver_member_user_principal_names = [
      "patrick.thor_bouvet.no#EXT#@t16rpocazl.onmicrosoft.com"
    ]
  }
}

# --- 3) Assignment Policies (key must match access_packages key) ---
# Relation: assignment_policies.<package_key> -> access_packages.<package_key>
# Approver groups are auto-generated per access package, so explicit approver_group_keys
# are optional unless you need custom override behavior.
assignment_policies = {
  identity_control = {
    display_name         = "Identity Control - Standard"
    description          = "Standard request policy for identity control access"
    duration_in_days     = 180
    requests_accepted    = true
    requestor_scope_type = "AllExistingDirectorySubjects"
  }

  platform_controls = {
    display_name         = "Platform Controls - Approval Required"
    description          = "Controlled request policy for platform control operations"
    duration_in_days     = 90
    requests_accepted    = true
    requestor_scope_type = "AllExistingDirectorySubjects"
  }

  customer_1_read = {
    display_name         = "James Workshop Read - Standard"
    description          = "Controlled request policy for James Workshop read access"
    duration_in_days     = 180
    requests_accepted    = true
    requestor_scope_type = "AllExistingDirectorySubjects"
  }

  customer_2_read = {
    display_name         = "Imperial Janitorial Services Read - Standard"
    description          = "Controlled request policy for Imperial Janitorial Services read access"
    duration_in_days     = 180
    requests_accepted    = true
    requestor_scope_type = "AllExistingDirectorySubjects"
  }
}

# --- 4) Security Groups and Package Links ---
# Relation: security_groups.*.package_links[].access_package_key -> access_packages key
# This drives catalog and package association resources.
# Note: approver groups are auto-generated from access_packages and do not need to be declared here.
security_groups = {
  platform_readers = {
    display_name       = "Identity Control Team"
    description        = "Security group for identity control access (Entra roles only)"
    assignable_to_role = true
    package_links = [
      {
        access_package_key = "identity_control"
        access_type        = "Member"
      }
    ]
  }

  platform_ops_team = {
    display_name       = "Platform Operations Team"
    description        = "Privileged role-bearing group (RBAC assignments) activated through PIM"
    assignable_to_role = true
  }

  customer_1 = {
    display_name = "James Workshop"
    description  = "Security group for James Workshop users with dedicated least-privilege read access"
    package_links = [
      {
        access_package_key = "customer_1_read"
        access_type        = "Member"
      }
    ]
  }

  customer_2 = {
    display_name = "Imperial Janitorial Services"
    description  = "Security group for Imperial Janitorial Services users with dedicated least-privilege read access"
    package_links = [
      {
        access_package_key = "customer_2_read"
        access_type        = "Member"
      }
    ]
  }

  platform_pam_principals = {
    display_name = "Platform PAM Principals"
    description  = "Access package-assigned principals eligible to activate into Platform Operations Team via PIM"
    package_links = [
      {
        access_package_key = "platform_controls"
        access_type        = "Member"
      }
    ]
  }

}

# --- 5) PAM Eligibility Schedules (optional) ---
# Relation:
# - group_key -> target group in security_groups
# - principal_group_key -> principal group in security_groups
# - access_package_key should be linked from principal_group_key via package_links
pam_eligibility_schedules = {
  platform_ops_owner_eligibility = {
    group_key            = "platform_ops_team"
    access_package_key   = "platform_controls"
    principal_group_key  = "platform_pam_principals"
    assignment_type      = "member"
    duration             = "PT8H"
    permanent_assignment = false
    justification        = "Eligible member activation into Platform Operations Team for privileged role use"
  }

}

# --- 6) PAM Active Assignment Schedules (optional) ---
# Same key relationships as pam_eligibility_schedules.
pam_assignment_schedules = {}

# --- 7) Entra Directory Role Assignments (optional) ---
# Relation: principal_group_key -> security_groups key
azuread_directory_role_assignments = {
  identity_control_global_reader = {
    principal_group_key = "platform_readers"
    role_display_name   = "Global Reader"
    directory_scope_id  = "/"
  }
}

# --- 7b) Azure RBAC Role Assignments (optional) ---
# Relation: principal_group_key -> security_groups key
# Use management group, subscription, resource group, or resource scope IDs.
azurerm_role_assignments = {
  platform_controls_root_mg_owner = {
    principal_group_key  = "platform_ops_team"
    role_definition_name = "8e3af657-a8ff-443c-a75c-2fe8c4bcb635"
    scope                = "/providers/Microsoft.Management/managementGroups/8aacb043-2429-460e-b9d1-d81459e9330e"
  }

  platform_controls_subscription_reader = {
    principal_group_key  = "platform_ops_team"
    role_definition_name = "Reader"
    scope                = "/subscriptions/8f01da4c-6a92-49e3-94ec-847df25de1aa"
  }

  customer_1_nort_subscription_reader = {
    principal_group_key  = "customer_1"
    role_definition_name = "Reader"
    scope                = "/subscriptions/e4779d13-9b75-4577-aba1-5e964a9e1f3c"
  }

  customer_2_random_subscription_reader = {
    principal_group_key  = "customer_2"
    role_definition_name = "Reader"
    scope                = "/subscriptions/61a5c972-6381-4d85-b1e0-032d5b3246b3"
  }
}

# --- 8) Access Reviews ---
# Relation: access_reviews.*.access_package_key -> access_packages key
# Default reviewers use the package approver group: <access_package_key>_approvers.
# Optional overrides:
# - reviewer_group_keys: custom security group keys in security_groups
# - reviewer_user_principal_names: additional explicit reviewer users by UPN
access_reviews = {
  identity_control_quarterly = {
    access_package_key        = "identity_control"
    display_name              = "Identity Control Quarterly Review"
    description_for_admins    = "Quarterly attestation for identity control access"
    description_for_reviewers = "Review and confirm continued need for identity control access"
    instance_duration_in_days = 14
    recurrence_pattern_type   = "absoluteMonthly"
    recurrence_interval       = 3
    recurrence_range_type     = "noEnd"
    recurrence_start_date     = "2026-04-01"

    settings = {
      auto_apply_decisions_enabled = false
      default_decision_enabled     = false
      default_decision             = "None"
    }
  }

  platform_controls_monthly = {
    access_package_key        = "platform_controls"
    display_name              = "Platform Controls Monthly Review"
    description_for_admins    = "Monthly attestation for platform controls access"
    description_for_reviewers = "Validate whether platform control access is still required"
    instance_duration_in_days = 10
    recurrence_pattern_type   = "absoluteMonthly"
    recurrence_interval       = 1
    recurrence_range_type     = "noEnd"
    recurrence_start_date     = "2026-04-01"

    settings = {
      auto_apply_decisions_enabled = false
      default_decision_enabled     = false
      default_decision             = "None"
    }
  }

  customer_1_quarterly = {
    access_package_key        = "customer_1_read"
    display_name              = "James Workshop Read Quarterly Review"
    description_for_admins    = "Quarterly attestation for James Workshop dedicated read access"
    description_for_reviewers = "Review and confirm continued need for James Workshop access"
    instance_duration_in_days = 14
    recurrence_pattern_type   = "absoluteMonthly"
    recurrence_interval       = 3
    recurrence_range_type     = "noEnd"
    recurrence_start_date     = "2026-04-01"

    settings = {
      auto_apply_decisions_enabled = false
      default_decision_enabled     = false
      default_decision             = "None"
    }
  }

  customer_2_quarterly = {
    access_package_key        = "customer_2_read"
    display_name              = "Imperial Janitorial Services Read Quarterly Review"
    description_for_admins    = "Quarterly attestation for Imperial Janitorial Services dedicated read access"
    description_for_reviewers = "Review and confirm continued need for Imperial Janitorial Services access"
    instance_duration_in_days = 14
    recurrence_pattern_type   = "absoluteMonthly"
    recurrence_interval       = 3
    recurrence_range_type     = "noEnd"
    recurrence_start_date     = "2026-04-01"

    settings = {
      auto_apply_decisions_enabled = false
      default_decision_enabled     = false
      default_decision             = "None"
    }
  }
}