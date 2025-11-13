output "instance_id" {
  description = "OCID of the compute instance"
  value       = var.create_instance ? oci_core_instance.instance[0].id : null
}

output "instance_public_ip" {
  description = "Public IP of the compute instance"
  value       = var.create_instance ? oci_core_instance.instance[0].public_ip : null
}

output "instance_private_ip" {
  description = "Private IP of the compute instance"
  value       = var.create_instance ? oci_core_instance.instance[0].private_ip : null
}

output "block_volume_id" {
  description = "OCID of the block volume"
  value       = var.create_block_volume ? oci_core_volume.block_volume[0].id : null
}

output "load_balancer_id" {
  description = "OCID of the load balancer"
  value       = var.create_load_balancer ? oci_load_balancer_load_balancer.lb[0].id : null
}

output "load_balancer_ip" {
  description = "IP address of the load balancer"
  value       = var.create_load_balancer ? oci_load_balancer_load_balancer.lb[0].ip_address_details[0].ip_address : null
}

