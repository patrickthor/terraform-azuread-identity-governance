terraform {
  required_version = ">= 1.5"

  # Partial backend — supply the remaining values with:
  #   terraform init -backend-config=backend.hcl
  # See backend.hcl.example for the required keys.
  backend "azurerm" {}

  required_providers {
    azapi = {
      source  = "Azure/azapi"
      version = "~> 2.0"
    }
    azuread = {
      source  = "hashicorp/azuread"
      version = "~> 3.7"
    }
    msgraph = {
      source  = "microsoft/msgraph"
      version = "~> 0.3"
    }
  }
}
