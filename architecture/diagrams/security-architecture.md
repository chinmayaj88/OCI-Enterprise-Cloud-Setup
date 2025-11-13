# My Security Setup - Defense in Depth

Security is all about layers. One security control isn't enough - you need multiple layers so if one fails, others catch it. This is what I call defense in depth.

```mermaid
graph TB
    subgraph "Layer 1: Identity & Access"
        IAM[IAM Policies]
        MFA[Multi-Factor Authentication]
        SSO[Single Sign-On]
        Groups[IAM Groups]
    end
    
    subgraph "Layer 2: Network Security"
        NSG[Network Security Groups]
        SL[Security Lists]
        WAF[Web Application Firewall]
        DDoS[DDoS Protection]
    end
    
    subgraph "Layer 3: Compute Security"
        OS[OS Hardening]
        IM[Instance Management]
        BM[Bare Metal Security]
        Container[Container Security]
    end
    
    subgraph "Layer 4: Data Security"
        Encryption[Encryption at Rest]
        Vault[OCI Vault]
        Secrets[Secrets Management]
        KeyRotation[Key Rotation]
    end
    
    subgraph "Layer 5: Monitoring & Compliance"
        CloudGuard[Cloud Guard]
        Audit[Audit Logging]
        SecurityZones[Security Zones]
        Compliance[Compliance Frameworks]
    end
    
    Internet[Internet/Users] --> IAM
    IAM --> NSG
    NSG --> OS
    OS --> Encryption
    Encryption --> CloudGuard
    
    style IAM fill:#4A90E2,stroke:#2E5C8A,color:#fff
    style NSG fill:#50C878,stroke:#2E7D4E,color:#fff
    style OS fill:#FF8C00,stroke:#CC7000,color:#fff
    style Encryption fill:#DC143C,stroke:#8B0000,color:#fff
    style CloudGuard fill:#9370DB,stroke:#6A4C93,color:#fff
```

**The idea**: If someone gets past IAM, network security catches them. If they get past network security, compute security catches them. And so on. Multiple layers = multiple chances to stop an attack.

## Identity and Access - The First Layer

This is your first line of defense. If someone can't authenticate, they can't do anything.

```mermaid
graph TD
    subgraph "Identity Providers"
        OCI[OCI Identity Domain]
        AD[Active Directory]
        Okta[Okta]
        Google[Google Workspace]
    end
    
    subgraph "Federation"
        SAML[SAML 2.0]
        OIDC[OpenID Connect]
        SCIM[SCIM Provisioning]
    end
    
    subgraph "OCI IAM"
        Users[IAM Users]
        Groups[IAM Groups]
        Policies[IAM Policies]
        Compartments[Compartments]
    end
    
    subgraph "Resources"
        Compute[Compute Instances]
        Storage[Storage Buckets]
        Database[Databases]
        Network[Network Resources]
    end
    
    AD -->|Federation| SAML
    Okta -->|Federation| SAML
    Google -->|Federation| OIDC
    SAML --> OCI
    OIDC --> OCI
    SCIM --> OCI
    OCI --> Users
    Users --> Groups
    Groups --> Policies
    Policies --> Compartments
    Compartments --> Compute
    Compartments --> Storage
    Compartments --> Database
    Compartments --> Network
    
    style OCI fill:#4A90E2,stroke:#2E5C8A,color:#fff
    style Policies fill:#DC143C,stroke:#8B0000,color:#fff
    style Compartments fill:#50C878,stroke:#2E7D4E,color:#fff
```

**What I do**:
- MFA for all users (no exceptions)
- Least privilege policies (people only get what they need)
- Groups, not individual users (easier to manage)
- Federation if you have corporate identity (optional but nice)

**Why this matters**: If someone gets a password, MFA still stops them. If someone gets access, least privilege limits what they can do.

## Network Security - The Second Layer

Even if someone authenticates, network security controls what they can reach.

```mermaid
graph TB
    subgraph "Internet"
        Internet[Internet Traffic]
        Attackers[Attackers]
    end
    
    subgraph "Edge Security"
        DDoS[DDoS Protection<br/>Always On]
        WAF[Web Application Firewall]
        LB[Load Balancer<br/>SSL/TLS Termination]
    end
    
    subgraph "VCN Security"
        IGW[Internet Gateway<br/>Controlled Access]
        NAT[NAT Gateway<br/>Outbound Only]
        DRG[Dynamic Routing Gateway<br/>VPN/Peering]
    end
    
    subgraph "Subnet Security"
        NSG[Network Security Groups<br/>Micro-segmentation]
        SL[Security Lists<br/>Subnet-level Rules]
    end
    
    subgraph "Instance Security"
        Firewall[OS Firewall]
        IDS[Intrusion Detection]
    end
    
    Internet --> DDoS
    Attackers --> DDoS
    DDoS --> WAF
    WAF --> LB
    LB --> IGW
    IGW --> NSG
    NAT --> NSG
    DRG --> NSG
    NSG --> SL
    SL --> Firewall
    Firewall --> IDS
    
    style DDoS fill:#DC143C,stroke:#8B0000,color:#fff
    style WAF fill:#FF8C00,stroke:#CC7000,color:#fff
    style NSG fill:#50C878,stroke:#2E7D4E,color:#fff
    style Firewall fill:#4A90E2,stroke:#2E5C8A,color:#fff
```

