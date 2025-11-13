# DNS Setup Guide

## Overview

This guide explains how to configure DNS in OCI for both internal and external name resolution. Proper DNS configuration is essential for service discovery and application connectivity.

## DNS Options in OCI

### 1. OCI DNS Service
- Managed DNS service
- Public and private DNS zones
- Integration with VCNs
- High availability

### 2. VCN DNS
- Automatic DNS resolution within VCN
- Uses VCN DNS label
- Private DNS only

### 3. External DNS
- Third-party DNS providers
- Integration via API
- Custom DNS solutions

## VCN DNS

### Automatic DNS Resolution

When you create a VCN with a DNS label, OCI automatically provides DNS resolution:

**Format**: `<resource-dns-label>.<vcn-dns-label>.oraclevcn.com`

**Example**:
- VCN DNS label: `ecommerceprod`
- Instance DNS label: `app1`
- Full DNS name: `app1.ecommerceprod.oraclevcn.com`

### Configuration

1. Set DNS label when creating VCN
2. Set DNS label when creating resources
3. Automatic resolution within VCN

## Private DNS Zones

### Use Cases

- Internal service discovery
- Custom domain names
- Multi-VCN name resolution
- Application-specific domains

### Creating Private DNS Zone

#### Using OCI Console

1. Navigate to **Networking** → **DNS Management** → **Zones**
2. Click **Create Zone**
3. Select **Private Zone**
4. Configure:
   - **Name**: `internal.company.com`
   - **Compartment**: Select compartment
   - **VCN**: Select VCN(s) to attach
5. Click **Create**

#### Using Terraform

```hcl
resource "oci_dns_zone" "private_zone" {
  compartment_id = var.compartment_id
  name           = "internal.company.com"
  zone_type      = "PRIVATE"
  
  dns_zone_scope {
    scope_type = "PRIVATE"
    vcn_id     = oci_core_vcn.main.id
  }
}
```

### Adding DNS Records

#### A Records

```hcl
resource "oci_dns_record" "app_record" {
  zone_name_or_id = oci_dns_zone.private_zone.id
  domain          = "app1.internal.company.com"
  rtype           = "A"
  ttl             = 300
  rdata           = "10.1.10.5"
}
```

#### CNAME Records

```hcl
resource "oci_dns_record" "app_cname" {
  zone_name_or_id = oci_dns_zone.private_zone.id
  domain          = "app.internal.company.com"
  rtype           = "CNAME"
  ttl             = 300
  rdata           = "app1.internal.company.com"
}
```

## Public DNS Zones

### Use Cases

- Public-facing domains
- Website hosting
- API endpoints
- Email services

### Creating Public DNS Zone

#### Using OCI Console

1. Navigate to **Networking** → **DNS Management** → **Zones**
2. Click **Create Zone**
3. Select **Public Zone**
4. Configure:
   - **Name**: `company.com`
   - **Compartment**: Select compartment
5. Click **Create**
6. Update nameservers at your domain registrar

#### Using Terraform

```hcl
resource "oci_dns_zone" "public_zone" {
  compartment_id = var.compartment_id
  name           = "company.com"
  zone_type      = "PRIMARY"
}
```

## DNS Best Practices

### 1. Naming Conventions
- ✅ Use descriptive DNS labels
- ✅ Follow domain naming standards
- ✅ Use consistent patterns
- ❌ Don't use generic names

### 2. TTL Configuration
- ✅ Use appropriate TTL values
- ✅ Shorter TTL for frequently changing records
- ✅ Longer TTL for stable records
- ❌ Don't use very short TTLs unnecessarily

### 3. High Availability
- ✅ Use multiple nameservers
- ✅ Configure DNS failover
- ✅ Monitor DNS health
- ❌ Don't rely on single nameserver

### 4. Security
- ✅ Use private DNS for internal services
- ✅ Implement DNS filtering
- ✅ Monitor DNS queries
- ❌ Don't expose internal DNS publicly

## Related Documentation

- [VCN Design](./vcn-design.md)
- [Connectivity Patterns](./connectivity-patterns.md)

