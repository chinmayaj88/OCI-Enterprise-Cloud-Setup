# Compartments Module
# Creates OCI compartments with proper tagging

terraform {
  required_providers {
    oci = {
      source  = "oracle/oci"
      version = "~> 5.0"
    }
  }
}

# Create compartment
resource "oci_identity_compartment" "compartment" {
  compartment_id = var.parent_compartment_id
  name           = var.compartment_name
  description    = var.description
  enable_delete  = var.enable_delete

  freeform_tags = merge(
    var.freeform_tags,
    {
      "ManagedBy" = "Terraform"
    }
  )

  defined_tags = var.defined_tags

  lifecycle {
    ignore_changes = [defined_tags, freeform_tags]
  }
}
