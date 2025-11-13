# ============================================================================
# Main Terraform Configuration
# Enterprise OCI Cloud Setup - Production-Grade Infrastructure as Code
# Region: India (Mumbai/Hyderabad)
# ============================================================================

terraform {
  required_version = ">= 1.5"

  required_providers {
    oci = {
      source  = "oracle/oci"
      version = "~> 5.0"
    }
  }

  # Production-grade: Remote state backend 
  # backend "s3" {
  #   bucket         = "terraform-state-bucket"
  #   key            = "oci-enterprise-setup/terraform.tfstate"
  #   region         = "ap-south-1"
  #   encrypt        = true
  #   dynamodb_table = "terraform-state-lock"
  #   profile        = "default"
  # }

  # Production-grade: State locking and encryption
  # Consider using OCI Object Storage as backend:
  # backend "s3" {
  #   endpoint   = "https://<namespace>.compat.objectstorage.ap-mumbai-1.oraclecloud.com"
  #   bucket     = "terraform-state"
  #   key        = "enterprise-setup/terraform.tfstate"
  #   region     = "ap-mumbai-1"
  #   encrypt    = true
  # }
}

# ============================================================================
# Provider Configuration
# ============================================================================

provider "oci" {
  tenancy_ocid     = var.tenancy_ocid
  user_ocid        = var.user_ocid
  fingerprint      = var.fingerprint
  private_key_path = var.private_key_path
  region           = coalesce(var.region, local.current_region.region_name)

  # Production-grade: Retry configuration for transient failures
  retry_duration_seconds = 600
}

# ============================================================================
# Data Sources
# Production-grade: Use data sources for dynamic lookups
# ============================================================================

data "oci_identity_tenancy" "tenancy" {
  tenancy_id = var.tenancy_ocid
}

data "oci_identity_user" "current_user" {
  user_id = var.user_ocid
}

# Get availability domains for current region
data "oci_identity_availability_domains" "ads" {
  compartment_id = var.tenancy_ocid
}

# ============================================================================
# DAY 1: Foundation - Compartments
# Production-grade: Consistent naming, proper tagging, lifecycle management
# ============================================================================

# Platform Compartment
module "platform_compartment" {
  source = "./modules/compartments"

  compartment_name      = local.compartment_names.platform
  parent_compartment_id = var.tenancy_ocid
  description          = "Platform infrastructure and shared services compartment - ${local.current_region.region_code}"
  enable_delete         = var.enable_compartment_delete

  freeform_tags = merge(
    local.common_tags,
    {
      project     = "platform"
      env         = "shared"
      owner       = "platform-team"
      cost_center = var.cost_center
      region      = local.current_region.region_code
    },
    var.additional_tags
  )
}

# Platform Network Compartment
module "platform_network_compartment" {
  source = "./modules/compartments"

  compartment_name      = local.compartment_names.platform_network
  parent_compartment_id = module.platform_compartment.compartment_id
  description          = "Platform networking resources compartment - ${local.current_region.region_code}"
  enable_delete         = var.enable_compartment_delete

  freeform_tags = merge(
    local.common_tags,
    {
      project     = "platform"
      env         = "shared"
      owner       = "platform-team"
      cost_center = var.cost_center
      region      = local.current_region.region_code
      resource    = "network"
    },
    var.additional_tags
  )
}

# Platform Security Compartment
module "platform_security_compartment" {
  source = "./modules/compartments"

  compartment_name      = local.compartment_names.platform_security
  parent_compartment_id = module.platform_compartment.compartment_id
  description          = "Platform security services compartment - ${local.current_region.region_code}"
  enable_delete         = false # Never allow deletion of security compartment

  freeform_tags = merge(
    local.common_tags,
    {
      project     = "platform"
      env         = "shared"
      owner       = "platform-team"
      cost_center = var.cost_center
      region      = local.current_region.region_code
      resource    = "security"
      critical    = "true"
    },
    var.additional_tags
  )
}

