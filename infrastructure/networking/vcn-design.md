# VCN Design Guide

## Overview

This guide provides comprehensive instructions for designing and implementing Virtual Cloud Networks (VCNs) in OCI for enterprise deployments. A well-designed VCN is the foundation of a secure, scalable, and maintainable cloud infrastructure.

## What is a VCN?

A Virtual Cloud Network (VCN) is a software-defined network that you set up in an OCI region. It's logically isolated from other virtual networks in Oracle Cloud Infrastructure and provides complete control over your network environment.

## VCN Design Principles

### 1. CIDR Planning
- Use non-overlapping CIDR blocks
- Reserve space for future growth
- Document all allocations
- Follow RFC 1918 private address ranges

### 2. Scalability
- Design for growth
- Use appropriate subnet sizes
- Plan for multiple VCNs if needed
- Consider regional expansion

### 3. Security
- Implement network segmentation
- Use private subnets where possible
- Control internet access
- Implement security lists and NSGs

### 4. High Availability
- Deploy across multiple Availability Domains
- Use regional subnets
- Implement redundancy
- Plan for failover

## CIDR Allocation Strategy

### Recommended CIDR Blocks

For enterprise deployments, we recommend the following CIDR allocation:

| Purpose | CIDR Block | Description |
|---------|-----------|-------------|
| Platform VCN | 10.0.0.0/16 | Shared platform services |
| Ecommerce VCN | 10.1.0.0/16 | Ecommerce project |
| Finance VCN | 10.2.0.0/16 | Finance project |
| Analytics VCN | 10.3.0.0/16 | Analytics project |
| HR VCN | 10.4.0.0/16 | HR project |
| Reserved | 10.5.0.0/16 - 10.9.0.0/16 | Future projects |
| VPN/On-Prem | 192.168.0.0/16 | On-premises connectivity |

### Subnet CIDR Allocation

Within each VCN, allocate subnets as follows:

| Subnet Type | CIDR Block | Size | Purpose |
|-------------|-----------|------|---------|
| Public Subnet | x.x.1.0/24 | 256 IPs | Load balancers, bastion |
| Private Subnet | x.x.10.0/24 | 256 IPs | Application instances |
| DB Subnet | x.x.20.0/24 | 256 IPs | Databases |
| Backup Subnet | x.x.30.0/24 | 256 IPs | Backup storage |
| Reserved | x.x.0.0/24, x.x.2-9.0/24 | - | Future use |

## Step-by-Step VCN Creation

### Step 1: Plan Your VCN

Before creating a VCN, document:
- VCN name and compartment
- CIDR block (e.g., 10.1.0.0/16)
- DNS label (optional, for internal DNS)
- Required subnets
- Internet connectivity requirements

**Example Planning Document**:
```
VCN Name: ecommerce-vcn
Compartment: projects/ecommerce/ecommerce-prod
CIDR Block: 10.1.0.0/16
DNS Label: ecommerce-prod
Purpose: Production VCN for ecommerce application
```

### Step 2: Create the VCN

#### Using OCI Console

1. Navigate to **Networking** → **Virtual Cloud Networks**
2. Click **Create Virtual Cloud Network**
3. Select **Create VCN with Internet Connectivity** (for first VCN) or **Create VCN Only** (for additional VCNs)
4. Configure:
   - **Name**: `ecommerce-prod-vcn`
   - **Compartment**: Select `ecommerce-prod`
   - **IPv4 CIDR Block**: `10.1.0.0/16`
   - **DNS Label**: `ecommerceprod` (optional)
5. Click **Create VCN**

#### Using OCI CLI

```bash
oci network vcn create \
  --compartment-id <compartment-ocid> \
  --display-name "ecommerce-prod-vcn" \
  --cidr-block "10.1.0.0/16" \
  --dns-label "ecommerceprod"
```

#### Using Terraform

```hcl
resource "oci_core_vcn" "ecommerce_prod_vcn" {
  compartment_id = var.ecommerce_prod_compartment_id
  display_name   = "ecommerce-prod-vcn"
  cidr_blocks    = ["10.1.0.0/16"]
  dns_label      = "ecommerceprod"
  
  freeform_tags = {
    project = "ecommerce"
    env     = "prod"
    owner   = "platform-team"
  }
}
```

### Step 3: Verify VCN Creation

After creation, verify:
- VCN appears in the compartment
- CIDR block is correct
- DNS label is set (if used)
- Tags are applied

## VCN Components

### 1. Subnets

Subnets are subdivisions of your VCN. Create subnets based on your architecture:

- **Public Subnets**: For resources that need direct internet access
- **Private Subnets**: For application servers (use NAT for internet)
- **Database Subnets**: For databases (no internet access)

See [Subnet Strategy](./subnet-strategy.md) for detailed subnet design.

### 2. Internet Gateway

Provides direct internet connectivity for public subnets.

