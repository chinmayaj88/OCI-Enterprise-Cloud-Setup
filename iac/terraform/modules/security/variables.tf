variable "compartment_id" {
  description = "OCID of the compartment"
  type        = string
}

variable "create_vault" {
  description = "Whether to create OCI Vault"
  type        = bool
  default     = false
}

variable "vault_name" {
  description = "Name of the Vault"
  type        = string
  default     = ""
}

variable "vault_type" {
  description = "Type of Vault (DEFAULT or VIRTUAL_PRIVATE)"
  type        = string
  default     = "DEFAULT"
}

variable "create_master_key" {
  description = "Whether to create master encryption key"
  type        = bool
  default     = false
}

variable "master_key_name" {
  description = "Name of the master encryption key"
  type        = string
  default     = ""
}

variable "key_algorithm" {
  description = "Key algorithm (AES, RSA, ECDSA)"
  type        = string
  default     = "AES"
}

variable "key_length" {
  description = "Key length in bits"
  type        = number
  default     = 32
}

variable "create_cloud_guard" {
  description = "Whether to create Cloud Guard target"
  type        = bool
  default     = false
}

variable "cloud_guard_target_name" {
  description = "Name of Cloud Guard target"
  type        = string
  default     = ""
}

variable "target_resource_id" {
  description = "OCID of the target resource for Cloud Guard"
  type        = string
  default     = ""
}

variable "target_resource_type" {
  description = "Type of target resource"
  type        = string
  default     = "COMPARTMENT"
}

variable "create_nsgs" {
  description = "Whether to create Network Security Groups"
  type        = bool
  default     = false
}

variable "vcn_id" {
  description = "OCID of the VCN for NSGs"
  type        = string
  default     = ""
}

variable "nsgs" {
  description = "Map of NSG configurations"
  type = map(object({
    name = string
    ingress_rules = list(object({
      protocol     = string
      source       = string
      source_type  = string
      port_min     = number
      port_max     = number
      description  = string
    }))
    egress_rules = list(object({
      protocol        = string
      destination     = string
      destination_type = string
      description     = string
    }))
  }))
  default = {}
}

variable "freeform_tags" {
  description = "Freeform tags"
  type        = map(string)
  default     = {}
}