# Platform Operations Compartment
module "platform_operations_compartment" {
  source = "./modules/compartments"

  compartment_name      = local.compartment_names.platform_operations
  parent_compartment_id = module.platform_compartment.compartment_id
  description          = "Platform operations tooling compartment - ${local.current_region.region_code}"
  enable_delete         = var.enable_compartment_delete

  freeform_tags = merge(
    local.common_tags,
    {
      project     = "platform"
      env         = "shared"
      owner       = "platform-team"
      cost_center = var.cost_center
      region      = local.current_region.region_code
      resource    = "operations"
    },
    var.additional_tags
  )
}

# Platform Sandbox Compartment (Optional)
module "platform_sandbox_compartment" {
  count  = var.enable_platform_sandbox ? 1 : 0
  source = "./modules/compartments"

  compartment_name      = local.compartment_names.platform_sandbox
  parent_compartment_id = module.platform_compartment.compartment_id
  description          = "Platform testing and sandbox compartment - ${local.current_region.region_code}"
  enable_delete         = true # Sandbox can be deleted

  freeform_tags = merge(
    local.common_tags,
    {
      project     = "platform"
      env         = "sandbox"
      owner       = "platform-team"
      cost_center = var.cost_center
      region      = local.current_region.region_code
      resource    = "sandbox"
    },
    var.additional_tags
  )
}

# Projects Compartment
module "projects_compartment" {
  source = "./modules/compartments"

  compartment_name      = local.compartment_names.projects
  parent_compartment_id = var.tenancy_ocid
  description          = "Parent compartment for all application projects - ${local.current_region.region_code}"
  enable_delete         = false

  freeform_tags = merge(
    local.common_tags,
    {
      project     = "shared"
      env         = "shared"
      owner       = "platform-team"
      cost_center = var.cost_center
      region      = local.current_region.region_code
    },
    var.additional_tags
  )
}

# Ecommerce Compartment
module "ecommerce_compartment" {
  source = "./modules/compartments"

  compartment_name      = local.compartment_names.ecommerce
  parent_compartment_id = module.projects_compartment.compartment_id
  description          = "Ecommerce project compartment - ${local.current_region.region_code}"
  enable_delete         = false

  freeform_tags = merge(
    local.common_tags,
    {
      project     = "ecommerce"
      env         = "shared"
      owner       = "ecommerce-team"
      cost_center = "ecommerce"
      region      = local.current_region.region_code
    },
    var.additional_tags
  )
}

# Ecommerce Dev Compartment
module "ecommerce_dev_compartment" {
  source = "./modules/compartments"

  compartment_name      = local.compartment_names.ecommerce_dev
  parent_compartment_id = module.ecommerce_compartment.compartment_id
  description          = "Ecommerce development environment - ${local.current_region.region_code}"
  enable_delete         = true # Dev can be deleted for testing

  freeform_tags = merge(
    local.common_tags,
    {
      project     = "ecommerce"
      env         = "dev"
      owner       = "ecommerce-dev-team"
      cost_center = "ecommerce-dev"
      region      = local.current_region.region_code
    },
    var.additional_tags
  )
}

# Ecommerce Stage Compartment
module "ecommerce_stage_compartment" {
  source = "./modules/compartments"

  compartment_name      = local.compartment_names.ecommerce_stage
  parent_compartment_id = module.ecommerce_compartment.compartment_id
  description          = "Ecommerce staging environment - ${local.current_region.region_code}"
  enable_delete         = false

  freeform_tags = merge(
    local.common_tags,
    {
      project     = "ecommerce"
      env         = "stage"
      owner       = "ecommerce-ops-team"
      cost_center = "ecommerce-stage"
      region      = local.current_region.region_code
    },
    var.additional_tags
  )
}

# Ecommerce Prod Compartment
module "ecommerce_prod_compartment" {
  source = "./modules/compartments"

