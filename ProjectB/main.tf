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

  ###############################################################################
  # NOTE: Backend details have to be manually entered
  ###############################################################################
  backend "azurerm" {
    resource_group_name  = "ManagementRG"
    storage_account_name = "learnguayoguayotfstate"
    container_name       = "bootstrap"
    key                  = "projectBeta.tfstate"
  }
}

provider "azurerm" {
  features {}
}

provider "azuread" {}



###############################################################################
# Resource Group
###############################################################################

resource "azurerm_resource_group" "project" {
  name     = var.new_resource_group
  location = var.location
}

###############################################################################
# User Assigned Managed Identity
###############################################################################

resource "azurerm_user_assigned_identity" "project" {
  name                = var.identity
  location            = azurerm_resource_group.project.location
  resource_group_name = azurerm_resource_group.project.name
}

###############################################################################
# Role Assignments
###############################################################################

resource "azurerm_role_assignment" "contributor" {
  scope                = azurerm_resource_group.project.id
  role_definition_name = "Contributor"
  principal_id         = azurerm_user_assigned_identity.project.principal_id
}

resource "azurerm_role_assignment" "user_access_admin" {
  scope                = azurerm_resource_group.project.id
  role_definition_name = "User Access Administrator"
  principal_id         = azurerm_user_assigned_identity.project.principal_id
}

###############################################################################
# Federated Identity Credential for GitHub Actions
###############################################################################
# This enables GitHub Actions OIDC authentication from:
# org: dracozero7
# repo: project
#
# Example workflow branch restriction:
# subject = "repo:dracozero7/project:ref:refs/heads/main"
###############################################################################

resource "azurerm_federated_identity_credential" "github" {
  name                = "github-project"
  resource_group_name = azurerm_resource_group.project.name
  parent_id           = azurerm_user_assigned_identity.project.id

  issuer   = "https://token.actions.githubusercontent.com"
  audience = ["api://AzureADTokenExchange"]

  subject = "repo:dracozero7/project:ref:refs/heads/main"
}

###############################################################################
# Existing Storage Account Reference
###############################################################################

data "azurerm_storage_account" "tfstate" {
  name                = var.storageaccount
  resource_group_name = var.storageaccountrg
}

###############################################################################
# Storage Container
###############################################################################

resource "azurerm_storage_container" "project" {
  name                  = var.container
  storage_account_name  = data.azurerm_storage_account.tfstate.name
  container_access_type = "private"
}

###############################################################################
# RBAC - Storage Blob Data Contributor
###############################################################################

resource "azurerm_role_assignment" "blob_contributor" {
  scope = "${data.azurerm_storage_account.tfstate.id}/blobServices/default/containers/${azurerm_storage_container.project.name}"

  role_definition_name = "Storage Blob Data Contributor"

  principal_id = azurerm_user_assigned_identity.project.principal_id
}