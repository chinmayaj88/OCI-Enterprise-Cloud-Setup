# Terraform Infrastructure as Code - Enterprise OCI Setup

This directory contains Terraform configurations to automate the complete enterprise OCI cloud setup that was done manually in the console.

## 📁 Structure

```
terraform/
├── modules/
│   ├── compartments/    # Compartment creation module
│   ├── iam/             # IAM groups and policies module
│   ├── networking/      # VCN, subnets, gateways module
│   ├── security/        # Vault, Cloud Guard, NSGs module
│   └── compute/         # Instances, volumes, load balancers module
├── environments/        # Environment-specific configurations
├── main.tf             # Main configuration (Day 1-3 setup)
├── variables.tf        # Variable definitions
├── outputs.tf          # Output definitions
├── terraform.tfvars.example  # Example variables file
└── README.md           # This file
```

## 🚀 Quick Start

### Prerequisites

1. **Terraform installed** (>= 1.0)
   ```bash
   terraform version
   ```

2. **OCI API credentials configured**
   - API key created for your IAM user
   - Private key file saved
   - Fingerprint noted

3. **OCI Provider configured**
   - Terraform will use OCI provider automatically

### Setup Steps

1. **Copy example variables file**:
   ```bash
   cp terraform.tfvars.example terraform.tfvars
   ```

2. **Edit `terraform.tfvars`** with your OCI details:
   ```hcl
   tenancy_ocid     = "ocid1.tenancy.oc1..xxxxx"
   user_ocid        = "ocid1.user.oc1..xxxxx"
   fingerprint      = "xx:xx:xx:xx:xx:xx:xx:xx:xx:xx:xx:xx:xx:xx:xx:xx"
   private_key_path = "~/.oci/oci_api_key.pem"
   region           = "us-ashburn-1"
   ```

3. **Initialize Terraform**:
   ```bash
   terraform init
   ```

4. **Review plan**:
   ```bash
   terraform plan
   ```

5. **Apply configuration**:
   ```bash
   terraform apply
   ```

## 📋 What Gets Created

### Day 1: Foundation
- ✅ Compartment hierarchy (platform, projects, ecommerce)
- ✅ IAM groups (platform-admins, ecommerce-dev-team, etc.)
- ✅ IAM policies (with least-privilege access)

### Day 2: Networking
- ✅ VCN for ecommerce-dev
- ✅ Public, private, and database subnets
- ✅ Internet Gateway, NAT Gateway, Service Gateway
- ✅ Route tables and security lists

### Day 3: Security
- ✅ OCI Vault in platform-security
- ✅ Master encryption key

## 🔧 Modules

### Compartments Module
Creates OCI compartments with proper tagging.

**Usage**:
```hcl
module "compartment" {
  source = "./modules/compartments"
  
  compartment_name      = "ecommerce-dev"
  parent_compartment_id = var.parent_compartment_id
  description          = "Ecommerce development environment"
  
  freeform_tags = {
    project = "ecommerce"
    env     = "dev"
  }
}
```

### IAM Module
Creates IAM groups, users, and policies.

**Usage**:
```hcl
module "iam_group" {
  source = "./modules/iam"
  
  tenancy_ocid      = var.tenancy_ocid
  create_group     = true
  group_name        = "ecommerce-dev-team"
  group_description = "Ecommerce development team"
}
```

### Networking Module
Creates VCN, subnets, gateways, route tables, and security lists.

**Usage**:
```hcl
module "vcn" {
  source = "./modules/networking"
  
  compartment_id = var.compartment_id
  vcn_name      = "ecommerce-dev-vcn"
  vcn_cidr_blocks = ["10.1.0.0/16"]
  
  create_public_subnet  = true
  public_subnet_cidr    = "10.1.1.0/24"
  
  create_private_subnet = true
  private_subnet_cidr   = "10.1.2.0/24"
}
```

### Security Module
Creates Vault, encryption keys, Cloud Guard, and NSGs.

