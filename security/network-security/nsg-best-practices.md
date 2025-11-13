# Network Security Groups Best Practices

## Overview

Network Security Groups (NSGs) provide micro-segmentation for fine-grained network access control in OCI.

## NSG vs Security Lists

- **NSGs**: Resource-level, dynamic attachment, more granular
- **Security Lists**: Subnet-level, applied to all resources

**Best Practice**: Use NSGs for application-tier segmentation, Security Lists for baseline.

## NSG Design Patterns

### Three-Tier Architecture

```
Web Tier NSG → App Tier NSG → DB Tier NSG
```

### Creating NSGs

1. Navigate to **Networking** → **Network Security Groups**
2. Click **Create Network Security Group**
3. Configure rules
4. Attach to resources

## Best Practices

- Use NSGs for micro-segmentation
- Follow least privilege
- Document all rules
- Regular review and cleanup
- Use consistent naming

## Related Documentation

- [Security Lists](./security-lists.md)

