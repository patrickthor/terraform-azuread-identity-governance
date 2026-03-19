terraform {
  required_version = ">= 1.5"

  # Local state by design — this is a one-time bootstrap.
  # No backend block.

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = ">= 4.0"
    }
  }
}

provider "azurerm" {
  features {}
}