  compartment_name      = local.compartment_names.ecommerce_prod
  parent_compartment_id = module.ecommerce_compartment.compartment_id
  description          = "Ecommerce production environment - ${local.current_region.region_code}"
  enable_delete         = false # Production never deletable

  freeform_tags = merge(
    local.common_tags,
    {
      project     = "ecommerce"
      env         = "prod"
      owner       = "ecommerce-prod-admins"
      cost_center = "ecommerce-prod"
      region      = local.current_region.region_code
      critical    = "true"
    },
    var.additional_tags
  )
}

# ============================================================================
# DAY 1: Foundation - IAM Groups
# Production-grade: Consistent naming, proper user assignment
# ============================================================================

# Platform Admins Group
module "platform_admins_group" {
  source = "./modules/iam"

  tenancy_ocid      = var.tenancy_ocid
  create_group      = true
  group_name        = local.iam_groups.platform_admins
  group_description = "Platform infrastructure administrators - ${local.current_region.region_code}"
  user_ids          = var.platform_admin_user_ids

  freeform_tags = merge(
    local.common_tags,
    {
      resource = "iam-group"
      role     = "platform-admin"
      region   = local.current_region.region_code
    },
    var.additional_tags
  )
}

# Ecommerce Dev Team Group
module "ecommerce_dev_team_group" {
  source = "./modules/iam"

  tenancy_ocid      = var.tenancy_ocid
  create_group      = true
  group_name        = local.iam_groups.ecommerce_dev_team
  group_description = "Ecommerce development team - ${local.current_region.region_code}"
  user_ids          = var.ecommerce_dev_user_ids

  freeform_tags = merge(
    local.common_tags,
    {
      resource = "iam-group"
      role     = "developer"
      project  = "ecommerce"
      env      = "dev"
      region   = local.current_region.region_code
    },
    var.additional_tags
  )
}

# Ecommerce Ops Team Group
module "ecommerce_ops_team_group" {
  source = "./modules/iam"

  tenancy_ocid      = var.tenancy_ocid
  create_group      = true
  group_name        = local.iam_groups.ecommerce_ops_team
  group_description = "Ecommerce DevOps/SRE team - ${local.current_region.region_code}"
  user_ids          = var.ecommerce_ops_user_ids

  freeform_tags = merge(
    local.common_tags,
    {
      resource = "iam-group"
      role     = "devops"
      project  = "ecommerce"
      env      = "stage"
      region   = local.current_region.region_code
    },
    var.additional_tags
  )
}

# Ecommerce Prod Admins Group
module "ecommerce_prod_admins_group" {
  source = "./modules/iam"

  tenancy_ocid      = var.tenancy_ocid
  create_group      = true
  group_name        = local.iam_groups.ecommerce_prod_admins
  group_description = "Ecommerce production administrators - ${local.current_region.region_code}"
  user_ids          = var.ecommerce_prod_user_ids

  freeform_tags = merge(
    local.common_tags,
    {
      resource = "iam-group"
      role     = "prod-admin"
      project  = "ecommerce"
      env      = "prod"
      region   = local.current_region.region_code
      critical = "true"
    },
    var.additional_tags
  )
}

# ============================================
# DAY 1: Foundation - IAM Policies
# ============================================

# Platform Admin Policy
module "platform_admin_policy" {
  source = "./modules/iam"

  tenancy_ocid          = var.tenancy_ocid
  create_policy         = true
  policy_name           = "platform-admin-policy"
  policy_description    = "Policy for platform administrators"
  policy_compartment_id = module.platform_compartment.compartment_id
  policy_statements = [
    "Allow group platform-admins to manage all-resources in compartment platform-network",
    "Allow group platform-admins to manage all-resources in compartment platform-security",
    "Allow group platform-admins to manage all-resources in compartment platform-operations",
    "Allow group platform-admins to manage all-resources in compartment platform-sandbox"
  ]

  freeform_tags = {
    ManagedBy = "Terraform"
  }
}

# Ecommerce Dev Policy
module "ecommerce_dev_policy" {
  source = "./modules/iam"