**The layers**:
1. **Edge**: DDoS protection (always on, automatic), WAF (for web apps), Load Balancer (SSL termination)
2. **VCN**: Internet Gateway (controlled), NAT Gateway (outbound only), DRG (for VPN/peering)
3. **Subnet**: NSGs (micro-segmentation), Security Lists (backup)
4. **Instance**: OS firewall, intrusion detection

**Why multiple layers?** If someone bypasses the WAF, NSGs still protect you. If they get past NSGs, the OS firewall catches them. Defense in depth.

## Data Security - Protecting Your Data

This is about protecting data at rest and in transit.

```mermaid
graph TD
    subgraph "Data Sources"
        AppData[Application Data]
        DBData[Database Data]
        FileData[File Storage]
        ObjectData[Object Storage]
    end
    
    subgraph "Encryption"
        EncryptRest[Encryption at Rest<br/>AES-256]
        EncryptTransit[Encryption in Transit<br/>TLS 1.3]
        KeyManagement[Key Management]
    end
    
    subgraph "Key Management"
        Vault[OCI Vault]
        MasterKeys[Master Encryption Keys]
        DataKeys[Data Encryption Keys]
        KeyRotation[Automatic Key Rotation]
    end
    
    subgraph "Access Control"
        IAM[IAM Policies]
        VaultPolicies[Vault Policies]
        Audit[Audit Logging]
    end
    
    AppData --> EncryptRest
    DBData --> EncryptRest
    FileData --> EncryptRest
    ObjectData --> EncryptRest
    EncryptRest --> KeyManagement
    EncryptTransit --> KeyManagement
    KeyManagement --> Vault
    Vault --> MasterKeys
    Vault --> DataKeys
    Vault --> KeyRotation
    Vault --> IAM
    Vault --> VaultPolicies
    IAM --> Audit
    VaultPolicies --> Audit
    
    style Vault fill:#DC143C,stroke:#8B0000,color:#fff
    style EncryptRest fill:#4A90E2,stroke:#2E5C8A,color:#fff
    style IAM fill:#50C878,stroke:#2E7D4E,color:#fff
```

**What I do**:
- Encrypt everything at rest (AES-256)
- Encrypt everything in transit (TLS 1.3)
- Store keys in Vault (not in code)
- Rotate keys automatically
- Audit all key access

**Why Vault?** Instead of hardcoding encryption keys or passwords, store them in Vault. If your code gets leaked, secrets aren't exposed. Plus, Vault provides audit logs - you can see who accessed what key when.

## Monitoring and Compliance - Watching for Threats

You can't protect against what you can't see. Monitoring is critical.

```mermaid
graph TB
    subgraph "Security Services"
        CloudGuard[Cloud Guard<br/>Threat Detection]
        SecurityZones[Security Zones<br/>Enforced Policies]
        Audit[Audit Logging<br/>All API Calls]
        Events[Events Service<br/>Real-time Alerts]
    end
    
    subgraph "Monitoring"
        Alarms[Security Alarms]
        Notifications[Notifications]
        Dashboards[Security Dashboards]
        LogAnalytics[Log Analytics]
    end
    
    subgraph "Compliance"
        CIS[CIS Benchmarks]
        PCI[PCI-DSS]
        HIPAA[HIPAA]
        SOC2[SOC 2]
    end
    
    subgraph "Response"
        Automation[Automated Response]
        Incident[Incident Management]
        Remediation[Remediation Actions]
    end
    
    CloudGuard --> Alarms
    SecurityZones --> Alarms
    Audit --> LogAnalytics
    Events --> Notifications
    Alarms --> Dashboards
    LogAnalytics --> Dashboards
    Dashboards --> CIS
    Dashboards --> PCI
    Dashboards --> HIPAA
    Dashboards --> SOC2
    Alarms --> Automation
    Automation --> Incident
    Incident --> Remediation
    
    style CloudGuard fill:#DC143C,stroke:#8B0000,color:#fff
    style SecurityZones fill:#FF8C00,stroke:#CC7000,color:#fff
    style Audit fill:#4A90E2,stroke:#2E5C8A,color:#fff
    style Compliance fill:#9370DB,stroke:#6A4C93,color:#fff
```

**What I monitor**:
- Cloud Guard watches for security misconfigurations and threats
- Security Zones enforce security policies automatically
- Audit logging tracks all API calls (who did what, when)
- Real-time alerts for security events

**Why this matters**: You can't fix what you don't know about. Monitoring tells you when something's wrong. Cloud Guard finds misconfigurations before attackers do.

