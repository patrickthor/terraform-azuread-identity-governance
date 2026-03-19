output "identity_client_id" {
  description = "Client ID — store as AZURE_CLIENT_ID_IDGOV in GitHub secrets."
  value       = module.bootstrap.identity_client_id
}

output "identity_principal_id" {
  description = "Principal ID — use in the grant-graph-permissions.sh script."
  value       = module.bootstrap.identity_principal_id
}

output "identity_tenant_id" {
  description = "Tenant ID — store as AZURE_TENANT_ID in GitHub secrets (if not already set)."
  value       = module.bootstrap.identity_tenant_id
}