**When to use**:
- Load balancers
- Bastion hosts
- Public-facing services

**Security considerations**:
- Only attach to public subnets
- Use security lists/NSGs to control access
- Implement WAF for web applications

### 3. NAT Gateway

Provides outbound internet connectivity for private subnets without allowing inbound connections.

**When to use**:
- Application servers in private subnets
- Instances that need to download updates
- Outbound API calls

**Benefits**:
- No public IPs required
- More secure than Internet Gateway
- Single IP for outbound traffic

### 4. Service Gateway

Provides private connectivity to OCI services without internet routing.

**When to use**:
- Access to Object Storage
- Access to Autonomous Database
- Access to other OCI services

**Benefits**:
- No internet routing
- Better performance
- No data transfer costs

### 5. Dynamic Routing Gateway (DRG)

Enables connectivity between VCNs and on-premises networks.

**When to use**:
- Inter-VCN communication
- VPN connectivity
- FastConnect connectivity
- Peering with other cloud providers

## VCN Design Patterns

### Pattern 1: Single VCN with Multiple Subnets

**Use Case**: Small to medium deployments, single project

```
VCN (10.1.0.0/16)
├── Public Subnet (10.1.1.0/24)
├── Private Subnet (10.1.10.0/24)
└── DB Subnet (10.1.20.0/24)
```

**Pros**:
- Simple to manage
- Lower cost
- Easy networking

**Cons**:
- Limited isolation
- Harder to scale
- Single point of failure

### Pattern 2: Hub-and-Spoke with DRG

**Use Case**: Enterprise deployments, multiple projects

```
Platform VCN (Hub)
    ↓ DRG
├── Ecommerce VCN (Spoke)
├── Finance VCN (Spoke)
└── Analytics VCN (Spoke)
```

**Pros**:
- Better isolation
- Centralized services
- Scalable
- Supports on-premises connectivity

**Cons**:
- More complex
- DRG adds cost
- Requires careful routing

### Pattern 3: Multi-VCN per Environment

**Use Case**: Strict isolation requirements

```
Dev VCN
Stage VCN
Prod VCN
```

**Pros**:
- Maximum isolation
- Independent scaling
- Clear separation

**Cons**:
- More complex
- Higher cost
- More management overhead

## Best Practices

### 1. CIDR Planning
- ✅ Use `/16` for VCNs (65,536 IPs)
- ✅ Use `/24` for subnets (256 IPs)
- ✅ Reserve space for growth
- ✅ Document all allocations
- ❌ Don't use overlapping CIDRs
- ❌ Don't use public IP ranges

### 2. Naming Conventions
- ✅ Use descriptive names: `ecommerce-prod-vcn`
- ✅ Include project and environment
- ✅ Use consistent format
- ❌ Don't use generic names: `vcn1`, `network1`

### 3. Compartment Organization
- ✅ Create VCNs in appropriate compartments
- ✅ Separate by project and environment
- ✅ Use platform compartment for shared VCNs
- ❌ Don't mix projects in same VCN

### 4. Security
- ✅ Use private subnets for applications
- ✅ Implement NSGs for micro-segmentation
- ✅ Use NAT Gateway for outbound internet
- ✅ No internet access for database subnets
- ❌ Don't expose databases to internet
- ❌ Don't use public IPs unnecessarily

### 5. High Availability
- ✅ Use regional subnets (span all ADs)
- ✅ Deploy resources across multiple ADs
- ✅ Implement redundancy
- ❌ Don't deploy everything in one AD

## Common Mistakes to Avoid

1. **Overlapping CIDR Blocks**: Ensure all VCNs use unique CIDR ranges
2. **Insufficient IP Space**: Plan for growth, don't use small subnets
3. **Poor Naming**: Use descriptive, consistent names
4. **Wrong Compartment**: Create VCNs in correct compartments
5. **Missing Tags**: Always tag VCNs for cost tracking
6. **No Documentation**: Document CIDR allocations
7. **Public IPs Everywhere**: Use private subnets with NAT

## Troubleshooting

### Issue: Cannot create VCN with CIDR block

**Possible Causes**:
- CIDR overlaps with existing VCN
- Invalid CIDR format
- Insufficient permissions

**Solution**:
- Check existing VCNs for overlaps
- Verify CIDR format (e.g., 10.1.0.0/16)
- Verify IAM permissions

### Issue: Cannot reach resources in VCN

**Possible Causes**:
- Missing route table entries
- Security list/NSG blocking traffic
- Wrong subnet association

**Solution**:
- Check route tables
- Review security lists and NSGs
- Verify subnet configuration

## Related Documentation

- [Subnet Strategy](./subnet-strategy.md)
- [Routing and Gateways](./routing-and-gateways.md)
- [DNS Setup](./dns-setup.md)
- [Connectivity Patterns](./connectivity-patterns.md)
- [Network Security](../../security/network-security/nsg-best-practices.md)

