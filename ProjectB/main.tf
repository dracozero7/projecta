###############################################################################
# Terraform Configuration
###############################################################################

terraform {
  required_version = ">= 1.5.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.100"
    }

    azuread = {
      source  = "hashicorp/azuread"
      version = "~> 2.50"
    }
  }

  backend "azurerm" {
    resource_group_name  = "ManagementRG"
    storage_account_name = "learnguayoguayotfstate"
    container_name       = "bootstrap"
    key                  = "projectb.tfstate"
  }
}

provider "azurerm" {
  features {}
}

provider "azuread" {}



###############################################################################
# Resource Group
###############################################################################

resource "azurerm_resource_group" "projectb" {
  name     = "projectB"
  location = var.location
}

###############################################################################
# User Assigned Managed Identity
###############################################################################

resource "azurerm_user_assigned_identity" "projectb" {
  name                = "id-projectb"
  location            = azurerm_resource_group.projectb.location
  resource_group_name = azurerm_resource_group.projectb.name
}

###############################################################################
# Role Assignments
###############################################################################

resource "azurerm_role_assignment" "contributor" {
  scope                = azurerm_resource_group.projectb.id
  role_definition_name = "Contributor"
  principal_id         = azurerm_user_assigned_identity.projectb.principal_id
}

resource "azurerm_role_assignment" "user_access_admin" {
  scope                = azurerm_resource_group.projectb.id
  role_definition_name = "User Access Administrator"
  principal_id         = azurerm_user_assigned_identity.projectb.principal_id
}

###############################################################################
# Federated Identity Credential for GitHub Actions
###############################################################################
# This enables GitHub Actions OIDC authentication from:
# org: dracozero7
# repo: projectb
#
# Example workflow branch restriction:
# subject = "repo:dracozero7/projectb:ref:refs/heads/main"
###############################################################################

resource "azurerm_federated_identity_credential" "github" {
  name                = "github-projectb"
  resource_group_name = azurerm_resource_group.projectb.name
  parent_id           = azurerm_user_assigned_identity.projectb.id

  issuer   = "https://token.actions.githubusercontent.com"
  audience = ["api://AzureADTokenExchange"]

  subject = "repo:dracozero7/projectb:ref:refs/heads/main"
}