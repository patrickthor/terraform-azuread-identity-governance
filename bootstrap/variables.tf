variable "identity_name" {
  description = "Name for the managed identity (e.g. id-idgov-poc-bvt)."
  type        = string
}

variable "resource_group_name" {
  description = "Resource group for the managed identity."
  type        = string
}

variable "location" {
  description = "Azure region."
  type        = string
}

variable "create_resource_group" {
  description = "Whether to create the resource group."
  type        = bool
  default     = false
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
  description = "Resource ID of the state storage account for tfstate access. If null, skips the role assignment."
  type        = string
  default     = null
}
