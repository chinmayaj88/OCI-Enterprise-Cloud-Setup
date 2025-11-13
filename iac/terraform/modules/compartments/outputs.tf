output "compartment_id" {
  description = "OCID of the created compartment"
  value       = oci_identity_compartment.compartment.id
}

output "compartment_name" {
  description = "Name of the created compartment"
  value       = oci_identity_compartment.compartment.name
}

