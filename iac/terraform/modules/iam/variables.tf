variable "tenancy_ocid" {
  description = "OCID of the tenancy"
  type        = string
}

variable "group_name" {
  description = "Name of the IAM group"
  type        = string
  default     = ""
}

variable "group_description" {
  description = "Description of the IAM group"
  type        = string
  default     = ""
}

variable "create_group" {
  description = "Whether to create the IAM group"
  type        = bool
  default     = false
}

variable "user_ids" {
  description = "List of user OCIDs to add to the group"
  type        = list(string)
  default     = []
}

variable "policy_name" {
  description = "Name of the IAM policy"
  type        = string
  default     = ""
}

variable "policy_description" {
  description = "Description of the IAM policy"
  type        = string
  default     = ""
}

variable "create_policy" {
  description = "Whether to create the IAM policy"
  type        = bool
  default     = false
}

variable "policy_compartment_id" {
  description = "OCID of the compartment where policy is created"
  type        = string
  default     = ""
}

variable "policy_statements" {
  description = "List of policy statements"
  type        = list(string)
  default     = []
}

variable "freeform_tags" {
  description = "Freeform tags"
  type        = map(string)
  default     = {}
}

