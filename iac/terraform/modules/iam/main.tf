# IAM Module
# Creates IAM groups, users, and policies

terraform {
  required_providers {
    oci = {
      source  = "oracle/oci"
      version = "~> 5.0"
    }
  }
}

# Create IAM Group
resource "oci_identity_group" "group" {
  count          = var.create_group ? 1 : 0
  compartment_id = var.tenancy_ocid
  name           = var.group_name
  description    = var.group_description

  freeform_tags = var.freeform_tags
}

# Add users to group
resource "oci_identity_user_group_membership" "group_membership" {
  for_each = var.create_group && length(var.user_ids) > 0 ? toset(var.user_ids) : []
  
  group_id = oci_identity_group.group[0].id
  user_id  = each.value

  lifecycle {
    create_before_destroy = true
  }
}

# Create IAM Policy
resource "oci_identity_policy" "policy" {
  count          = var.create_policy ? 1 : 0
  compartment_id = var.policy_compartment_id
  name           = var.policy_name
  description    = var.policy_description
  statements     = var.policy_statements

  freeform_tags = var.freeform_tags
}

# Outputs
output "group_id" {
  description = "OCID of the created group"
  value       = var.create_group ? oci_identity_group.group[0].id : null
}

output "group_name" {
  description = "Name of the created group"
  value       = var.create_group ? oci_identity_group.group[0].name : null
}

output "policy_id" {
  description = "OCID of the created policy"
  value       = var.create_policy ? oci_identity_policy.policy[0].id : null
}

