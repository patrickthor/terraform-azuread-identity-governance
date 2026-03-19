output "identity_id" {
  description = "Resource ID of the user-assigned managed identity."
  value       = azurerm_user_assigned_identity.this.id
}

output "identity_client_id" {
  description = "Client ID of the managed identity (use as AZURE_CLIENT_ID in GitHub secrets)."
  value       = azurerm_user_assigned_identity.this.client_id
}

output "identity_principal_id" {
  description = "Principal (object) ID of the managed identity (use for Graph permission grants)."
  value       = azurerm_user_assigned_identity.this.principal_id
}

output "identity_tenant_id" {
  description = "Tenant ID of the managed identity."
  value       = azurerm_user_assigned_identity.this.tenant_id
}

output "resource_group_name" {
  description = "Resource group containing the managed identity."
  value       = var.resource_group_name
}
