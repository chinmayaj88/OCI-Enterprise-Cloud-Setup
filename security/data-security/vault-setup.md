# OCI Vault Setup Guide - Complete Step-by-Step

## Overview

OCI Vault provides secure key management and secrets storage for encryption keys and sensitive data. This guide provides detailed step-by-step instructions for setting up and managing OCI Vault in your enterprise environment.

**Estimated Time**: 30-45 minutes  
**Prerequisites**: Compartment structure from Day 1, platform-security compartment created

## What is OCI Vault?

OCI Vault is a managed service that provides:
- **Key Management**: Centralized encryption key management
- **Secrets Management**: Secure storage for passwords, API keys, certificates
- **Hardware Security Modules (HSM)**: Optional HSM-backed keys for higher security
- **Key Rotation**: Automatic or manual key rotation
- **Audit Logging**: Complete audit trail of all operations

## Task 1: Create Vault (15 minutes)

### 1.1 Navigate to Vault Service

1. **Sign in to OCI Console** as IAM admin user
2. **Navigate to Vault**:
   - **Identity & Security** → **Vault**
   - Or search for "Vault" in the search bar

3. **Select Compartment**:
   - Use compartment filter: Select **platform-security** compartment
   - If compartment doesn't appear, verify it exists from Day 1

### 1.2 Create Vault

1. **Create Vault**:
   - Click **"Create Vault"**

2. **Configure Vault Details**:
   - **Name**: `platform-vault`
   - **Compartment**: Select **platform-security**
   - **Vault Type**: 
     - **Virtual Private Vault** (Recommended for most use cases)
       - Software-backed keys
       - Lower cost
       - Suitable for most enterprise needs
     - **HSM Partition** (For higher security requirements)
       - Hardware-backed keys
       - FIPS 140-2 Level 3 certified
       - Higher cost
   - Click **"Create Vault"**

3. **Wait for Vault Creation**:
   - Vault creation takes 2-5 minutes
   - Status will change from **Creating** to **Active**
   - **Note**: You cannot delete a vault immediately after creation (24-hour cooldown)

4. **Note Vault OCID**: 
   - Click on vault to view details
   - Copy and save the **Vault OCID** securely

### 1.3 Tag Vault

1. **Edit Tags**:
   - Click on **"platform-vault"**
   - Click **"Edit Tags"**

2. **Add Tags**:
   - **Namespace**: `org-tags`
   - **Tag Key**: `project` → **Value**: `platform`
   - **Tag Key**: `env` → **Value**: `shared`
   - **Tag Key**: `owner` → **Value**: `platform-team`
   - **Tag Key**: `cost_center` → **Value**: `platform-ops`
   - **Tag Key**: `managed_by` → **Value**: `manual`
   - Click **"Save Changes"**

**✅ Checkpoint**: Vault created and tagged.

## Task 2: Create Master Encryption Key (15 minutes)

### 2.1 Navigate to Keys

1. **In Vault Details**:
   - Click on **"platform-vault"**
   - Click **"Keys"** in the left menu
   - Or: **Identity & Security** → **Vault** → **platform-vault** → **Keys**

### 2.2 Create Master Key

1. **Create Key**:
   - Click **"Create Key"**

2. **Configure Key**:
   - **Name**: `platform-master-key`
   - **Key Shape**: 
     - **AES**: Advanced Encryption Standard (recommended)
       - **Length**: **256 bits** (recommended for production)
       - Most common, widely supported
     - **RSA**: For asymmetric encryption
       - **Length**: 2048, 3072, or 4096 bits
     - **ECDSA**: Elliptic Curve Digital Signature Algorithm
   - **Protection Mode**:
     - **Software**: Software-backed (if using Virtual Private Vault)
     - **HSM**: Hardware-backed (if using HSM Partition)
   - Click **"Create Key"**

3. **Wait for Key Creation**:
   - Key creation is usually instant
   - Status should be **Enabled**

4. **Note Key OCID**: 
   - Click on key to view details
   - Copy and save the **Key OCID**

### 2.3 Verify Key

1. **Check Key Status**:
   - Key should show **State**: **Enabled**
   - **Protection Mode**: Software or HSM
   - **Key Shape**: AES-256 (or your selection)

2. **Review Key Details**:
   - Creation date
   - Last rotation date (if rotation enabled)
   - Associated resources

**✅ Checkpoint**: Master encryption key created.

## Task 3: Configure Key Rotation (10 minutes)

### 3.1 Enable Automatic Rotation

1. **Navigate to Key**:
   - Click on **"platform-master-key"**

2. **Edit Key**:
   - Click **"Edit"**

3. **Configure Rotation**:
   - **Automatic Key Rotation**: ✅ **Enable**
   - **Rotation Interval**: 
     - **90 days** (Recommended for most use cases)
     - **30 days** (For high-security requirements)
     - **180 days** (For lower-security requirements)
   - Click **"Save Changes"**

### 3.2 Manual Rotation (Optional)

If you prefer manual rotation:

1. **Navigate to Key**:
   - Click on **"platform-master-key"**

2. **Rotate Key**:
   - Click **"Rotate Key"**
   - Confirm rotation
   - Key will be rotated immediately

**Note**: Automatic rotation is recommended for production environments.