**Usage**:
```hcl
module "vault" {
  source = "./modules/security"
  
  compartment_id = var.compartment_id
  create_vault   = true
  vault_name     = "platform-vault"
  
  create_master_key = true
  master_key_name  = "platform-master-key"
}
```

### Compute Module
Creates compute instances, block volumes, and load balancers.

**Usage**:
```hcl
module "instance" {
  source = "./modules/compute"
  
  compartment_id = var.compartment_id
  create_instance = true
  instance_name   = "ecommerce-dev-app-01"
  subnet_id       = var.subnet_id
  ssh_public_key  = var.ssh_public_key
}
```

## 🌍 Environment-Specific Configurations

For environment-specific setups, use the `environments/` directory:

```bash
# Deploy to dev environment
cd environments/dev
terraform init
terraform plan
terraform apply
```

## 🔐 Security Best Practices

1. **Never commit `terraform.tfvars`** - Contains sensitive credentials
2. **Use remote state** - Configure backend for state management
3. **Rotate API keys** - Regularly rotate OCI API keys
4. **Review policies** - Always review IAM policies before applying
5. **Use least privilege** - Follow least-privilege principles

## 📊 State Management

### Local State (Default)
State is stored locally in `terraform.tfstate`.

### Remote State (Recommended)
Configure remote state backend:

```hcl
terraform {
  backend "s3" {
    bucket   = "terraform-state-bucket"
    key      = "oci-enterprise-setup/terraform.tfstate"
    region   = "us-east-1"
  }
}
```

## 🧪 Testing

1. **Validate configuration**:
   ```bash
   terraform validate
   ```

2. **Format code**:
   ```bash
   terraform fmt
   ```

3. **Review plan**:
   ```bash
   terraform plan -out=tfplan
   ```

4. **Apply**:
   ```bash
   terraform apply tfplan
   ```

## 🗑️ Destroying Resources

To destroy all created resources:

```bash
terraform destroy
```

**⚠️ Warning**: This will delete all resources created by Terraform. Use with caution!

## 📝 Adding More Resources

To add more resources (Day 4 - Compute, Day 5 - Operations):

1. **Add modules to `main.tf`**:
   ```hcl
   module "compute_instance" {
     source = "./modules/compute"
     # ... configuration
   }
   ```

2. **Or create environment-specific files**:
   - `environments/dev/compute.tf`
   - `environments/stage/compute.tf`
   - `environments/prod/compute.tf`

## 🔄 Updating Existing Resources

1. **Modify configuration** in `main.tf` or module files
2. **Review changes**:
   ```bash
   terraform plan
   ```
3. **Apply changes**:
   ```bash
   terraform apply
   ```

## 📚 Additional Resources

- [Terraform OCI Provider Documentation](https://registry.terraform.io/providers/oracle/oci/latest/docs)
- [OCI Terraform Examples](https://github.com/oracle-terraform-modules)
- [Terraform Best Practices](https://www.terraform.io/docs/cloud/guides/recommended-practices/index.html)

## 🆘 Troubleshooting

### Error: Authentication failed
- Verify `tenancy_ocid`, `user_ocid`, `fingerprint` are correct
- Check `private_key_path` points to valid key file
- Verify API key is active in OCI Console

### Error: Insufficient permissions
- Verify IAM user has required permissions
- Check policies allow resource creation
- Review IAM policies in OCI Console

### Error: Resource already exists
- Check if resource was created manually
- Import existing resource: `terraform import <resource_type>.<name> <ocid>`
- Or delete existing resource and recreate

## 📞 Support

For issues or questions:
1. Check [Troubleshooting Guide](../../guides/troubleshooting/common-issues.md)
2. Review [FAQ](../../guides/troubleshooting/faq.md)
3. Check Terraform and OCI provider documentation

---

**Note**: This Terraform configuration replicates the manual setup from the Day 1-5 guides. Follow the guides first to understand the concepts, then use Terraform for automation and repeatability.
