# Subnet Strategy Guide

## Overview

This guide explains how to design and implement subnets within your VCNs. Proper subnet design is crucial for security, performance, and scalability.

## What is a Subnet?

A subnet is a subdivision of your VCN. Resources in a subnet share the same route table and security rules. Subnets can be either:
- **Regional**: Span all Availability Domains (recommended)
- **AD-specific**: Confined to a single Availability Domain

## Subnet Design Principles

### 1. Security Segmentation
- Separate public and private resources
- Isolate database tiers
- Use different subnets for different tiers

### 2. High Availability
- Use regional subnets (span all ADs)
- Deploy resources across multiple ADs
- Implement redundancy

### 3. Scalability
- Allocate sufficient IP space
- Plan for growth
- Use appropriate subnet sizes

### 4. Network Performance
- Minimize network hops
- Use appropriate routing
- Consider latency requirements

## Subnet Types

### Public Subnet

**Purpose**: Resources that need direct internet access

**Characteristics**:
- Associated with Internet Gateway route
- Can have public IPs
- Direct inbound/outbound internet access

**Use Cases**:
- Load balancers
- Bastion hosts
- Public-facing APIs
- NAT Gateways

**Example CIDR**: `10.1.1.0/24`

### Private Subnet

**Purpose**: Application servers and internal services

**Characteristics**:
- No direct internet access
- Uses NAT Gateway for outbound internet
- No public IPs (typically)
- More secure

**Use Cases**:
- Application servers
- Middleware
- Internal services
- Compute instances

**Example CIDR**: `10.1.10.0/24`

### Database Subnet

**Purpose**: Databases and data stores

**Characteristics**:
- No internet access (most secure)
- Only accessible from application subnets
- Uses Service Gateway for OCI services
- Regional subnets for HA

**Use Cases**:
- Autonomous Database
- MySQL/PostgreSQL instances
- Database backups
- Data warehouses

**Example CIDR**: `10.1.20.0/24`

## Three-Tier Architecture

### Standard Three-Tier Design

```
VCN (10.1.0.0/16)
├── Public Subnet (10.1.1.0/24)
│   ├── Load Balancer
│   └── Bastion Host
├── Private Subnet (10.1.10.0/24)
│   ├── Application Server 1
│   ├── Application Server 2
│   └── Application Server 3
└── DB Subnet (10.1.20.0/24)
    ├── Primary Database
    └── Standby Database
```

## Step-by-Step Subnet Creation

### Step 1: Plan Your Subnets

Document:
- Subnet name and purpose
- CIDR block
- Subnet type (public/private/DB)
- Route table
- Security lists/NSGs
- Availability Domain strategy

### Step 2: Create Public Subnet

#### Using OCI Console

1. Navigate to **Networking** → **Virtual Cloud Networks**
2. Select your VCN
3. Click **Create Subnet**
4. Configure:
   - **Name**: `ecommerce-prod-public-subnet`
   - **Subnet Type**: **Regional** (recommended)
   - **IPv4 CIDR Block**: `10.1.1.0/24`
   - **Route Table**: Select public route table (with IGW)
   - **Subnet Access**: **Public Subnet**
   - **Security List**: Select appropriate security list
5. Click **Create Subnet**

#### Using OCI CLI

```bash
oci network subnet create \
  --compartment-id <compartment-ocid> \
  --vcn-id <vcn-ocid> \
  --display-name "ecommerce-prod-public-subnet" \
  --cidr-block "10.1.1.0/24" \
  --route-table-id <public-route-table-ocid> \
  --security-list-ids '["<security-list-ocid>"]'
```

#### Using Terraform

```hcl
resource "oci_core_subnet" "ecommerce_prod_public_subnet" {
  compartment_id    = var.ecommerce_prod_compartment_id
  vcn_id            = oci_core_vcn.ecommerce_prod_vcn.id
  display_name      = "ecommerce-prod-public-subnet"
  cidr_block        = "10.1.1.0/24"
  route_table_id    = oci_core_route_table.public_route_table.id
  security_list_ids = [oci_core_security_list.public_security_list.id]
  
  freeform_tags = {
    project = "ecommerce"
    env     = "prod"
    tier    = "public"
  }
}
```

### Step 3: Create Private Subnet

