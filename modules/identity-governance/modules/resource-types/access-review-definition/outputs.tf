output "access_review_definition_ids" {
  description = "Access review definition IDs by key."
  value       = { for k, v in msgraph_resource.this : k => v.output.id }
}
