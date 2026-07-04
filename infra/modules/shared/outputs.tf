output "resource_group_id" {
  description = "Resource ID of the shared resource group."
  value       = module.resource_group.resource_id
}

output "resource_group_name" {
  description = "Name of the shared resource group."
  value       = module.resource_group.name
}

output "key_vault_name" {
  description = "Name of the shared Key Vault (includes unique suffix)."
  value       = azurerm_key_vault.this.name
}

output "key_vault_id" {
  description = "Resource ID of the shared Key Vault."
  value       = azurerm_key_vault.this.id
}

output "key_vault_uri" {
  description = "URI of the shared Key Vault (for Databricks secret scope)."
  value       = azurerm_key_vault.this.vault_uri
}
