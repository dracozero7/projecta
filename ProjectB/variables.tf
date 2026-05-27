###############################################################################
# Variables
###############################################################################

variable "location" {
  description = "Azure region"
  type        = string
  default     = "westus3"
}

variable "new_resource_group" {
  description = "Azure Resource Group name for project"
  type        = string
  default     = "projectb_rg"
}

variable "identity" {
  description = "Azure User assign identity name"
  type        = string
  default     = "id-projectb"
}

variable "storageaccount" {
  description = "Azure Storage account"
  type        = string
  default     = "learnguayoguayotfstate"
}

variable "storageaccountrg" {
  description = "Azure Storage account Resource Group"
  type        = string
  default     = "ManagementRG"
  }

  variable "container" {
  description = "Azure Storage account Container"
  type        = string
  default     = "projectb"
  }