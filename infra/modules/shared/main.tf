# ---------------------------------------------------------------------------
# MAD – shared module
# Provisions shared infrastructure used by all teams:
#   - Resource Group (rg-mad-shared-<env>)
#   - Key Vault (kv-mad-<env>) for cross-team secrets
#
# Uses Azure Verified Modules (AVM):
#   - Azure/avm-res-resources-resourcegroup
#   - Azure/avm-res-keyvault-vault
# ---------------------------------------------------------------------------

terraform {
  required_version = ">= 1.10"
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = ">= 4.37.0, < 5.0.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.5"
    }
  }
}

# Resolve tenant ID from the current authenticated session – no hardcoding needed.
data "azurerm_client_config" "current" {}

# Stable 4-char suffix so the Key Vault name is globally unique.
# Generated once and persisted in state – never changes on re-apply.
resource "random_string" "kv_suffix" {
  length  = 4
  upper   = false
  special = false
}

# ---------------------------------------------------------------------------
# Resource Group  (AVM)
# ---------------------------------------------------------------------------
module "resource_group" {
  source  = "Azure/avm-res-resources-resourcegroup/azurerm"
  version = "0.2.0"

  name     = "rg-mad-shared-${var.environment}"
  location = var.location

  tags = local.common_tags
}

# ---------------------------------------------------------------------------
# Key Vault
# Using azurerm resource directly (AVM module still uses deprecated
# enable_rbac_authorization; azurerm >= 4.x requires rbac_authorization_enabled)
# ---------------------------------------------------------------------------
resource "azurerm_key_vault" "this" {
  name                       = "kv-mad-${var.environment}-${random_string.kv_suffix.result}"
  resource_group_name        = module.resource_group.name
  location                   = var.location
  tenant_id                  = data.azurerm_client_config.current.tenant_id
  sku_name                   = "standard"
  rbac_authorization_enabled = true

  soft_delete_retention_days = 7
  purge_protection_enabled   = false # set true for prod

  tags = local.common_tags
}

# ---------------------------------------------------------------------------
# Locals
# ---------------------------------------------------------------------------
locals {
  common_tags = {
    environment = var.environment
    managed_by  = "terraform"
    project     = "mad-platform"
  }
}
