# Compute Module
# Creates compute instances, block volumes, load balancers

terraform {
  required_providers {
    oci = {
      source  = "oracle/oci"
      version = "~> 5.0"
    }
  }
}

# Get availability domains
data "oci_identity_availability_domains" "ads" {
  compartment_id = var.tenancy_ocid
}

# Get image OCID
data "oci_core_images" "images" {
  compartment_id           = var.compartment_id
  operating_system         = var.instance_os
  operating_system_version = var.instance_os_version
  shape                    = var.instance_shape
  sort_by                  = "TIMECREATED"
  sort_order               = "DESC"
}

# Get instance shape configuration
data "oci_core_shape" "shape" {
  count          = var.create_instance ? 1 : 0
  compartment_id = var.compartment_id
  shape_name     = var.instance_shape
  image_id       = data.oci_core_images.images.images[0].id
}

# Create Compute Instance
resource "oci_core_instance" "instance" {
  count          = var.create_instance ? 1 : 0
  compartment_id = var.compartment_id
  display_name   = var.instance_name
  shape          = var.instance_shape
  availability_domain = data.oci_identity_availability_domains.ads.availability_domains[var.availability_domain_index].name

  create_vnic_details {
    subnet_id        = var.subnet_id
    assign_public_ip = var.assign_public_ip
    hostname_label   = var.hostname_label
  }

  source_details {
    source_type = "image"
    source_id   = data.oci_core_images.images.images[0].id
  }

  metadata = {
    ssh_authorized_keys = var.ssh_public_key
    user_data           = var.user_data
  }

  freeform_tags = merge(
    var.freeform_tags,
    {
      "ManagedBy" = "Terraform"
    }
  )

  lifecycle {
    ignore_changes = [defined_tags, freeform_tags]
  }
}

# Block Volume
resource "oci_core_volume" "block_volume" {
  count          = var.create_block_volume ? 1 : 0
  compartment_id = var.compartment_id
  display_name   = var.block_volume_name
  size_in_gbs    = var.block_volume_size
  vpus_per_gb    = var.block_volume_vpus_per_gb

  freeform_tags = var.freeform_tags
}

# Attach Block Volume to Instance
resource "oci_core_volume_attachment" "volume_attachment" {
  count        = var.create_instance && var.create_block_volume ? 1 : 0
  attachment_type = "paravirtualized"
  instance_id     = oci_core_instance.instance[0].id
  volume_id       = oci_core_volume.block_volume[0].id
  display_name    = "${var.instance_name}-volume-attachment"
}

# Load Balancer
resource "oci_load_balancer_load_balancer" "lb" {
  count          = var.create_load_balancer ? 1 : 0
  compartment_id = var.compartment_id
  display_name   = var.load_balancer_name
  shape          = var.load_balancer_shape
  is_private     = var.load_balancer_is_private

  subnet_ids = var.load_balancer_subnet_ids

  freeform_tags = var.freeform_tags
}

# Load Balancer Backend Set
resource "oci_load_balancer_backend_set" "backend_set" {
  count            = var.create_load_balancer && var.create_backend_set ? 1 : 0
  load_balancer_id = oci_load_balancer_load_balancer.lb[0].id
  name             = var.backend_set_name
  policy           = var.backend_set_policy

  health_checker {
    protocol          = var.health_check_protocol
    port              = var.health_check_port
    url_path          = var.health_check_url_path
    interval_ms       = var.health_check_interval
    timeout_in_millis = var.health_check_timeout
    retries           = var.health_check_retries
  }
}

# Load Balancer Listener
resource "oci_load_balancer_listener" "listener" {
  count            = var.create_load_balancer && var.create_listener ? 1 : 0
  load_balancer_id = oci_load_balancer_load_balancer.lb[0].id
  name             = var.listener_name
  default_backend_set_name = var.backend_set_name
  port             = var.listener_port
  protocol         = var.listener_protocol
}
