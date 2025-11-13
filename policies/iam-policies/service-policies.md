# Service IAM Policies

## Overview

IAM policies for service principals and automation.

## Policies

### Terraform Service Principal Policy

```
Allow service terraform-service-principal to manage all-resources in compartment project-dev
```

### CI/CD Service Principal Policy

```
Allow service cicd-service-principal to manage all-resources in compartment project-dev
Allow service cicd-service-principal to manage all-resources in compartment project-stage
```

