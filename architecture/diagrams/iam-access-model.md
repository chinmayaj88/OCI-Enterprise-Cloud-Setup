# How IAM Access Works in My Setup

This diagram shows how I handle access control. It might look complex, but the idea is simple: people only get access to what they need. Let me walk you through it.

```mermaid
graph TD
    subgraph "Identity Domain"
        Domain[Default Identity Domain]
    end
    
    subgraph "Users"
        RootUser[Root User<br/>Emergency Only]
        AdminUser[IAM Admin User<br/>chinmaya.cloud.admin]
        DevUsers[Developer Users]
        OpsUsers[Operations Users]
        ProdAdmins[Production Admins]
    end
    
    subgraph "Groups"
        AdminGroup[Administrators]
        PlatformAdmins[platform-admins]
        DevTeam[ecommerce-dev-team]
        OpsTeam[ecommerce-ops-team]
        ProdAdmins[ecommerce-prod-admins]
    end
    
    subgraph "Policies"
        TenantPolicy[Tenant Admin Policy]
        PlatformPolicy[Platform Policies]
        ProjectPolicy[Project Policies]
        ServicePolicy[Service Policies]
    end
    
    subgraph "Compartments"
        Platform[platform]
        Projects[projects]
        Ecommerce[ecommerce]
    end
    
    Domain --> RootUser
    Domain --> AdminUser
    Domain --> DevUsers
    Domain --> OpsUsers
    Domain --> ProdAdmins
    
    RootUser --> AdminGroup
    AdminUser --> AdminGroup
    DevUsers --> DevTeam
    OpsUsers --> OpsTeam
    ProdAdmins --> ProdAdmins
    
    AdminGroup --> TenantPolicy
    PlatformAdmins --> PlatformPolicy
    DevTeam --> ProjectPolicy
    OpsTeam --> ProjectPolicy
    ProdAdmins --> ProjectPolicy
    
    TenantPolicy --> Platform
    TenantPolicy --> Projects
    PlatformPolicy --> Platform
    ProjectPolicy --> Ecommerce
    
    style RootUser fill:#DC143C,stroke:#8B0000,color:#fff
    style AdminUser fill:#4A90E2,stroke:#2E5C8A,color:#fff
    style AdminGroup fill:#FF8C00,stroke:#CC7000,color:#fff
    style Platform fill:#50C878,stroke:#2E7D4E,color:#fff
    style Ecommerce fill:#9370DB,stroke:#6A4C93,color:#fff
```

## The Flow: Users → Groups → Policies → Resources

**How it works**:
1. Users are added to groups based on their role
2. Groups are given permissions through policies
3. Policies are applied to compartments
4. Users can access resources in compartments based on their group's policies

**Why this structure?** Makes it easy to manage. When someone joins, add them to a group. When they leave, remove them. Policies stay the same. Much easier than managing individual user policies.

## Who Can Access What

Here's the access matrix - who can do what:

```mermaid
graph LR
    subgraph "Groups"
        PlatformAdmins[platform-admins]
        DevTeam[dev-team]
        OpsTeam[ops-team]
        ProdAdmins[prod-admins]
    end
    
    subgraph "Compartments"
        Platform[platform]
        Dev[*-dev]
        Stage[*-stage]
        Prod[*-prod]
    end
    
    PlatformAdmins -->|Manage| Platform
    PlatformAdmins -.->|No Access| Dev
    PlatformAdmins -.->|No Access| Stage
    PlatformAdmins -.->|No Access| Prod
    
    DevTeam -->|Manage| Dev
    DevTeam -->|Read| Stage
    DevTeam -.->|No Access| Prod
    DevTeam -.->|No Access| Platform
    
    OpsTeam -->|Manage| Dev
    OpsTeam -->|Manage| Stage
    OpsTeam -->|Read| Prod
    OpsTeam -.->|No Access| Platform
    
    ProdAdmins -.->|No Access| Dev
    ProdAdmins -->|Read| Stage
    ProdAdmins -->|Manage| Prod
    ProdAdmins -.->|No Access| Platform
    
    style PlatformAdmins fill:#4A90E2,stroke:#2E5C8A,color:#fff
    style DevTeam fill:#FFD700,stroke:#B8860B,color:#000
    style OpsTeam fill:#FF8C00,stroke:#CC7000,color:#fff
    style ProdAdmins fill:#DC143C,stroke:#8B0000,color:#fff
    style Platform fill:#50C878,stroke:#2E7D4E,color:#fff
    style Dev fill:#FFD700,stroke:#B8860B,color:#000
    style Stage fill:#FF8C00,stroke:#CC7000,color:#fff
    style Prod fill:#DC143C,stroke:#8B0000,color:#fff
```

