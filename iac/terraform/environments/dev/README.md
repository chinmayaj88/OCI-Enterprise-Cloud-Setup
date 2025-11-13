# Development Environment

This directory contains Terraform configuration for the development environment.

## Usage

1. **Get compartment IDs from main configuration**:
   ```bash
   cd ../..
   terraform output
   ```

2. **Create `terraform.tfvars`**:
   ```hcl
   ecommerce_dev_compartment_id = "ocid1.compartment.oc1..xxxxx"
   ecommerce_dev_public_subnet_id = "ocid1.subnet.oc1..xxxxx"
   ecommerce_dev_private_subnet_id = "ocid1.subnet.oc1..xxxxx"
   tenancy_ocid = "ocid1.tenancy.oc1..xxxxx"
   ssh_public_key = "ssh-rsa AAAAB3NzaC1yc2E..."
   ```

3. **Initialize and apply**:
   ```bash
   terraform init
   terraform plan
   terraform apply
   ```

## Resources Created

- Development compute instance
- Object Storage bucket for images
- Additional dev-specific resources

