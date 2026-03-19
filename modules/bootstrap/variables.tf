variable "identity_name" {
  description = "Name for the user-assigned managed identity (e.g. id-idgov-poc-bvt)."
  type        = string
}

variable "resource_group_name" {
  description = "Resource group to create the managed identity in."
  type        = string
}

variable "location" {
  description = "Azure region (e.g. westeurope)."
  type        = string
}

variable "create_resource_group" {
  description = "Whether to create the resource group. Set to false if it already exists."
  type        = bool
  default     = true
}

variable "github_org" {
  description = "GitHub organisation name."
  type        = string
}

variable "github_repo" {
  description = "GitHub repository name (just the repo, not org/repo)."
  type        = string
}

variable "github_branch" {
  description = "Branch to trust for OIDC federation."
  type        = string
  default     = "main"
}

variable "state_storage_account_id" {
  description = "Resource ID of the state storage account. If set, grants Storage Blob Data Contributor."
  type        = string
  default     = null
}