**The rules**:
- **Platform admins**: Only access platform compartments. Can't touch projects.
- **Dev team**: Full access to dev, can read stage (to see what's coming), no prod access.
- **Ops team**: Manages dev and stage, can read prod (for troubleshooting), no platform access.
- **Prod admins**: Only prod access, can read stage (to compare configs), no dev access.

**Why these rules?** Least privilege. Dev team can't break prod. Ops team can troubleshoot prod but can't modify it. Prod admins are the only ones who can change prod. Limits the blast radius if someone makes a mistake.

## Policy Structure

Policies are organized by level:

```mermaid
graph TD
    subgraph "Tenant Level"
        TenantPolicy[Tenant Admin Policy<br/>Root Compartment]
    end
    
    subgraph "Platform Policies"
        PlatformNetworkPolicy[Platform Network Policy]
        PlatformSecurityPolicy[Platform Security Policy]
        PlatformOpsPolicy[Platform Operations Policy]
    end
    
    subgraph "Project Policies"
        DevPolicy[Development Policy]
        StagePolicy[Staging Policy]
        ProdPolicy[Production Policy]
    end
    
    subgraph "Service Policies"
        ServicePolicy[Service Principal Policy]
        AutomationPolicy[Automation Policy]
        CI/CDPolicy[CI/CD Policy]
    end
    
    TenantPolicy --> PlatformNetworkPolicy
    TenantPolicy --> PlatformSecurityPolicy
    TenantPolicy --> PlatformOpsPolicy
    TenantPolicy --> DevPolicy
    TenantPolicy --> StagePolicy
    TenantPolicy --> ProdPolicy
    TenantPolicy --> ServicePolicy
    TenantPolicy --> AutomationPolicy
    TenantPolicy --> CI/CDPolicy
    
    style TenantPolicy fill:#DC143C,stroke:#8B0000,color:#fff
    style PlatformNetworkPolicy fill:#4A90E2,stroke:#2E5C8A,color:#fff
    style DevPolicy fill:#FFD700,stroke:#B8860B,color:#000
    style ProdPolicy fill:#DC143C,stroke:#8B0000,color:#fff
```

**How policies work**: Policies are created in compartments and apply to that compartment and its children. Tenant-level policies apply everywhere. Compartment-level policies apply only to that compartment.

**Pro tip**: Create policies in the compartment they apply to. Makes it easier to find and manage them.

## Policy Inheritance

Policies inherit down the compartment tree:

```mermaid
graph TB
    Root[Root Compartment<br/>Tenant Policies]
    
    Root --> Platform[platform<br/>Platform Policies]
    Root --> Projects[projects<br/>Project Policies]
    
    Platform --> PlatformNetwork[platform-network<br/>Network Policies]
    Platform --> PlatformSecurity[platform-security<br/>Security Policies]
    Platform --> PlatformOps[platform-operations<br/>Operations Policies]
    
    Projects --> Ecommerce[ecommerce<br/>Ecommerce Policies]
    Projects --> Finance[finance<br/>Finance Policies]
    
    Ecommerce --> EcommerceDev[ecommerce-dev<br/>Dev Policies]
    Ecommerce --> EcommerceStage[ecommerce-stage<br/>Stage Policies]
    Ecommerce --> EcommerceProd[ecommerce-prod<br/>Prod Policies]
    
    style Root fill:#1E3A8A,stroke:#000,color:#fff
    style Platform fill:#4A90E2,stroke:#2E5C8A,color:#fff
    style Projects fill:#50C878,stroke:#2E7D4E,color:#fff
    style EcommerceDev fill:#FFD700,stroke:#B8860B,color:#000
    style EcommerceStage fill:#FF8C00,stroke:#CC7000,color:#fff
    style EcommerceProd fill:#DC143C,stroke:#8B0000,color:#fff
```

**How inheritance works**: If you create a policy in the "ecommerce" compartment, it applies to ecommerce and all its children (dev, stage, prod). If you create a policy in "ecommerce-dev", it only applies to dev.

**Why this matters**: You can create broad policies at the project level, then add specific policies at the environment level. Saves you from repeating the same policy in each environment.

## Service Principals for Automation

For automation (Terraform, CI/CD, etc.), I use service principals instead of user credentials:

```mermaid
graph TD
    subgraph "Service Principals"
        TerraformSP[Terraform Service Principal]
        CI/CDSP[CI/CD Service Principal]
        AutomationSP[Automation Service Principal]
    end
    
    subgraph "Dynamic Groups"
        TerraformDG[Terraform Dynamic Group]
        CI/CDDG[CI/CD Dynamic Group]
        FunctionsDG[Functions Dynamic Group]
    end
    
    subgraph "Policies"
        TerraformPolicy[Terraform Policy<br/>Manage Resources]
        CI/CDPolicy[CI/CD Policy<br/>Deploy Resources]
        FunctionsPolicy[Functions Policy<br/>Read/Write Resources]
    end
    
    subgraph "Resources"
        Compute[Compute Instances]
        Storage[Storage Buckets]
        Database[Databases]
    end
    
    TerraformSP --> TerraformDG
    CI/CDSP --> CI/CDDG
    AutomationSP --> FunctionsDG
    
    TerraformDG --> TerraformPolicy
    CI/CDDG --> CI/CDPolicy
    FunctionsDG --> FunctionsPolicy
    
    TerraformPolicy --> Compute
    TerraformPolicy --> Storage
    TerraformPolicy --> Database
    CI/CDPolicy --> Compute
    CI/CDPolicy --> Storage
    FunctionsPolicy --> Storage
    
    style TerraformSP fill:#4A90E2,stroke:#2E5C8A,color:#fff
    style CI/CDSP fill:#50C878,stroke:#2E7D4E,color:#fff
    style AutomationSP fill:#FF8C00,stroke:#CC7000,color:#fff
```

**Why service principals?** More secure than user API keys. If a service principal gets compromised, you can revoke it without affecting a user account. Plus, better audit trail - you can see exactly which automation did what.

**Dynamic groups**: For compute instances that need to access OCI services, I use dynamic groups. The instance gets permissions based on tags or compartment, not a static credential. Much more secure.

## Federation (Future)

If you want to integrate with corporate identity (Active Directory, Okta, etc.), you can use federation:

```mermaid
graph TB
    subgraph "Identity Providers"
        AD[Active Directory<br/>Corporate]
        Okta[Okta<br/>SSO Provider]
        Google[Google Workspace]
    end
    
    subgraph "Federation Protocols"
        SAML[SAML 2.0]
        OIDC[OpenID Connect]
        SCIM[SCIM 2.0<br/>Provisioning]
    end
    
    subgraph "OCI Identity Domain"
        Domain[Default Identity Domain]
        Users[Federated Users]
        Groups[Federated Groups]
    end
    
    subgraph "OCI IAM"
        Policies[IAM Policies]
        Compartments[Compartments]
    end
    
    AD -->|SAML| SAML
    Okta -->|SAML| SAML
    Google -->|OIDC| OIDC
    SAML --> Domain
    OIDC --> Domain
    SCIM --> Domain
    Domain --> Users
    Domain --> Groups
    Users --> Policies
    Groups --> Policies
    Policies --> Compartments
    
    style AD fill:#4A90E2,stroke:#2E5C8A,color:#fff
    style Okta fill:#50C878,stroke:#2E7D4E,color:#fff
    style Domain fill:#DC143C,stroke:#8B0000,color:#fff
    style Policies fill:#FF8C00,stroke:#CC7000,color:#fff
```

**What federation does**: Users sign in with their corporate credentials (Active Directory, Okta, etc.), and OCI trusts that identity provider. No need to create separate OCI users for everyone.

**When to use it**: If you have a lot of users or want single sign-on (SSO). For small teams, local OCI users are fine.

## Best Practices I Follow

### 1. Least Privilege
Give people only what they need. Dev team doesn't need prod access. Ops team doesn't need to manage security compartment. Be strict - it'll save you headaches later.

### 2. Use Groups, Not Individual Users
Create groups, add users to groups, apply policies to groups. When someone joins/leaves, just update group membership. Policies stay the same.

### 3. Separate Platform and Projects
Platform admins manage platform stuff. Project teams manage their projects. Clear separation prevents accidents.

### 4. Service Principals for Automation
Don't use user API keys for automation. Use service principals. More secure, better audit trail, easier to manage.

### 5. Regular Access Reviews
Review who has access to what quarterly (or monthly if you have lots of users). Remove unused access. Update as people change roles.

### 6. Document Everything
Document which groups have which access. Makes it easier to audit and troubleshoot.

## Common Mistakes to Avoid

**Giving everyone admin access "just in case"**: Bad idea. If someone makes a mistake, the damage is bigger. Give people what they need, add more if needed.

**Creating policies for individual users**: Don't do it. Use groups. You'll thank yourself later when you have 20+ users.

**Forgetting to remove access when people leave**: Security risk. Remove them from groups immediately when they leave.

**Not testing policies**: Create a test user, add them to a group, test access. Make sure policies work before you need them.

## Questions?

If you're wondering why I made a specific choice, it's probably because I learned the hard way. Feel free to adapt this to your needs - what works for me might not work for you.

The important thing is understanding the flow: Users → Groups → Policies → Resources. Once you get that, the rest makes sense.

Check out the IAM policies documentation for the actual policy statements I use.