**✅ Checkpoint**: Key rotation configured.

## Task 4: Create Secrets (15 minutes)

### 4.1 Navigate to Secrets

1. **In Vault Details**:
   - Click **"Secrets"** in left menu

### 4.2 Create Secret

1. **Create Secret**:
   - Click **"Create Secret"**

2. **Configure Secret**:
   - **Name**: `example-api-key` (or descriptive name)
   - **Description**: "Example API key for demonstration"
   - **Secret Type**:
     - **Plain Text**: For text-based secrets
     - **Base64**: For binary data
   - **Secret Contents**: 
     - Enter your secret value (e.g., API key, password)
     - **Note**: Secret is encrypted and stored securely
   - **Encryption Key**: Select **platform-master-key**
   - **Secret Rotation** (Optional):
     - Enable if you want automatic rotation
     - Set rotation interval
   - Click **"Create Secret"**

3. **Verify Secret**:
   - Secret should appear in list
   - **State**: **Active**
   - **Note**: You cannot view secret contents after creation (for security)

### 4.3 Use Secret in Applications

To retrieve secret in applications:

**Using OCI SDK**:
```python
import oci

# Initialize service client
secret_client = oci.secrets.SecretsClient(config)

# Get secret
secret_response = secret_client.get_secret_bundle(
    secret_id="<secret-ocid>"
)

# Decode secret
import base64
secret_value = base64.b64decode(
    secret_response.data.secret_bundle_content.content
).decode('utf-8')
```

**Using OCI CLI**:
```bash
oci secrets secret-bundle get \
  --secret-id <secret-ocid> \
  --query "data.\"secret-bundle-content\".content" \
  --raw-output | base64 --decode
```

**✅ Checkpoint**: Secrets created and ready for use.

## Task 5: Configure Vault Policies (10 minutes)

### 5.1 Create Vault Access Policy

1. **Navigate to Policies**:
   - **Identity & Security** → **Policies**

2. **Create Policy**:
   - Click **"Create Policy"**
   - **Name**: `vault-access-policy`
   - **Compartment**: **platform-security**
   - **Policy Statements**:
     ```
     Allow group platform-admins to manage vault-family in compartment platform-security
     Allow group platform-admins to use keys in compartment platform-security
     Allow group platform-admins to use secrets in compartment platform-security
     ```
   - Click **"Create Policy"**

### 5.2 Verify Access

1. **Test Access**:
   - Try creating a test key (then delete it)
   - Verify you have proper permissions

**✅ Checkpoint**: Vault policies configured.

## Task 6: Best Practices and Verification (10 minutes)

### 6.1 Best Practices Checklist

- [ ] Vault created in dedicated security compartment
- [ ] Master encryption key created (AES-256)
- [ ] Automatic key rotation enabled
- [ ] Secrets created for sensitive data
- [ ] Vault tagged for cost tracking
- [ ] IAM policies configured
- [ ] Access limited to authorized groups
- [ ] Audit logging enabled (automatic)

### 6.2 Security Recommendations

1. **Separate Vaults by Environment**:
   - Consider creating separate vaults for dev, stage, prod
   - Better isolation and security

2. **Key Management**:
   - Use different keys for different purposes
   - Create data encryption keys separate from master keys
   - Document key purposes

3. **Secret Management**:
   - Rotate secrets regularly
   - Use secrets for all sensitive data
   - Never store secrets in code or configuration files

4. **Access Control**:
   - Implement least privilege
   - Regular access reviews
   - Monitor vault access logs

### 6.3 Verify Setup

1. **Check Vault Status**:
   - Vault should be **Active**
   - All keys should be **Enabled**
   - Secrets should be **Active**

2. **Test Key Usage**:
   - Try using key to encrypt a test resource
   - Verify encryption works correctly

3. **Review Audit Logs**:
   - **Identity & Security** → **Audit**
   - Filter by vault operations
   - Verify all operations are logged

## Troubleshooting

### Issue: Cannot create vault
- **Solution**: Verify you have proper IAM permissions
- Check you're in the correct compartment
- Verify service limits (contact support if needed)

### Issue: Key creation fails
- **Solution**: Verify vault is in Active state
- Check IAM policies allow key creation
- Verify key shape is supported

### Issue: Cannot retrieve secret
- **Solution**: Verify secret OCID is correct
- Check IAM policies allow secret access
- Verify secret is in Active state
- Check encryption key is available

### Issue: Key rotation not working
- **Solution**: Verify automatic rotation is enabled
- Check rotation interval is set
- Wait for rotation interval to pass
- Review vault logs for errors

## Well-Architected Framework Alignment

**Security and Compliance** ✅:
- Centralized key management
- Encryption at rest
- Audit logging
- Access control

**Operational Efficiency** ✅:
- Automated key rotation
- Centralized secret management
- Easy integration with applications

## Related Documentation

- [Encryption at Rest](./encryption-at-rest.md)
- [Key Rotation](./key-rotation.md)
- [Day 3 - Security Setup](../../guides/step-by-step/day-3-security.md)

---

**Completion Time**: Record your completion time. Typical setup takes 30-45 minutes.

**Next Steps**: Use vault keys for encrypting block volumes, object storage, and other resources.

