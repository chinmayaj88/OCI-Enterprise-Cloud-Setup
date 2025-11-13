# Encryption at Rest Guide

## Overview

All OCI storage services support encryption at rest using AES-256 encryption.

## Encryption Options

- **Oracle-managed keys**: Automatic encryption
- **Customer-managed keys**: Use OCI Vault

## Services with Encryption

- Block Volumes
- Object Storage
- File Storage
- Databases
- Boot Volumes

## Best Practices

- Enable encryption for all data
- Use customer-managed keys for sensitive data
- Regular key rotation
- Monitor encryption status

## Related Documentation

- [Vault Setup](./vault-setup.md)
- [Encryption in Transit](./encryption-in-transit.md)

