# Routing and Gateways Guide

## Overview

This guide explains routing and gateway configuration in OCI VCNs. Understanding routing is essential for proper network connectivity and security.

## Route Tables

Route tables control how traffic is routed from subnets. Each subnet must be associated with a route table.

### Route Table Components

- **Destination**: Where traffic should go (CIDR block or service)
- **Target**: How to reach the destination (gateway or resource)
- **Route Rules**: Priority-based routing rules

## Gateway Types

### 1. Internet Gateway (IGW)

**Purpose**: Provides direct internet connectivity for public subnets.

**Characteristics**:
- Two-way internet access (inbound and outbound)
- Attached to VCN
- Used by public subnets
- No additional cost

**Use Cases**:
- Load balancers
- Bastion hosts
- Public-facing services

**Configuration**:
```
Route Table: Public Route Table
Destination: 0.0.0.0/0
Target: Internet Gateway
```

### 2. NAT Gateway

**Purpose**: Provides outbound-only internet connectivity for private subnets.

**Characteristics**:
- One-way internet access (outbound only)
- No inbound connections
- More secure than IGW
- Single public IP for all outbound traffic
- Regional service (highly available)

**Use Cases**:
- Application servers in private subnets
- Instances needing software updates
- Outbound API calls
- Downloading packages

**Configuration**:
```
Route Table: Private Route Table
Destination: 0.0.0.0/0
Target: NAT Gateway
```

**Benefits**:
- No public IPs required on instances
- More secure (no inbound access)
- Cost-effective (single gateway per VCN)
- Automatic HA

### 3. Service Gateway

**Purpose**: Provides private connectivity to OCI services.

**Characteristics**:
- No internet routing
- Better performance
- No data transfer costs
- Access to regional OCI services

**Use Cases**:
- Object Storage access
- Autonomous Database access
- Other OCI service access

**Configuration**:
```
Route Table: Private/DB Route Table
Destination: all-services-in-region
Target: Service Gateway
```

**Services Accessible**:
- Object Storage
- Autonomous Database
- File Storage
- Block Volume backups
- OCI Registry

### 4. Dynamic Routing Gateway (DRG)

**Purpose**: Enables connectivity between VCNs and on-premises networks.

**Characteristics**:
- Inter-VCN communication
- VPN connectivity
- FastConnect connectivity
- Peering capabilities

**Use Cases**:
- Hub-and-spoke network architecture
- Multi-VCN connectivity
- On-premises connectivity
- Cloud-to-cloud peering

## Route Table Configuration Examples

### Public Subnet Route Table

```hcl
resource "oci_core_route_table" "public_route_table" {
  compartment_id = var.compartment_id
  vcn_id         = oci_core_vcn.main.id
  display_name   = "public-route-table"

  route_rules {
    network_entity_id = oci_core_internet_gateway.igw.id
    destination       = "0.0.0.0/0"
    destination_type  = "CIDR_BLOCK"
  }

  route_rules {
    network_entity_id = oci_core_drg.drg.id
    destination      = "10.0.0.0/8"
    destination_type = "CIDR_BLOCK"
  }
}
```

### Private Subnet Route Table

```hcl
resource "oci_core_route_table" "private_route_table" {
  compartment_id = var.compartment_id
  vcn_id         = oci_core_vcn.main.id
  display_name   = "private-route-table"

  route_rules {
    network_entity_id = oci_core_nat_gateway.nat.id
    destination       = "0.0.0.0/0"
    destination_type  = "CIDR_BLOCK"
  }

  route_rules {
    network_entity_id = oci_core_drg.drg.id
    destination      = "10.0.0.0/8"
    destination_type = "CIDR_BLOCK"
  }

  route_rules {
    network_entity_id = oci_core_service_gateway.sgw.id
    destination      = "all-services-in-oracle-services-network"
    destination_type  = "SERVICE_CIDR_BLOCK"
  }
}
```

### Database Subnet Route Table

```hcl
resource "oci_core_route_table" "db_route_table" {
  compartment_id = var.compartment_id
  vcn_id         = oci_core_vcn.main.id
  display_name   = "db-route-table"

  route_rules {
    network_entity_id = oci_core_drg.drg.id
    destination      = "10.0.0.0/8"
    destination_type = "CIDR_BLOCK"
  }

  route_rules {
    network_entity_id = oci_core_service_gateway.sgw.id
    destination      = "all-services-in-oracle-services-network"
    destination_type  = "SERVICE_CIDR_BLOCK"
  }
  
  # No internet gateway - databases have no internet access
}
```

