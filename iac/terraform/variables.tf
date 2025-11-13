# ============================================================================
# Provider Configuration Variables
# Production-grade: Comprehensive variable definitions with validation
# ============================================================================

variable "tenancy_ocid" {
  description = "OCID of the tenancy. Required for all OCI operations."
  type        = string
  
  validation {
    condition     = can(regex("^ocid1.tenancy", var.tenancy_ocid))
    error_message = "Tenancy OCID must be a valid OCI tenancy OCID starting with 'ocid1.tenancy'."
  }
}

variable "user_ocid" {
  description = "OCID of the IAM user for Terraform operations. Must have required permissions."
  type        = string
  
  validation {
    condition     = can(regex("^ocid1.user", var.user_ocid))
    error_message = "User OCID must be a valid OCI user OCID starting with 'ocid1.user'."
  }
}

variable "fingerprint" {
  description = "Fingerprint of the API key. Found in OCI Console under User API Keys."
  type        = string
  
  validation {
    condition     = can(regex("^([0-9a-f]{2}:){15}[0-9a-f]{2}$", var.fingerprint))
    error_message = "Fingerprint must be in format 'xx:xx:xx:xx:xx:xx:xx:xx:xx:xx:xx:xx:xx:xx:xx:xx'."
  }
}

variable "private_key_path" {
  description = "Path to the private key file (.pem) for API authentication."
  type        = string
  
  validation {
    condition     = fileexists(var.private_key_path) || can(regex("^~", var.private_key_path))
    error_message = "Private key file must exist or be a valid path (can use ~ for home directory)."
  }
}

variable "region_key" {
  description = "India region key: 'mumbai' or 'hyderabad'. Defaults to Mumbai."
  type        = string
  default     = "mumbai"
  
  validation {
    condition     = contains(["mumbai", "hyderabad"], var.region_key)
    error_message = "Region key must be either 'mumbai' or 'hyderabad'."
  }
}

variable "region" {
  description = "OCI region identifier. Auto-set based on region_key, but can be overridden."
  type        = string
  default     = null
}

# ============================================================================
# Environment and Project Configuration
# ============================================================================

variable "environment" {
  description = "Environment name (dev, stage, prod). Used for tagging and resource naming."
  type        = string
  default     = "prod"
  
  validation {
    condition     = contains(["dev", "stage", "prod"], var.environment)
    error_message = "Environment must be one of: dev, stage, prod."
  }
}

variable "cost_center" {
  description = "Cost center code for billing and cost allocation."
  type        = string
  default     = "platform-ops"
}

variable "backup_policy" {
  description = "Backup policy tag value for resources that require backups."
  type        = string
  default     = "gold"
  
  validation {
    condition     = contains(["bronze", "silver", "gold", "none"], var.backup_policy)
    error_message = "Backup policy must be one of: bronze, silver, gold, none."
  }
}

variable "compliance_tag" {
  description = "Compliance requirement tag (e.g., PCI-DSS, HIPAA, SOC2)."
  type        = string
  default     = "standard"
}

# ============================================================================
# Security Configuration
# ============================================================================

variable "vault_type" {
  description = "Vault type: 'DEFAULT' for software-backed, 'VIRTUAL_PRIVATE' for HSM-backed."
  type        = string
  default     = "DEFAULT"
  
  validation {
    condition     = contains(["DEFAULT", "VIRTUAL_PRIVATE"], var.vault_type)
    error_message = "Vault type must be either 'DEFAULT' or 'VIRTUAL_PRIVATE'."
  }
}

variable "enable_vault" {
  description = "Whether to create OCI Vault. Set to false for testing or if vault already exists."
  type        = bool
  default     = true
}

variable "enable_cloud_guard" {
  description = "Whether to enable Cloud Guard for security monitoring."
  type        = bool
  default     = true
}

# ============================================================================
# Network Configuration
# ============================================================================

variable "create_ecommerce_dev_network" {
  description = "Whether to create networking for ecommerce-dev environment."
  type        = bool
  default     = true
}

variable "create_ecommerce_stage_network" {
  description = "Whether to create networking for ecommerce-stage environment."
  type        = bool
  default     = false
}

variable "create_ecommerce_prod_network" {
  description = "Whether to create networking for ecommerce-prod environment."
  type        = bool
  default     = false
}

# ============================================================================
# IAM User Assignment
# ============================================================================

variable "platform_admin_user_ids" {
  description = "List of user OCIDs to add to platform-admins group. Empty list means no users added initially."
  type        = list(string)
  default     = []
}

variable "ecommerce_dev_user_ids" {
  description = "List of user OCIDs to add to ecommerce-dev-team group."
  type        = list(string)
  default     = []
}

variable "ecommerce_ops_user_ids" {
  description = "List of user OCIDs to add to ecommerce-ops-team group."
  type        = list(string)
  default     = []
}

variable "ecommerce_prod_user_ids" {
  description = "List of user OCIDs to add to ecommerce-prod-admins group."
  type        = list(string)
  default     = []
}

# ============================================================================
# SSH and Compute Configuration
# ============================================================================

variable "ssh_public_key" {
  description = "SSH public key for compute instances. Leave empty if not creating instances."
  type        = string
  default     = ""
  sensitive   = false
}

variable "ssh_public_key_path" {
  description = "Path to SSH public key file. Alternative to ssh_public_key variable."
  type        = string
  default     = ""
}

# ============================================================================
# Feature Flags
# ============================================================================

variable "enable_platform_sandbox" {
  description = "Whether to create platform-sandbox compartment for testing."
  type        = bool
  default     = true
}

variable "enable_compartment_delete" {
  description = "Whether to enable compartment deletion. Set to false for production compartments."
  type        = bool
  default     = false
}

# ============================================================================
# Advanced Configuration
# ============================================================================

variable "additional_tags" {
  description = "Additional freeform tags to apply to all resources."
  type        = map(string)
  default     = {}
}

variable "availability_domain_index" {
  description = "Default availability domain index to use (0, 1, or 2). Mumbai and Hyderabad have 3 ADs."
  type        = number
  default     = 0
  
  validation {
    condition     = var.availability_domain_index >= 0 && var.availability_domain_index <= 2
    error_message = "Availability domain index must be 0, 1, or 2."
  }
}

