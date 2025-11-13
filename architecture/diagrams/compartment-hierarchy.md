# Understanding the Compartment Structure

This diagram shows how I organize compartments in OCI. It might look complex at first, but once you understand the pattern, it makes total sense.

```mermaid
flowchart
 TD
    Root[Root Tenancy]
    
    Root --> Platform[platform]
    Root --> Projects[projects]
    Root --> Shared[shared-services]
    
    Platform --> PlatformNetwork[platform-network]
    Platform --> PlatformSecurity[platform-security]
    Platform --> PlatformOps[platform-operations]
    Platform --> PlatformSandbox[platform-sandbox]
    
    Projects --> Ecommerce[ecommerce]
    Projects --> Finance[finance]
    Projects --> Analytics[analytics]
    Projects --> HR[hr]
    
    Ecommerce --> EcommerceDev[ecommerce-dev]
    Ecommerce --> EcommerceStage[ecommerce-stage]
    Ecommerce --> EcommerceProd[ecommerce-prod]
    
    Finance --> FinanceDev[finance-dev]
    Finance --> FinanceStage[finance-stage]
    Finance --> FinanceProd[finance-prod]
    
    Analytics --> AnalyticsDev[analytics-dev]
    Analytics --> AnalyticsStage[analytics-stage]
    Analytics --> AnalyticsProd[analytics-prod]
    
    HR --> HRDev[hr-dev]
    HR --> HRStage[hr-stage]
    HR --> HRProd[hr-prod]
    
    Shared --> SharedNetwork[shared-network]
    Shared --> SharedSecurity[shared-security]
    
    classDef platform fill:#4A90E2,stroke:#2E5C8A,color:#fff
    classDef project fill:#50C878,stroke:#2E7D4E,color:#fff
    classDef envDev fill:#FFD700,stroke:#B8860B,color:#000
    classDef envStage fill:#FF8C00,stroke:#CC7000,color:#fff
    classDef envProd fill:#DC143C,stroke:#8B0000,color:#fff
    
    class Platform,PlatformNetwork,PlatformSecurity,PlatformOps,PlatformSandbox platform
    class Ecommerce,Finance,Analytics,HR project
    class EcommerceDev,FinanceDev,AnalyticsDev,HRDev envDev
    class EcommerceStage,FinanceStage,AnalyticsStage,HRStage envStage
    class EcommerceProd,FinanceProd,AnalyticsProd,HRProd envProd
```

## What Goes Where

### Platform Compartments

These hold the shared infrastructure that everyone uses.

#### `platform-network`
**What's in here**: All the networking stuff that's shared across projects
- VCNs (if you have a hub VCN)
- Shared load balancers
- DNS zones
- Gateways that multiple projects use

**Who manages it**: Network engineers or platform team. Regular developers don't need access here.

**Why separate**: Networking is foundational. If you mess up networking, everything breaks. Better to keep it separate and managed by people who know what they're doing.

#### `platform-security`
**What's in here**: Security services that protect everything
- OCI Vault (where encryption keys live)
- Cloud Guard (watches for security issues)
- Security Zones (enforces security policies)
- Audit logging config
- Certificates

**Who manages it**: Security team. This is locked down - only security folks and platform admins get access.

**Why separate**: Security is critical. You don't want developers accidentally deleting your encryption keys or turning off security monitoring. Keep it separate, keep it secure.

#### `platform-operations`
**What's in here**: Tools for running and monitoring everything
- Monitoring dashboards
- Alarms and notifications
- Automation (Functions, Events)
- Resource Manager stacks
- DevOps tooling

**Who manages it**: DevOps/SRE team or platform operations team.

**Why separate**: Operations tooling is shared across all projects. Better to have it in one place than scattered everywhere.

#### `platform-sandbox`
**What's in here**: My testing playground
- Network experiments
- IAM policy testing
- Trying new things without breaking production
- Proof of concept work

**Who manages it**: Anyone on the platform team. This is where we break things safely.

**Why separate**: You need a place to test without worrying about breaking production. This is it.

### Project Compartments

Each project gets its own compartment tree. The pattern is the same for all projects.

#### `<project>-dev`
**What it's for**: Development environment
- Developers have full access here
- Lower security requirements (still secure, just not as strict)
- Cost-optimized (smaller instances, less redundancy)
- Frequent changes are fine
- Can break things - that's what dev is for

**Who uses it**: Development team. They can create, modify, delete resources freely.

#### `<project>-stage`
**What it's for**: Staging/pre-production
- Production-like setup for testing
- Used for UAT (User Acceptance Testing) and QA
- More controlled - only DevOps/Ops can make changes
- Developers can read but not modify

**Who uses it**: DevOps team manages it, developers can view but not change.

#### `<project>-prod`
**What it's for**: Production - the real thing
- Restricted access (only prod admins)
- Highest security
- Comprehensive monitoring
- Change control required (no random changes)
- This is where your real users are

**Who uses it**: Production administrators only. Very few people have access here.

## How Compartments Relate

Here's a simpler view of how things connect:

