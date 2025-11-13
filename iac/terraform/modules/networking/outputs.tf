output "vcn_id" {
  description = "OCID of the VCN"
  value       = oci_core_vcn.vcn.id
}

output "vcn_cidr_blocks" {
  description = "CIDR blocks of the VCN"
  value       = oci_core_vcn.vcn.cidr_blocks
}

output "internet_gateway_id" {
  description = "OCID of the Internet Gateway"
  value       = var.create_internet_gateway ? oci_core_internet_gateway.igw[0].id : null
}

output "nat_gateway_id" {
  description = "OCID of the NAT Gateway"
  value       = var.create_nat_gateway ? oci_core_nat_gateway.nat[0].id : null
}

output "service_gateway_id" {
  description = "OCID of the Service Gateway"
  value       = var.create_service_gateway ? oci_core_service_gateway.sgw[0].id : null
}

output "public_subnet_id" {
  description = "OCID of the public subnet"
  value       = var.create_public_subnet ? oci_core_subnet.public_subnet[0].id : null
}

output "private_subnet_id" {
  description = "OCID of the private subnet"
  value       = var.create_private_subnet ? oci_core_subnet.private_subnet[0].id : null
}

output "db_subnet_id" {
  description = "OCID of the database subnet"
  value       = var.create_db_subnet ? oci_core_subnet.db_subnet[0].id : null
}

output "public_route_table_id" {
  description = "OCID of the public route table"
  value       = var.create_public_subnet ? oci_core_route_table.public_rt[0].id : null
}

output "private_route_table_id" {
  description = "OCID of the private route table"
  value       = var.create_private_subnet ? oci_core_route_table.private_rt[0].id : null
}

