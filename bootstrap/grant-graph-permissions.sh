#!/usr/bin/env bash
# ==============================================================================
# Grant Microsoft Graph application permissions to the managed identity.
#
# Run this AFTER `terraform apply` in the bootstrap/ folder.
# Requires: az login as a user with Application Administrator or Global Admin.
#
# Usage:
#   ./grant-graph-permissions.sh
#
# The script reads the principal ID from Terraform output automatically.
# ==============================================================================
set -euo pipefail

PRINCIPAL_ID=$(terraform output -raw identity_principal_id)
echo "Managed identity principal ID: $PRINCIPAL_ID"

GRAPH_APP_ID="00000003-0000-0000-c000-000000000000"
GRAPH_SP_ID=$(az ad sp show --id "$GRAPH_APP_ID" --query id -o tsv)

# Resolve Graph app role IDs
ENTITLEMENT_ROLE_ID=$(az ad sp show --id "$GRAPH_APP_ID" \
  --query "appRoles[?value=='EntitlementManagement.ReadWrite.All'].id | [0]" -o tsv)
ACCESS_REVIEW_ROLE_ID=$(az ad sp show --id "$GRAPH_APP_ID" \
  --query "appRoles[?value=='AccessReview.ReadWrite.All'].id | [0]" -o tsv)
PAM_ELIG_ROLE_ID=$(az ad sp show --id "$GRAPH_APP_ID" \
  --query "appRoles[?value=='PrivilegedEligibilitySchedule.ReadWrite.AzureADGroup'].id | [0]" -o tsv)
PAM_ASSIGN_ROLE_ID=$(az ad sp show --id "$GRAPH_APP_ID" \
  --query "appRoles[?value=='PrivilegedAssignmentSchedule.ReadWrite.AzureADGroup'].id | [0]" -o tsv)

echo ""
echo "Granting Graph application permissions..."

for ROLE_ID in $ENTITLEMENT_ROLE_ID $ACCESS_REVIEW_ROLE_ID $PAM_ELIG_ROLE_ID $PAM_ASSIGN_ROLE_ID; do
  az rest --method POST \
    --uri "https://graph.microsoft.com/v1.0/servicePrincipals/$PRINCIPAL_ID/appRoleAssignments" \
    --headers Content-Type=application/json \
    --body "{\"principalId\":\"$PRINCIPAL_ID\",\"resourceId\":\"$GRAPH_SP_ID\",\"appRoleId\":\"$ROLE_ID\"}" 2>/dev/null || true
done

echo ""
echo "Verifying permissions..."
az rest --method GET \
  --uri "https://graph.microsoft.com/v1.0/servicePrincipals/$PRINCIPAL_ID/appRoleAssignments" \
  --query "value[].{appRoleId:appRoleId,resourceId:resourceId}" -o table

echo ""
echo "Done. Store these values as GitHub secrets:"
echo "  AZURE_CLIENT_ID_IDGOV: $(terraform output -raw identity_client_id)"
echo "  AZURE_TENANT_ID:       $(terraform output -raw identity_tenant_id)"