```mermaid
graph LR
    subgraph "Tenancy Root"
        Root[Root]
    end
    
    subgraph "Platform Layer"
        Platform[platform]
        PlatformNetwork[platform-network]
        PlatformSecurity[platform-security]
        PlatformOps[platform-operations]
    end
    
    subgraph "Project Layer"
        Projects[projects]
        Ecommerce[ecommerce]
        Finance[finance]
    end
    
    subgraph "Environment Layer"
        Dev[*-dev]
        Stage[*-stage]
        Prod[*-prod]
    end
    
    Root --> Platform
    Root --> Projects
    Platform --> PlatformNetwork
    Platform --> PlatformSecurity
    Platform --> PlatformOps
    Projects --> Ecommerce
    Projects --> Finance
    Ecommerce --> Dev
    Ecommerce --> Stage
    Ecommerce --> Prod
    
    style Root fill:#1E3A8A,stroke:#000,color:#fff
    style Platform fill:#4A90E2,stroke:#2E5C8A,color:#fff
    style Projects fill:#50C878,stroke:#2E7D4E,color:#fff
    style Dev fill:#FFD700,stroke:#B8860B,color:#000
    style Stage fill:#FF8C00,stroke:#CC7000,color:#fff
    style Prod fill:#DC143C,stroke:#8B0000,color:#fff
```

**The pattern**: Root → Platform/Projects → Projects → Environments

Once you see the pattern, adding new projects is easy. Just create a new compartment tree under "projects" following the same structure.

## Naming Conventions

I use a simple naming pattern:

**Compartments**: 
- Platform: `platform-<function>` (e.g., `platform-network`)
- Projects: `<project>-<env>` (e.g., `ecommerce-dev`)

**Resources**:
- Format: `<project>-<env>-<type>-<number>`
- Examples:
  - `ecommerce-prod-vcn-01`
  - `finance-dev-compute-01`
  - `platform-network-lb-01`

**Why this matters**: When you have hundreds of resources, good naming helps you find things quickly. Trust me on this.

## Access Control

Here's who can access what:

```mermaid
graph TD
    subgraph "IAM Groups"
        PlatformAdmins[platform-admins]
        ProjectDevTeam[project-dev-team]
        ProjectOpsTeam[project-ops-team]
        ProjectProdAdmins[project-prod-admins]
    end
    
    subgraph "Platform Compartments"
        PlatformNetwork[platform-network]
        PlatformSecurity[platform-security]
    end
    
    subgraph "Project Compartments"
        ProjectDev[project-dev]
        ProjectStage[project-stage]
        ProjectProd[project-prod]
    end
    
    PlatformAdmins -->|Manage| PlatformNetwork
    PlatformAdmins -->|Manage| PlatformSecurity
    ProjectDevTeam -->|Manage| ProjectDev
    ProjectDevTeam -->|Read| ProjectStage
    ProjectOpsTeam -->|Manage| ProjectDev
    ProjectOpsTeam -->|Manage| ProjectStage
    ProjectOpsTeam -->|Read| ProjectProd
    ProjectProdAdmins -->|Manage| ProjectProd
    ProjectProdAdmins -->|Read| ProjectStage
    
    style PlatformAdmins fill:#4A90E2,stroke:#2E5C8A,color:#fff
    style ProjectDevTeam fill:#FFD700,stroke:#B8860B,color:#000
    style ProjectOpsTeam fill:#FF8C00,stroke:#CC7000,color:#fff
    style ProjectProdAdmins fill:#DC143C,stroke:#8B0000,color:#fff
```

**The idea**: People only get access to what they need. Dev team can't touch prod. Ops team can manage dev and stage but only read prod. Prod admins have full access to prod but can't mess with dev.

**Why this matters**: Security. If someone makes a mistake, it's contained. Dev team breaks dev? Fine, that's what dev is for. But they can't break prod.

## Best Practices I Follow

### 1. Keep Platform and Projects Separate

Platform stuff (networking, security, operations) is completely separate from project stuff. This makes it clear who owns what and prevents accidental changes.

### 2. Least Privilege

Give people only the access they need. Dev team doesn't need prod access. Ops team doesn't need to manage security compartment. Be strict - it'll save you headaches later.

### 3. Tag Everything

Every compartment gets tagged with:
- `project`: Which project (or "platform")
- `env`: Environment (dev/stage/prod/shared)
- `owner`: Who's responsible
- `cost_center`: Where to bill it

**Why**: Cost tracking. When you get your bill, you can see exactly what each project costs. Super useful.

### 4. Make It Scalable

The structure makes it easy to add new projects. Just create a new compartment tree under "projects". No need to reorganize everything.

### 5. Be Consistent

Use the same naming pattern everywhere. Same structure for all projects. Makes it predictable and easier to manage.

## How to Build This

We'll create this in Day 1, but here's the order:

1. **Create platform compartment** (under root)
2. **Create platform sub-compartments** (network, security, operations, sandbox)
3. **Create projects compartment** (under root)
4. **Create project compartment** (e.g., ecommerce under projects)
5. **Create environment compartments** (dev, stage, prod under the project)
6. **Tag everything** (so you can track costs)
7. **Set up IAM policies** (so people have the right access)

**Time**: About 45-60 minutes if you do it manually. Faster with Terraform.

## Questions You Might Have

**"Do I need all these compartments?"**
- For a small setup, maybe not. But if you're building an enterprise setup, yes. Better to have the structure from the start than reorganize later.

**"Can I change this later?"**
- Yes, but it's a pain. Compartments can be moved, but it's easier to get it right from the start.

**"What if I only have one project?"**
- Still use the structure. When you add a second project, you'll be glad you did.

**"Do I need the sandbox?"**
- Not required, but super useful. Having a place to test without worry is worth it.

## Related Docs

- [Design Decisions](../design-decisions.md) - Why I made these choices
- [IAM Access Model](./iam-access-model.md) - How access control works
- [Day 1 Guide](../../guides/step-by-step/day-1-foundation.md) - Step-by-step instructions

The diagrams help visualize this, but the real understanding comes from building it. Let's do that in Day 1!
