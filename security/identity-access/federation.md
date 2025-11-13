# Federation Guide

## Overview

Federation enables single sign-on (SSO) by integrating OCI with external identity providers like Active Directory, Okta, or Google Workspace.

## Supported Protocols

- SAML 2.0
- OpenID Connect (OIDC)
- SCIM 2.0 (for user provisioning)

## SAML 2.0 Setup

### Prerequisites

- Identity provider (IdP) configured
- SAML metadata from IdP
- OCI Identity Domain

### Configuration Steps

1. Navigate to **Identity & Security** → **Domains** → **Federation**
2. Click **Add Identity Provider**
3. Upload SAML metadata
4. Configure attribute mapping
5. Test federation

## Benefits

- Single sign-on
- Centralized user management
- No password management in OCI
- Automatic user provisioning (with SCIM)

## Related Documentation

- [Advanced IAM](./advanced-iam.md)