## Security Zones - Enforced Security

Security Zones are like compartments with enforced security policies. You can't create resources that violate security rules.

```mermaid
graph TD
    subgraph "Security Zone"
        SZ[Security Zone<br/>ecommerce-prod-security-zone]
        SZPolicy[Security Zone Policy<br/>Enforced Rules]
    end
    
    subgraph "Protected Resources"
        Compute[Compute Instances]
        Database[Autonomous Database]
        Storage[Object Storage]
        Network[Network Resources]
    end
    
    subgraph "Security Controls"
        NoPublicIP[No Public IPs]
        Encryption[Encryption Required]
        Vault[Vault Required]
        CloudGuard[Cloud Guard Enabled]
        Audit[Audit Logging]
    end
    
    SZ --> SZPolicy
    SZPolicy --> Compute
    SZPolicy --> Database
    SZPolicy --> Storage
    SZPolicy --> Network
    SZPolicy --> NoPublicIP
    SZPolicy --> Encryption
    SZPolicy --> Vault
    SZPolicy --> CloudGuard
    SZPolicy --> Audit
    
    style SZ fill:#DC143C,stroke:#8B0000,color:#fff
    style SZPolicy fill:#FF8C00,stroke:#CC7000,color:#fff
    style NoPublicIP fill:#50C878,stroke:#2E7D4E,color:#fff
```

**How it works**: You create a Security Zone and apply a security zone recipe (predefined security policies). Then you create resources in the Security Zone. OCI enforces the policies - you can't create a resource that violates them.

**Example**: If your Security Zone policy says "no public IPs", you literally cannot create a compute instance with a public IP in that zone. OCI blocks it.

**Why use it?** Prevents mistakes. Even if someone tries to create an insecure resource, Security Zone stops them. Perfect for production environments.

## Zero Trust - The Goal

Zero trust means "never trust, always verify". Every request is verified, regardless of where it comes from.

```mermaid
graph LR
    subgraph "User/Service"
        User[User/Service]
        Identity[Identity Verification]
    end
    
    subgraph "Access Control"
        Policy[IAM Policy Check]
        MFA[MFA Verification]
        Context[Context Validation]
    end
    
    subgraph "Network"
        NSG[NSG Rules]
        Firewall[Firewall Rules]
        Inspection[Traffic Inspection]
    end
    
    subgraph "Application"
        AppAuth[Application Auth]
        DataAccess[Data Access Control]
        Audit[Audit Logging]
    end
    
    User --> Identity
    Identity --> Policy
    Policy --> MFA
    MFA --> Context
    Context --> NSG
    NSG --> Firewall
    Firewall --> Inspection
    Inspection --> AppAuth
    AppAuth --> DataAccess
    DataAccess --> Audit
    
    style Identity fill:#4A90E2,stroke:#2E5C8A,color:#fff
    style Policy fill:#DC143C,stroke:#8B0000,color:#fff
    style NSG fill:#50C878,stroke:#2E7D4E,color:#fff
    style AppAuth fill:#FF8C00,stroke:#CC7000,color:#fff
```

**The idea**: Don't trust anything by default. Verify identity, check policies, validate context, inspect traffic, authenticate at the application level. Every step is verified.

**Why zero trust?** Traditional security assumes the network is safe once you're inside. Zero trust assumes nothing is safe. More secure, but more complex.

**My approach**: Start with defense in depth, gradually move toward zero trust. Don't try to do it all at once.

## Best Practices I Follow

**Identity & Access**:
- MFA for everyone (no exceptions)
- Least privilege (give people only what they need)
- Regular access reviews (remove unused access)
- Service principals for automation (not user API keys)

**Network Security**:
- NSGs for micro-segmentation
- No direct internet access to private resources
- WAF for web applications
- DDoS protection (always on)

**Data Security**:
- Encrypt everything (at rest and in transit)
- Vault for key management
- Automatic key rotation
- Secrets in Vault, not in code

**Monitoring**:
- Cloud Guard for threat detection
- Security Zones for critical workloads
- Comprehensive audit logging
- Real-time alerts

**Incident Response**:
- Automated response to security events
- Documented procedures
- Regular security assessments
- Security training

## Common Mistakes to Avoid

**Skipping MFA**: "It's annoying" - yes, but it's also the easiest security win. Enable it.

**Giving everyone admin access**: "Just in case" - bad idea. Give people what they need, add more if needed.

**Hardcoding secrets**: In code, config files, etc. - use Vault instead.

**No monitoring**: "We'll set it up later" - set it up from day one. You can't fix what you can't see.

**Ignoring Cloud Guard findings**: "It's just a warning" - fix it. Warnings become vulnerabilities.

## Questions?

Security is a journey, not a destination. Start with the basics (MFA, encryption, monitoring), then add more layers as you go.

The key is defense in depth - multiple layers, so if one fails, others catch it. Don't rely on a single security control.

Check out the security guides for step-by-step instructions on setting this up.
