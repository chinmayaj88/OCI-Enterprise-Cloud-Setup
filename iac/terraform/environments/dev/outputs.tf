output "dev_instance_id" {
  description = "OCID of the dev instance"
  value       = module.dev_instance.instance_id
}

output "dev_instance_public_ip" {
  description = "Public IP of the dev instance"
  value       = module.dev_instance.instance_public_ip
}

output "dev_images_bucket_name" {
  description = "Name of the dev images bucket"
  value       = oci_objectstorage_bucket.dev_images_bucket.name
}

