output "vault_id" {
  description = "OCID of the Vault"
  value       = var.create_vault ? oci_kms_vault.vault[0].id : null
}

output "master_key_id" {
  description = "OCID of the master encryption key"
  value       = var.create_vault && var.create_master_key ? oci_kms_key.master_key[0].id : null
}

output "cloud_guard_target_id" {
  description = "OCID of the Cloud Guard target"
  value       = var.create_cloud_guard ? oci_cloud_guard_target.target[0].id : null
}

output "nsg_ids" {
  description = "Map of NSG names to OCIDs"
  value       = var.create_nsgs ? { for k, v in oci_core_network_security_group.nsg : k => v.id } : {}
}