## Gateway Creation

### Internet Gateway

#### Using OCI Console

1. Navigate to **Networking** → **Virtual Cloud Networks**
2. Select your VCN
3. Click **Internet Gateways** → **Create Internet Gateway**
4. Configure:
   - **Name**: `ecommerce-prod-igw`
   - **Enabled**: Yes
5. Click **Create**

#### Using Terraform

```hcl
resource "oci_core_internet_gateway" "igw" {
  compartment_id = var.compartment_id
  vcn_id         = oci_core_vcn.main.id
  display_name   = "ecommerce-prod-igw"
  enabled        = true
}
```

### NAT Gateway

#### Using OCI Console

1. Navigate to **Networking** → **Virtual Cloud Networks**
2. Select your VCN
3. Click **NAT Gateways** → **Create NAT Gateway**
4. Configure:
   - **Name**: `ecommerce-prod-nat`
   - **Public Subnet**: Select public subnet
   - **Public IP**: Auto-assigned or select existing
5. Click **Create**

#### Using Terraform

```hcl
resource "oci_core_nat_gateway" "nat" {
  compartment_id = var.compartment_id
  vcn_id         = oci_core_vcn.main.id
  display_name   = "ecommerce-prod-nat"
  
  public_ip_id = oci_core_public_ip.nat_public_ip.id
  
  freeform_tags = {
    project = "ecommerce"
    env     = "prod"
  }
}
```

### Service Gateway

#### Using OCI Console

1. Navigate to **Networking** → **Virtual Cloud Networks**
2. Select your VCN
3. Click **Service Gateways** → **Create Service Gateway**
4. Configure:
   - **Name**: `ecommerce-prod-sgw`
   - **Services**: All services in Oracle Services Network
5. Click **Create**

#### Using Terraform

```hcl
resource "oci_core_service_gateway" "sgw" {
  compartment_id = var.compartment_id
  vcn_id         = oci_core_vcn.main.id
  display_name   = "ecommerce-prod-sgw"

  services {
    service_id = data.oci_core_services.all_services.services[0].id
  }
}
```

### Dynamic Routing Gateway

#### Using OCI Console

1. Navigate to **Networking** → **Dynamic Routing Gateways**
2. Click **Create Dynamic Routing Gateway**
3. Configure:
   - **Name**: `platform-drg`
   - **Compartment**: Select compartment
4. Click **Create**
5. Attach to VCNs via **DRG Attachments**

#### Using Terraform

```hcl
resource "oci_core_drg" "drg" {
  compartment_id = var.platform_compartment_id
  display_name   = "platform-drg"
}

resource "oci_core_drg_attachment" "vcn_attachment" {
  drg_id       = oci_core_drg.drg.id
  vcn_id       = oci_core_vcn.main.id
  display_name = "vcn-drg-attachment"
}
```

## Routing Best Practices

### 1. Internet Connectivity
- ✅ Use IGW for public subnets only
- ✅ Use NAT Gateway for private subnets
- ✅ No internet access for database subnets
- ❌ Don't use IGW for private resources

### 2. Service Access
- ✅ Use Service Gateway for OCI services
- ✅ Reduces data transfer costs
- ✅ Better performance
- ❌ Don't route OCI services through internet

### 3. Inter-VCN Communication
- ✅ Use DRG for multi-VCN connectivity
- ✅ Centralized routing management
- ✅ Supports on-premises connectivity
- ❌ Don't use internet for inter-VCN traffic

### 4. High Availability
- ✅ NAT Gateway is regional (automatic HA)
- ✅ Service Gateway is regional
- ✅ DRG supports multiple attachments
- ✅ Use multiple route tables for redundancy

## Troubleshooting

### Issue: Cannot reach internet from private subnet

**Check**:
- NAT Gateway is created and enabled
- Route table has 0.0.0.0/0 → NAT Gateway
- Subnet is associated with correct route table
- Security lists/NSGs allow outbound traffic

### Issue: Cannot access OCI services

**Check**:
- Service Gateway is created
- Route table has service gateway route
- Service is in same region
- Security lists allow traffic

### Issue: Cannot reach other VCNs

**Check**:
- DRG is created and attached
- Route tables have DRG routes
- CIDR blocks don't overlap
- Security lists allow inter-VCN traffic

## Related Documentation

- [VCN Design](./vcn-design.md)
- [Subnet Strategy](./subnet-strategy.md)
- [Connectivity Patterns](./connectivity-patterns.md)

