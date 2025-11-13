# Project IAM Policies

## Overview

IAM policies for project compartments.

## Policies

### Developer Policy

```
Allow group project-dev-team to manage all-resources in compartment project-dev
Allow group project-dev-team to read all-resources in compartment project-stage
```

### Operations Policy

```
Allow group project-ops-team to manage all-resources in compartment project-dev
Allow group project-ops-team to manage all-resources in compartment project-stage
Allow group project-ops-team to read all-resources in compartment project-prod
```

### Production Admin Policy

```
Allow group project-prod-admins to manage all-resources in compartment project-prod
Allow group project-prod-admins to read all-resources in compartment project-stage
```

