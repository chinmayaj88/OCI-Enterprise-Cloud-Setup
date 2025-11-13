# Connectivity Patterns Guide

## Overview

This guide explains common connectivity patterns for OCI deployments, including internet connectivity, inter-VCN communication, and on-premises connectivity.

## Connectivity Patterns

### 1. Internet Connectivity

#### Public Subnet Pattern

```
Internet → Internet Gateway → Public Subnet → Resources
```

**Use Cases**:
- Load balancers
- Bastion hosts
- Public APIs

**Security**: Use WAF, security lists, NSGs

#### Private Subnet Pattern

```
Internet → NAT Gateway → Private Subnet → Resources
```

**Use Cases**:
- Application servers
- Internal services
- Outbound API calls

**Security**: No inbound access, outbound only

### 2. Inter-VCN Communication

#### Hub-and-Spoke with DRG

```
VCN A → DRG → VCN B
VCN A → DRG → VCN C
```

**Benefits**:
- Centralized routing
- Shared services
- Cost-effective

### 3. On-Premises Connectivity

#### Site-to-Site VPN

```
On-Premises → VPN → DRG → OCI VCN
```

**Use Cases**:
- Hybrid cloud
- Data center connectivity
- Secure connectivity

#### FastConnect

```
On-Premises → FastConnect → DRG → OCI VCN
```

**Use Cases**:
- High bandwidth requirements
- Low latency
- Dedicated connectivity

## Best Practices

- Use private subnets for applications
- Use NAT Gateway for outbound internet
- Use DRG for inter-VCN communication
- Implement proper security controls

## Related Documentation

- [VCN Design](./vcn-design.md)
- [Routing and Gateways](./routing-and-gateways.md)

