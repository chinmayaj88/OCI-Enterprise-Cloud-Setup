# Security Module
# Creates Vault, keys, Cloud Guard, Security Zones, NSGs

terraform {
  required_providers {
    oci = {
      source  = "oracle/oci"
      version = "~> 5.0"
    }
  }
}

# OCI Vault
resource "oci_kms_vault" "vault" {
  count          = var.create_vault ? 1 : 0
  compartment_id = var.compartment_id
  display_name   = var.vault_name
  vault_type     = var.vault_type

  freeform_tags = merge(
    var.freeform_tags,
    {
      "ManagedBy" = "Terraform"
    }
  )
}

# Vault Master Encryption Key
resource "oci_kms_key" "master_key" {
  count          = var.create_vault && var.create_master_key ? 1 : 0
  compartment_id = var.compartment_id
  display_name   = var.master_key_name
  vault_id       = oci_kms_vault.vault[0].id
  key_shape {
    algorithm = var.key_algorithm
    length    = var.key_length
  }
  protection_mode = var.vault_type == "DEFAULT" ? "SOFTWARE" : "HSM"

  freeform_tags = var.freeform_tags

  depends_on = [oci_kms_vault.vault]
}

# Cloud Guard Target
resource "oci_cloud_guard_target" "target" {
  count          = var.create_cloud_guard ? 1 : 0
  compartment_id = var.compartment_id
  display_name   = var.cloud_guard_target_name
  target_resource_id = var.target_resource_id
  target_resource_type = var.target_resource_type

  freeform_tags = var.freeform_tags
}

# Network Security Group
resource "oci_core_network_security_group" "nsg" {
  for_each       = var.create_nsgs ? var.nsgs : {}
  compartment_id = var.compartment_id
  vcn_id         = var.vcn_id
  display_name   = each.value.name

  freeform_tags = merge(
    var.freeform_tags,
    {
      "ManagedBy" = "Terraform"
    }
  )
}

# NSG Security Rules (Ingress)
resource "oci_core_network_security_group_security_rule" "nsg_ingress_rules" {
  for_each = var.create_nsgs ? {
    for rule in local.nsg_ingress_rules : "${rule.nsg_name}-${rule.description}" => rule
  } : {}

  network_security_group_id = oci_core_network_security_group.nsg[each.value.nsg_name].id
  direction                 = "INGRESS"
  protocol                  = each.value.protocol
  source                    = each.value.source
  source_type               = each.value.source_type

  dynamic "tcp_options" {
    for_each = each.value.protocol == "6" ? [1] : []
    content {
      destination_port_range {
        min = each.value.port_min
        max = each.value.port_max
      }
    }
  }

  dynamic "udp_options" {
    for_each = each.value.protocol == "17" ? [1] : []
    content {
      destination_port_range {
        min = each.value.port_min
        max = each.value.port_max
      }
    }
  }

  description = each.value.description
}

# NSG Security Rules (Egress)
resource "oci_core_network_security_group_security_rule" "nsg_egress_rules" {
  for_each = var.create_nsgs ? {
    for rule in local.nsg_egress_rules : "${rule.nsg_name}-${rule.description}" => rule
  } : {}

  network_security_group_id = oci_core_network_security_group.nsg[each.value.nsg_name].id
  direction                 = "EGRESS"
  protocol                  = each.value.protocol
  destination               = each.value.destination
  destination_type          = each.value.destination_type

  description = each.value.description
}

locals {
  nsg_ingress_rules = var.create_nsgs ? flatten([
    for nsg_name, nsg_config in var.nsgs : [
      for rule in nsg_config.ingress_rules : merge(rule, { nsg_name = nsg_name })
    ]
  ]) : []

  nsg_egress_rules = var.create_nsgs ? flatten([
    for nsg_name, nsg_config in var.nsgs : [
      for rule in nsg_config.egress_rules : merge(rule, { nsg_name = nsg_name })
    ]
  ]) : []
}
