# Local values for computed and reusable values
# Production-grade: Centralized configuration management

locals {
  # Region configuration for India
  region_config = {
    mumbai = {
      region_name     = "ap-mumbai-1"
      region_code     = "BOM"
      availability_domains = 3
    }
    hyderabad = {
      region_name     = "ap-hyderabad-1"
      region_code     = "HYD"
      availability_domains = 3
    }
  }

  # Current region config
  current_region = local.region_config[var.region_key]

  # Common tags applied to all resources
  common_tags = {
    ManagedBy     = "Terraform"
    Repository    = "oci-enterprise-cloud-setup"
    Environment   = var.environment
    Project       = "Enterprise-OCI-Setup"
    CostCenter    = var.cost_center
    BackupPolicy  = var.backup_policy
    Compliance    = var.compliance_tag
  }

  # Compartment naming convention
  compartment_names = {
    platform             = "platform"
    platform_network     = "platform-network"
    platform_security    = "platform-security"
    platform_operations  = "platform-operations"
    platform_sandbox     = "platform-sandbox"
    projects             = "projects"
    ecommerce            = "ecommerce"
    ecommerce_dev        = "ecommerce-dev"
    ecommerce_stage      = "ecommerce-stage"
    ecommerce_prod       = "ecommerce-prod"
  }

  # IAM group naming convention
  iam_groups = {
    platform_admins        = "platform-admins"
    ecommerce_dev_team     = "ecommerce-dev-team"
    ecommerce_ops_team     = "ecommerce-ops-team"
    ecommerce_prod_admins  = "ecommerce-prod-admins"
  }

  # Network CIDR blocks - Production-ready IP allocation
  network_cidrs = {
    ecommerce_dev = {
      vcn_cidr        = "10.1.0.0/16"
      public_subnet   = "10.1.1.0/24"
      private_subnet  = "10.1.2.0/24"
      db_subnet       = "10.1.3.0/24"
    }
    ecommerce_stage = {
      vcn_cidr        = "10.2.0.0/16"
      public_subnet   = "10.2.1.0/24"
      private_subnet  = "10.2.2.0/24"
      db_subnet       = "10.2.3.0/24"
    }
    ecommerce_prod = {
      vcn_cidr        = "10.3.0.0/16"
      public_subnet   = "10.3.1.0/24"
      private_subnet  = "10.3.2.0/24"
      db_subnet       = "10.3.3.0/24"
    }
  }

  # Vault configuration
  vault_config = {
    name         = "platform-vault"
    vault_type   = var.vault_type
    master_key = {
      name       = "platform-master-key"
      algorithm  = "AES"
      length     = 32
    }
  }

  # DNS labels - Production naming
  dns_labels = {
    ecommerce_dev_vcn = "ecomdev"
    ecommerce_dev_public_subnet = "public"
    ecommerce_dev_private_subnet = "private"
    ecommerce_dev_db_subnet = "db"
  }
}

