# Advanced IAM Guide

## Overview

This guide covers advanced Identity and Access Management (IAM) patterns in OCI, including service principals, dynamic groups, federation, and best practices for enterprise deployments.

## Service Principals

Service principals are IAM identities used by applications and services to access OCI resources without user credentials.

### Creating Service Principals

#### Using OCI Console

1. Navigate to **Identity & Security** → **Domains** → **Users**
2. Click **Create User**
3. Select **Service User**
4. Configure:
   - **Name**: `terraform-service-principal`
   - **Description**: Service principal for Terraform
5. Click **Create**
6. Generate API keys for authentication

### Using Service Principals

```bash
# Configure OCI CLI with service principal
oci setup config \
  --user-ocid <service-principal-ocid> \
  --fingerprint <key-fingerprint> \
  --private-key-path ~/.oci/private_key.pem \
  --tenancy-ocid <tenancy-ocid> \
  --region us-ashburn-1
```

## Dynamic Groups

Dynamic groups allow compute instances and other resources to access OCI services without storing credentials.

### Creating Dynamic Groups

#### Using OCI Console

1. Navigate to **Identity & Security** → **Domains** → **Dynamic Groups**
2. Click **Create Dynamic Group**
3. Configure:
   - **Name**: `terraform-instances`
   - **Matching Rules**: 
     - `instance.id = 'ocid1.instance.oc1...'`
     - `instance.compartment.id = '<compartment-ocid>'`
4. Click **Create**

### Dynamic Group Policies

```hcl
# Policy for dynamic group
Allow dynamic-group terraform-instances to manage all-resources in compartment ecommerce-dev
```

## Federation

Federation allows users to authenticate using external identity providers.

### SAML 2.0 Federation

1. Navigate to **Identity & Security** → **Domains** → **Federation**
2. Configure SAML provider
3. Set up identity provider
4. Configure user mapping

### Benefits

- Single sign-on (SSO)
- Centralized user management
- No password management in OCI
- Integration with corporate identity

## Best Practices

1. Use service principals for automation
2. Implement least privilege
3. Regular access reviews
4. Use groups, not individual users
5. Enable MFA for all users
6. Use federation for SSO
7. Monitor and audit access

## Related Documentation

- [Federation](./federation.md)
- [Service Principals](./service-principals.md)
- [IAM Policies](../../policies/iam-policies/platform-policies.md)

