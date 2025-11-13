variable "tenancy_ocid" {
  description = "OCID of the tenancy"
  type        = string
}

variable "compartment_id" {
  description = "OCID of the compartment"
  type        = string
}

variable "vcn_name" {
  description = "Name of the VCN"
  type        = string
}

variable "vcn_cidr_blocks" {
  description = "CIDR blocks for the VCN"
  type        = list(string)
}

variable "vcn_dns_label" {
  description = "DNS label for the VCN"
  type        = string
  default     = ""
}

variable "create_internet_gateway" {
  description = "Whether to create Internet Gateway"
  type        = bool
  default     = true
}

variable "create_nat_gateway" {
  description = "Whether to create NAT Gateway"
  type        = bool
  default     = true
}

variable "create_service_gateway" {
  description = "Whether to create Service Gateway"
  type        = bool
  default     = true
}

variable "create_public_subnet" {
  description = "Whether to create public subnet"
  type        = bool
  default     = true
}

variable "public_subnet_cidr" {
  description = "CIDR block for public subnet"
  type        = string
  default     = ""
}

variable "public_subnet_dns_label" {
  description = "DNS label for public subnet"
  type        = string
  default     = ""
}

variable "create_private_subnet" {
  description = "Whether to create private subnet"
  type        = bool
  default     = true
}

variable "private_subnet_cidr" {
  description = "CIDR block for private subnet"
  type        = string
  default     = ""
}

variable "private_subnet_dns_label" {
  description = "DNS label for private subnet"
  type        = string
  default     = ""
}

variable "create_db_subnet" {
  description = "Whether to create database subnet"
  type        = bool
  default     = false
}

variable "db_subnet_cidr" {
  description = "CIDR block for database subnet"
  type        = string
  default     = ""
}

variable "db_subnet_dns_label" {
  description = "DNS label for database subnet"
  type        = string
  default     = ""
}

variable "freeform_tags" {
  description = "Freeform tags"
  type        = map(string)
  default     = {}
}

