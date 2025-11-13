# Tagging Policy

## Overview

Tagging standards and requirements for all OCI resources.

## Required Tags

- `project`: Project name
- `env`: Environment (dev/stage/prod)
- `owner`: Resource owner
- `cost_center`: Billing code
- `managed_by`: Automation tool (terraform/manual)

## Tag Values

- Use lowercase
- Use hyphens for separation
- Be consistent
- Document tag values

## Enforcement

- All resources must have required tags
- Use policies to enforce tagging
- Regular tag audits

