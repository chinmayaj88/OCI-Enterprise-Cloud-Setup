# ============================================================================
# Outputs
# Production-grade: Comprehensive outputs for integration and documentation
# ============================================================================

# Region Information
output "region" {
  description = "OCI region where resources are deployed"
  value       = coalesce(var.region, local.current_region.region_name)
}

output "region_code" {
  description = "Region code (BOM for Mumbai, HYD for Hyderabad)"
  value       = local.current_region.region_code
}

output "availability_domains" {
  description = "Number of availability domains in the region"
  value       = local.current_region.availability_domains
}

# Compartment Outputs
output "platform_compartment_id" {
  description = "OCID of platform compartment"
  value       = module.platform_compartment.compartment_id
}

output "platform_network_compartment_id" {
  description = "OCID of platform-network compartment"
  value       = module.platform_network_compartment.compartment_id
}

output "platform_security_compartment_id" {
  description = "OCID of platform-security compartment"
  value       = module.platform_security_compartment.compartment_id
}

output "platform_operations_compartment_id" {
  description = "OCID of platform-operations compartment"
  value       = module.platform_operations_compartment.compartment_id
}

output "projects_compartment_id" {
  description = "OCID of projects compartment"
  value       = module.projects_compartment.compartment_id
}

output "ecommerce_compartment_id" {
  description = "OCID of ecommerce compartment"
  value       = module.ecommerce_compartment.compartment_id
}

output "ecommerce_dev_compartment_id" {
  description = "OCID of ecommerce-dev compartment"
  value       = module.ecommerce_dev_compartment.compartment_id
}

output "ecommerce_stage_compartment_id" {
  description = "OCID of ecommerce-stage compartment"
  value       = module.ecommerce_stage_compartment.compartment_id
}

output "ecommerce_prod_compartment_id" {
  description = "OCID of ecommerce-prod compartment"
  value       = module.ecommerce_prod_compartment.compartment_id
}

# Outputs for IAM Groups

output "platform_admins_group_id" {
  description = "OCID of platform-admins group"
  value       = module.platform_admins_group.group_id
}

output "ecommerce_dev_team_group_id" {
  description = "OCID of ecommerce-dev-team group"
  value       = module.ecommerce_dev_team_group.group_id
}

# Networking Outputs
output "ecommerce_dev_vcn_id" {
  description = "OCID of ecommerce-dev VCN"
  value       = var.create_ecommerce_dev_network ? module.ecommerce_dev_vcn[0].vcn_id : null
}

output "ecommerce_dev_public_subnet_id" {
  description = "OCID of ecommerce-dev public subnet"
  value       = var.create_ecommerce_dev_network ? module.ecommerce_dev_vcn[0].public_subnet_id : null
}

output "ecommerce_dev_private_subnet_id" {
  description = "OCID of ecommerce-dev private subnet"
  value       = var.create_ecommerce_dev_network ? module.ecommerce_dev_vcn[0].private_subnet_id : null
}

output "ecommerce_dev_db_subnet_id" {
  description = "OCID of ecommerce-dev database subnet"
  value       = var.create_ecommerce_dev_network ? module.ecommerce_dev_vcn[0].db_subnet_id : null
}

output "ecommerce_stage_vcn_id" {
  description = "OCID of ecommerce-stage VCN"
  value       = var.create_ecommerce_stage_network ? module.ecommerce_stage_vcn[0].vcn_id : null
}

output "ecommerce_prod_vcn_id" {
  description = "OCID of ecommerce-prod VCN"
  value       = var.create_ecommerce_prod_network ? module.ecommerce_prod_vcn[0].vcn_id : null
}

# Security Outputs
output "platform_vault_id" {
  description = "OCID of platform vault"
  value       = var.enable_vault ? module.platform_vault[0].vault_id : null
  sensitive   = false
}

output "platform_master_key_id" {
  description = "OCID of platform master encryption key"
  value       = var.enable_vault ? module.platform_vault[0].master_key_id : null
  sensitive   = false
}

# Summary Output
output "deployment_summary" {
  description = "Summary of deployed infrastructure"
  value = {
    region              = coalesce(var.region, local.current_region.region_name)
    region_code         = local.current_region.region_code
    compartments_created = 10
    iam_groups_created   = 4
    iam_policies_created = 4
    vcns_created        = (var.create_ecommerce_dev_network ? 1 : 0) + (var.create_ecommerce_stage_network ? 1 : 0) + (var.create_ecommerce_prod_network ? 1 : 0)
    vault_created       = var.enable_vault ? 1 : 0
    deployment_time      = timestamp()
  }
}

