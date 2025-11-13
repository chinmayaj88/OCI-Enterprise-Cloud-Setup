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

