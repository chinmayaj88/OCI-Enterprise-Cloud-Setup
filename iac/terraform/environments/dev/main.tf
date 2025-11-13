# Development Environment Configuration
# Additional resources specific to dev environment

terraform {
  required_version = ">= 1.0"
  
  required_providers {
    oci = {
      source  = "oracle/oci"
      version = "~> 5.0"
    }
  }
}

# Use outputs from main configuration
# Note: In production, use remote state or data sources
variable "ecommerce_dev_compartment_id" {
  description = "OCID of ecommerce-dev compartment"
  type        = string
}

variable "ecommerce_dev_public_subnet_id" {
  description = "OCID of ecommerce-dev public subnet"
  type        = string
}

variable "ecommerce_dev_private_subnet_id" {
  description = "OCID of ecommerce-dev private subnet"
  type        = string
}

variable "tenancy_ocid" {
  description = "OCID of the tenancy"
  type        = string
}

variable "ssh_public_key" {
  description = "SSH public key for instances"
  type        = string
  default     = ""
}

# Provider configuration
provider "oci" {
  # Configure via environment variables or terraform.tfvars
  # tenancy_ocid, user_ocid, fingerprint, private_key_path, region
}

# Example: Development compute instance
module "dev_instance" {
  source = "../../modules/compute"

  tenancy_ocid    = var.tenancy_ocid
  compartment_id = var.ecommerce_dev_compartment_id
  create_instance = true
  instance_name   = "ecommerce-dev-app-01"
  instance_shape  = "VM.Standard.E4.Flex"
  subnet_id       = var.ecommerce_dev_public_subnet_id
  assign_public_ip = true
  ssh_public_key   = var.ssh_public_key

  freeform_tags = {
    project     = "ecommerce"
    env         = "dev"
    owner       = "ecommerce-dev-team"
    cost_center = "ecommerce-dev"
    managed_by  = "terraform"
  }
}

# Example: Development Object Storage bucket
resource "oci_objectstorage_bucket" "dev_images_bucket" {
  compartment_id = var.ecommerce_dev_compartment_id
  namespace      = data.oci_objectstorage_namespace.ns.namespace
  name           = "ecommerce-dev-images"
  access_type     = "NoPublicAccess"

  freeform_tags = {
    project     = "ecommerce"
    env         = "dev"
    owner       = "ecommerce-dev-team"
    cost_center = "ecommerce-dev"
    managed_by  = "terraform"
  }
}

data "oci_objectstorage_namespace" "ns" {
  compartment_id = var.ecommerce_dev_compartment_id
}

