# Networking Module
# Creates VCN, subnets, gateways, route tables, and security lists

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

# Create VCN
resource "oci_core_vcn" "vcn" {
  compartment_id = var.compartment_id
  cidr_blocks    = var.vcn_cidr_blocks
  display_name   = var.vcn_name
  dns_label      = var.vcn_dns_label

  freeform_tags = merge(
    var.freeform_tags,
    {
      "ManagedBy" = "Terraform"
    }
  )
}

# Internet Gateway
resource "oci_core_internet_gateway" "igw" {
  count          = var.create_internet_gateway ? 1 : 0
  compartment_id = var.compartment_id
  vcn_id         = oci_core_vcn.vcn.id
  display_name   = "${var.vcn_name}-igw"
  enabled        = true

  freeform_tags = var.freeform_tags
}

# NAT Gateway
resource "oci_core_nat_gateway" "nat" {
  count          = var.create_nat_gateway ? 1 : 0
  compartment_id = var.compartment_id
  vcn_id         = oci_core_vcn.vcn.id
  display_name   = "${var.vcn_name}-nat"

  freeform_tags = var.freeform_tags
}

# Service Gateway
resource "oci_core_service_gateway" "sgw" {
  count          = var.create_service_gateway ? 1 : 0
  compartment_id = var.compartment_id
  vcn_id         = oci_core_vcn.vcn.id
  display_name   = "${var.vcn_name}-sgw"

  services {
    service_id = data.oci_core_services.all_services.services[0].id
  }

  freeform_tags = var.freeform_tags
}

# Get all OCI services
data "oci_core_services" "all_services" {
  filter {
    name   = "name"
    values = ["All .* Services In Oracle Services Network"]
    regex  = true
  }
}

# Route Table for Public Subnet
resource "oci_core_route_table" "public_rt" {
  count          = var.create_public_subnet ? 1 : 0
  compartment_id = var.compartment_id
  vcn_id         = oci_core_vcn.vcn.id
  display_name   = "${var.vcn_name}-public-rt"

  route_rules {
    network_entity_id = oci_core_internet_gateway.igw[0].id
    destination       = "0.0.0.0/0"
    destination_type  = "CIDR_BLOCK"
  }

  freeform_tags = var.freeform_tags
}

# Route Table for Private Subnet
resource "oci_core_route_table" "private_rt" {
  count          = var.create_private_subnet ? 1 : 0
  compartment_id = var.compartment_id
  vcn_id         = oci_core_vcn.vcn.id
  display_name   = "${var.vcn_name}-private-rt"

  dynamic "route_rules" {
    for_each = var.create_nat_gateway ? [1] : []
    content {
      network_entity_id = oci_core_nat_gateway.nat[0].id
      destination       = "0.0.0.0/0"
      destination_type  = "CIDR_BLOCK"
    }
  }

  dynamic "route_rules" {
    for_each = var.create_service_gateway ? [1] : []
    content {
      network_entity_id = oci_core_service_gateway.sgw[0].id
      destination       = data.oci_core_services.all_services.services[0].cidr_block
      destination_type  = "SERVICE_CIDR_BLOCK"
    }
  }

  freeform_tags = var.freeform_tags
}

# Security List for Public Subnet
resource "oci_core_security_list" "public_sl" {
  count          = var.create_public_subnet ? 1 : 0
  compartment_id = var.compartment_id
  vcn_id         = oci_core_vcn.vcn.id
  display_name   = "${var.vcn_name}-public-sl"

  # Ingress rules
  ingress_security_rules {
    protocol    = "6" # TCP
    source      = "0.0.0.0/0"
    description = "Allow HTTP"
    
    tcp_options {
      min = 80
      max = 80
    }
  }

  ingress_security_rules {
    protocol    = "6" # TCP
    source      = "0.0.0.0/0"
    description = "Allow HTTPS"
    
    tcp_options {
      min = 443
      max = 443
    }
  }

  ingress_security_rules {
    protocol    = "6" # TCP
    source      = var.vcn_cidr_blocks[0]
    description = "Allow SSH from VCN"
    
    tcp_options {
      min = 22
      max = 22
    }
  }

  # Egress rules
  egress_security_rules {
    protocol         = "all"
    destination      = "0.0.0.0/0"
    description      = "Allow all outbound"
    destination_type = "CIDR_BLOCK"
  }

  freeform_tags = var.freeform_tags
}

# Security List for Private Subnet
resource "oci_core_security_list" "private_sl" {
  count          = var.create_private_subnet ? 1 : 0
  compartment_id = var.compartment_id
  vcn_id         = oci_core_vcn.vcn.id
  display_name   = "${var.vcn_name}-private-sl"

  # Ingress rules
  ingress_security_rules {
    protocol    = "all"
    source      = var.vcn_cidr_blocks[0]
    description = "Allow all from VCN"
  }

  # Egress rules
  egress_security_rules {
    protocol         = "all"
    destination      = "0.0.0.0/0"
    description      = "Allow all outbound"
    destination_type = "CIDR_BLOCK"
  }

  freeform_tags = var.freeform_tags
}

# Public Subnet
resource "oci_core_subnet" "public_subnet" {
  count                      = var.create_public_subnet ? 1 : 0
  compartment_id            = var.compartment_id
  vcn_id                    = oci_core_vcn.vcn.id
  cidr_block                = var.public_subnet_cidr
  display_name              = "${var.vcn_name}-public-subnet"
  availability_domain        = data.oci_identity_availability_domains.ads.availability_domains[0].name
  route_table_id             = oci_core_route_table.public_rt[0].id
  security_list_ids          = [oci_core_security_list.public_sl[0].id]
  prohibit_public_ip_on_vnic = false
  dns_label                  = var.public_subnet_dns_label

  freeform_tags = var.freeform_tags
}

# Private Subnet
resource "oci_core_subnet" "private_subnet" {
  count                      = var.create_private_subnet ? 1 : 0
  compartment_id            = var.compartment_id
  vcn_id                    = oci_core_vcn.vcn.id
  cidr_block                = var.private_subnet_cidr
  display_name              = "${var.vcn_name}-private-subnet"
  availability_domain        = data.oci_identity_availability_domains.ads.availability_domains[0].name
  route_table_id             = oci_core_route_table.private_rt[0].id
  security_list_ids          = [oci_core_security_list.private_sl[0].id]
  prohibit_public_ip_on_vnic = true
  dns_label                  = var.private_subnet_dns_label

  freeform_tags = var.freeform_tags
}

# Database Subnet (Optional)
resource "oci_core_subnet" "db_subnet" {
  count                      = var.create_db_subnet ? 1 : 0
  compartment_id            = var.compartment_id
  vcn_id                    = oci_core_vcn.vcn.id
  cidr_block                = var.db_subnet_cidr
  display_name              = "${var.vcn_name}-db-subnet"
  availability_domain        = data.oci_identity_availability_domains.ads.availability_domains[0].name
  route_table_id             = oci_core_route_table.private_rt[0].id
  security_list_ids          = [oci_core_security_list.private_sl[0].id]
  prohibit_public_ip_on_vnic = true
  dns_label                  = var.db_subnet_dns_label

  freeform_tags = var.freeform_tags
}
