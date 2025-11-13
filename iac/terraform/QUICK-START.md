# Terraform Quick Start Guide

This guide will help you quickly set up your OCI infrastructure using Terraform.

## ⚡ Quick Start (5 minutes)

### Step 1: Prerequisites

1. **Install Terraform** (if not already installed):
   ```bash
   # Windows (using Chocolatey)
   choco install terraform
   
   # macOS (using Homebrew)
   brew install terraform
   
   # Linux
   wget https://releases.hashicorp.com/terraform/1.6.0/terraform_1.6.0_linux_amd64.zip
   unzip terraform_1.6.0_linux_amd64.zip
   sudo mv terraform /usr/local/bin/
   ```

2. **Verify installation**:
   ```bash
   terraform version
   ```

3. **OCI API credentials ready**:
   - API key created in OCI Console
   - Private key file saved (e.g., `~/.oci/oci_api_key.pem`)
   - Fingerprint noted
   - User OCID and Tenancy OCID available

### Step 2: Configure Terraform

1. **Navigate to Terraform directory**:
   ```bash
   cd iac/terraform
   ```

2. **Copy example variables file**:
   ```bash
   cp terraform.tfvars.example terraform.tfvars
   ```

3. **Edit `terraform.tfvars`** with your OCI details:
   ```hcl
   tenancy_ocid     = "ocid1.tenancy.oc1..your-tenancy-ocid"
   user_ocid        = "ocid1.user.oc1..your-user-ocid"
   fingerprint      = "xx:xx:xx:xx:xx:xx:xx:xx:xx:xx:xx:xx:xx:xx:xx:xx"
   private_key_path = "~/.oci/oci_api_key.pem"
   region           = "us-ashburn-1"
   ```

   **Where to find these values**:
   - **Tenancy OCID**: OCI Console → Administration → Tenancy Details
   - **User OCID**: OCI Console → Identity → Users → Your User → OCID
   - **Fingerprint**: OCI Console → Identity → Users → Your User → API Keys → Fingerprint
   - **Private Key Path**: Path to your `.pem` file
   - **Region**: Your OCI region (e.g., `us-ashburn-1`, `us-phoenix-1`)

### Step 3: Initialize Terraform

```bash
terraform init
```

This will:
- Download the OCI provider
- Initialize the backend
- Set up modules

### Step 4: Review Plan

```bash
terraform plan
```

This shows what will be created:
- Compartments
- IAM groups and policies
- VCN and networking
- Security resources (Vault)

**Review carefully** before applying!

### Step 5: Apply Configuration

```bash
terraform apply
```

Type `yes` when prompted to confirm.

**This will create**:
- ✅ Complete compartment hierarchy
- ✅ IAM groups and policies
- ✅ VCN with subnets and gateways
- ✅ OCI Vault with encryption key

**Time**: ~10-15 minutes

### Step 6: Verify

1. **Check outputs**:
   ```bash
   terraform output
   ```

2. **Verify in OCI Console**:
   - Compartments created
   - IAM groups created
   - VCN created
   - Vault created

## 📋 What Gets Created

### Compartments
- `platform` (with sub-compartments: network, security, operations, sandbox)
- `projects` → `ecommerce` (with sub-compartments: dev, stage, prod)

### IAM Groups
- `platform-admins`
- `ecommerce-dev-team`
- `ecommerce-ops-team`
- `ecommerce-prod-admins`

### IAM Policies
- Platform admin policies
- Ecommerce dev/ops/prod policies

### Networking
- VCN: `ecommerce-dev-vcn` (10.1.0.0/16)
- Public subnet: 10.1.1.0/24
- Private subnet: 10.1.2.0/24
- Database subnet: 10.1.3.0/24
- Internet Gateway, NAT Gateway, Service Gateway

### Security
- OCI Vault: `platform-vault`
- Master encryption key: `platform-master-key`

## 🔧 Customization

### Add SSH Key for Instances

Edit `terraform.tfvars`:
```hcl
ssh_public_key = "ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAABAQC..."
```

### Add Users to Groups

Edit `terraform.tfvars`:
```hcl
platform_admin_user_ids = ["ocid1.user.oc1..xxxxx"]
ecommerce_dev_user_ids  = ["ocid1.user.oc1..xxxxx"]
```

### Change VCN CIDR

Edit `main.tf`:
```hcl
module "ecommerce_dev_vcn" {
  # ...
  vcn_cidr_blocks = ["10.2.0.0/16"]  # Change this
  # ...
}
```

## 🗑️ Destroying Resources

To remove all created resources:

```bash
terraform destroy
```

**⚠️ Warning**: This will delete everything! Use with caution.

## 🆘 Troubleshooting

### Error: Authentication failed
- Verify all OCIDs are correct
- Check private key path is correct
- Ensure API key is active in OCI Console

### Error: Insufficient permissions
- Verify IAM user has required permissions
- Check if user is in Administrators group
- Review IAM policies

### Error: Resource already exists
- Check if resource was created manually
- Import existing resource or delete manually first

## 📚 Next Steps

After successful setup:

1. **Add compute instances** (Day 4):
   - Use `environments/dev/main.tf` as example
   - Or add to main configuration

2. **Set up monitoring** (Day 5):
   - Add monitoring dashboards
   - Configure alarms

3. **Extend configuration**:
   - Add more projects
   - Add more environments
   - Add more resources

## 📖 Full Documentation

See [README.md](./README.md) for complete documentation.

---

**Ready to automate your OCI infrastructure!** 🚀

