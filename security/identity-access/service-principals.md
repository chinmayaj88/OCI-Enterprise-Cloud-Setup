# Service Principals Guide

## Overview

Service principals are IAM identities used by applications and automation tools to access OCI resources securely without user credentials.

## Use Cases

- Terraform automation
- CI/CD pipelines
- Application service accounts
- Automated operations

## Creating Service Principals

1. Create service user in IAM
2. Generate API keys
3. Create policies for service principal
4. Use API keys for authentication

## Best Practices

- One service principal per service
- Least privilege policies
- Regular credential rotation
- Monitor service principal usage
- Use dynamic groups when possible

## Related Documentation

- [Advanced IAM](./advanced-iam.md)