Similar process, but:
- **Subnet Access**: **Private Subnet**
- **Route Table**: Private route table (with NAT Gateway)
- **Security List**: Private security list

### Step 4: Create Database Subnet

Similar process, but:
- **Subnet Access**: **Private Subnet**
- **Route Table**: DB route table (no internet, Service Gateway only)
- **Security List**: Database security list (restrictive)

## Subnet Sizing Guidelines

### Small Deployment (< 50 instances)
- Public: `/26` (64 IPs)
- Private: `/24` (256 IPs)
- DB: `/26` (64 IPs)

### Medium Deployment (50-200 instances)
- Public: `/25` (128 IPs)
- Private: `/23` (512 IPs)
- DB: `/25` (128 IPs)

### Large Deployment (> 200 instances)
- Public: `/24` (256 IPs)
- Private: `/22` (1024 IPs)
- DB: `/24` (256 IPs)

**Note**: OCI reserves 5 IPs per subnet (first, last, gateway, broadcast, reserved)

## Route Table Configuration

### Public Subnet Route Table

```
Destination          Target              Purpose
0.0.0.0/0           Internet Gateway    Internet access
10.0.0.0/8          DRG                 Inter-VCN communication
```

### Private Subnet Route Table

```
Destination          Target              Purpose
0.0.0.0/0           NAT Gateway         Outbound internet
10.0.0.0/8          DRG                 Inter-VCN communication
all-services-in-region Service Gateway  OCI services
```

### Database Subnet Route Table

```
Destination          Target              Purpose
10.0.0.0/8          DRG                 Inter-VCN communication
all-services-in-region Service Gateway  OCI services
(No internet gateway)                    No internet access
```

## Security Lists vs Network Security Groups

### Security Lists
- Subnet-level rules
- Applied to all resources in subnet
- Simpler but less granular
- Use for baseline security

### Network Security Groups (NSGs)
- Resource-level rules
- More granular control
- Dynamic attachment
- Recommended for micro-segmentation

**Best Practice**: Use NSGs for application-tier segmentation, Security Lists for subnet-level baseline.

## High Availability Considerations

### Regional Subnets (Recommended)

**Benefits**:
- Automatic HA across ADs
- Easier resource placement
- Simplified management

**Configuration**:
- Select "Regional" when creating subnet
- Resources can be placed in any AD
- Load balancers span all ADs

### AD-Specific Subnets

**Use Cases**:
- Specific AD requirements
- Compliance requirements
- Legacy application requirements

**Configuration**:
- Select specific AD when creating subnet
- Resources confined to that AD
- Requires manual AD management

## Best Practices

### 1. Subnet Design
- ✅ Use regional subnets for HA
- ✅ Separate public, private, and DB subnets
- ✅ Allocate sufficient IP space
- ✅ Use consistent naming
- ❌ Don't mix public and private resources
- ❌ Don't use small subnets

### 2. Security
- ✅ Use private subnets for applications
- ✅ No internet access for databases
- ✅ Implement NSGs for micro-segmentation
- ✅ Use Security Lists as baseline
- ❌ Don't expose databases to internet
- ❌ Don't use public IPs unnecessarily

### 3. Naming
- ✅ Include project, environment, and tier
- ✅ Use consistent format
- ✅ Example: `ecommerce-prod-public-subnet`
- ❌ Don't use generic names

### 4. Documentation
- ✅ Document CIDR allocations
- ✅ Document subnet purposes
- ✅ Maintain subnet inventory
- ❌ Don't create subnets without documentation

## Common Mistakes

1. **Wrong Subnet Type**: Using public subnet for private resources
2. **Insufficient IP Space**: Not planning for growth
3. **Poor Security**: Exposing databases to internet
4. **Inconsistent Naming**: Makes management difficult
5. **No Documentation**: Can't track subnet purposes

## Troubleshooting

### Issue: Cannot reach resources in subnet

**Check**:
- Route table configuration
- Security list/NSG rules
- Subnet association
- Internet Gateway/NAT Gateway status

### Issue: Out of IP addresses

**Solution**:
- Create additional subnet
- Use larger CIDR block
- Migrate resources to new subnet

## Related Documentation

- [VCN Design](./vcn-design.md)
- [Routing and Gateways](./routing-and-gateways.md)
- [Network Security Groups](../../security/network-security/nsg-best-practices.md)