  tenancy_ocid          = var.tenancy_ocid
  create_policy         = true
  policy_name           = "ecommerce-dev-policy"
  policy_description    = "Policy for ecommerce development team"
  policy_compartment_id = module.ecommerce_compartment.compartment_id
  policy_statements = [
    "Allow group ecommerce-dev-team to manage all-resources in compartment ecommerce-dev",
    "Allow group ecommerce-dev-team to use virtual-network-family in compartment ecommerce-dev",
    "Allow group ecommerce-dev-team to read all-resources in compartment ecommerce-stage"
  ]

  freeform_tags = {
    ManagedBy = "Terraform"
  }
}

# Ecommerce Ops Policy
module "ecommerce_ops_policy" {
  source = "./modules/iam"

  tenancy_ocid          = var.tenancy_ocid
  create_policy         = true
  policy_name           = "ecommerce-ops-policy"
  policy_description    = "Policy for ecommerce DevOps/SRE team"
  policy_compartment_id = module.ecommerce_compartment.compartment_id
  policy_statements = [
    "Allow group ecommerce-ops-team to manage all-resources in compartment ecommerce-dev",
    "Allow group ecommerce-ops-team to manage all-resources in compartment ecommerce-stage",
    "Allow group ecommerce-ops-team to read all-resources in compartment ecommerce-prod"
  ]

  freeform_tags = {
    ManagedBy = "Terraform"
  }
}

# Ecommerce Prod Admin Policy
module "ecommerce_prod_admin_policy" {
  source = "./modules/iam"

  tenancy_ocid          = var.tenancy_ocid
  create_policy         = true
  policy_name           = "ecommerce-prod-admin-policy"
  policy_description    = "Policy for ecommerce production administrators"
  policy_compartment_id = module.ecommerce_compartment.compartment_id
  policy_statements = [
    "Allow group ecommerce-prod-admins to manage all-resources in compartment ecommerce-prod",
    "Allow group ecommerce-prod-admins to read all-resources in compartment ecommerce-stage",
    "Allow group ecommerce-prod-admins to use virtual-network-family in compartment ecommerce-prod"
  ]

  freeform_tags = {
    ManagedBy = "Terraform"
  }
}

# ============================================================================
# DAY 2: Networking - VCNs for Ecommerce Environments
# Production-grade: Region-aware, proper CIDR allocation, DNS labels
# ============================================================================

# Ecommerce Dev VCN
module "ecommerce_dev_vcn" {
  count  = var.create_ecommerce_dev_network ? 1 : 0
  source = "./modules/networking"

  tenancy_ocid    = var.tenancy_ocid
  compartment_id = module.ecommerce_dev_compartment.compartment_id
  vcn_name       = "ecommerce-dev-vcn-${local.current_region.region_code}"
  vcn_cidr_blocks = [local.network_cidrs.ecommerce_dev.vcn_cidr]
  vcn_dns_label  = local.dns_labels.ecommerce_dev_vcn

  create_internet_gateway = true
  create_nat_gateway     = true
  create_service_gateway  = true

  create_public_subnet  = true
  public_subnet_cidr    = local.network_cidrs.ecommerce_dev.public_subnet
  public_subnet_dns_label = local.dns_labels.ecommerce_dev_public_subnet

  create_private_subnet = true
  private_subnet_cidr   = local.network_cidrs.ecommerce_dev.private_subnet
  private_subnet_dns_label = local.dns_labels.ecommerce_dev_private_subnet

  create_db_subnet = true
  db_subnet_cidr   = local.network_cidrs.ecommerce_dev.db_subnet
  db_subnet_dns_label = local.dns_labels.ecommerce_dev_db_subnet

  freeform_tags = merge(
    local.common_tags,
    {
      project     = "ecommerce"
      env         = "dev"
      owner       = "ecommerce-dev-team"
      cost_center = "ecommerce-dev"
      region      = local.current_region.region_code
      resource    = "vcn"
    },
    var.additional_tags
  )
}

# Ecommerce Stage VCN (Optional)
module "ecommerce_stage_vcn" {
  count  = var.create_ecommerce_stage_network ? 1 : 0
  source = "./modules/networking"

  tenancy_ocid    = var.tenancy_ocid
  compartment_id = module.ecommerce_stage_compartment.compartment_id
  vcn_name       = "ecommerce-stage-vcn-${local.current_region.region_code}"
  vcn_cidr_blocks = [local.network_cidrs.ecommerce_stage.vcn_cidr]
  vcn_dns_label  = "ecomstage"

  create_internet_gateway = true
  create_nat_gateway     = true
  create_service_gateway  = true

  create_public_subnet  = true
  public_subnet_cidr    = local.network_cidrs.ecommerce_stage.public_subnet
  public_subnet_dns_label = "public"

  create_private_subnet = true
  private_subnet_cidr   = local.network_cidrs.ecommerce_stage.private_subnet
  private_subnet_dns_label = "private"

  create_db_subnet = true
  db_subnet_cidr   = local.network_cidrs.ecommerce_stage.db_subnet
  db_subnet_dns_label = "db"

  freeform_tags = merge(
    local.common_tags,
    {
      project     = "ecommerce"
      env         = "stage"
      owner       = "ecommerce-ops-team"
      cost_center = "ecommerce-stage"
      region      = local.current_region.region_code
      resource    = "vcn"
    },
    var.additional_tags
  )
}

# Ecommerce Prod VCN (Optional)
module "ecommerce_prod_vcn" {
  count  = var.create_ecommerce_prod_network ? 1 : 0
  source = "./modules/networking"

  tenancy_ocid    = var.tenancy_ocid
  compartment_id = module.ecommerce_prod_compartment.compartment_id
  vcn_name       = "ecommerce-prod-vcn-${local.current_region.region_code}"
  vcn_cidr_blocks = [local.network_cidrs.ecommerce_prod.vcn_cidr]
  vcn_dns_label  = "ecomprod"

  create_internet_gateway = true
  create_nat_gateway     = true
  create_service_gateway  = true

  create_public_subnet  = true
  public_subnet_cidr    = local.network_cidrs.ecommerce_prod.public_subnet
  public_subnet_dns_label = "public"

  create_private_subnet = true
  private_subnet_cidr   = local.network_cidrs.ecommerce_prod.private_subnet
  private_subnet_dns_label = "private"

  create_db_subnet = true
  db_subnet_cidr   = local.network_cidrs.ecommerce_prod.db_subnet
  db_subnet_dns_label = "db"

  freeform_tags = merge(
    local.common_tags,
    {
      project     = "ecommerce"
      env         = "prod"
      owner       = "ecommerce-prod-admins"
      cost_center = "ecommerce-prod"
      region      = local.current_region.region_code
      resource    = "vcn"
      critical    = "true"
    },
    var.additional_tags
  )
}

# ============================================================================
# DAY 3: Security - Vault and Security Services
# Production-grade: Secure vault configuration, proper key management
# ============================================================================

module "platform_vault" {
  count  = var.enable_vault ? 1 : 0
  source = "./modules/security"

  compartment_id = module.platform_security_compartment.compartment_id
  create_vault   = true
  vault_name     = "${local.vault_config.name}-${local.current_region.region_code}"
  vault_type     = local.vault_config.vault_type

  create_master_key = true
  master_key_name   = "${local.vault_config.master_key.name}-${local.current_region.region_code}"
  key_algorithm     = local.vault_config.master_key.algorithm
  key_length        = local.vault_config.master_key.length

  freeform_tags = merge(
    local.common_tags,
    {
      project     = "platform"
      env         = "shared"
      owner       = "platform-team"
      cost_center = var.cost_center
      region      = local.current_region.region_code
      resource    = "vault"
      critical    = "true"
      encryption   = "enabled"
    },
    var.additional_tags
  )
}

